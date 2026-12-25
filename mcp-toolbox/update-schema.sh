#!/usr/bin/env bash
# Regenerates the static graph schema served by get-crisalid-schema:
# dumps the live graph structure to schema.md and embeds it in tools.yaml and
# tools-auth.yaml. Read-only on the graph. Run it against a fully populated graph.
#
# Usage: ./update-schema.sh
# Connection: NEO4J_URI / NEO4J_USER / NEO4J_PASSWORD, read from .env if NEO4J_URI is unset.
# Requires jq and the toolbox binary (TOOLBOX, default ./toolbox).
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"

if [[ -z "${NEO4J_URI:-}" ]]; then
  [[ -f .env ]] || { echo "NEO4J_URI is not set and there is no .env file" >&2; exit 1; }
  set -a; source .env; set +a
fi
TOOLBOX="${TOOLBOX:-./toolbox}"

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

# Own minimal config, so that the script never depends on the files it rewrites
cat > "$tmp/config.yaml" <<'YAML'
kind: source
name: graph
type: neo4j
uri: ${NEO4J_URI}
user: ${NEO4J_USER}
password: ${NEO4J_PASSWORD}
database: neo4j
---
kind: tool
name: read-graph
type: neo4j-execute-cypher
source: graph
description: Read-only queries of update-schema.sh
readOnly: true
YAML

run_query() { # <name> <cypher>
  "$TOOLBOX" invoke read-graph "$(jq -nc --arg q "$2" '{cypher: $q}')" \
    --config "$tmp/config.yaml" --log-level ERROR > "$tmp/$1.json" 2> "$tmp/$1.err"
}

echo "Reading the schema from $NEO4J_URI..."
names=(nodes props rels relprops indexes)
pids=()
run_query nodes 'MATCH (n) WHERE size(labels(n)) > 0
  RETURN labels(n) AS labels, count(*) AS n' & pids+=($!)
# The type of embedding is known: skip the costly inspection of the vectors
run_query props 'MATCH (n) WHERE size(labels(n)) > 0 UNWIND keys(n) AS key
  WITH labels(n) AS labels, key,
    CASE key WHEN "embedding" THEN "LIST<FLOAT>" ELSE valueType(n[key]) END AS type
  RETURN labels, key, collect(DISTINCT type) AS types' & pids+=($!)
run_query rels 'MATCH (a)-[r]->(b) WHERE size(labels(a)) > 0 AND size(labels(b)) > 0
  RETURN DISTINCT type(r) AS type, labels(a) AS s, labels(b) AS e' & pids+=($!)
run_query relprops 'MATCH ()-[r]->() UNWIND keys(r) AS key
  WITH type(r) AS type, key, valueType(r[key]) AS t
  RETURN type, key, collect(DISTINCT t) AS types' & pids+=($!)
run_query indexes 'SHOW INDEXES YIELD name, type, labelsOrTypes, properties
  WHERE type IN ["FULLTEXT", "VECTOR"]
  RETURN name, type, labelsOrTypes AS labels, properties' & pids+=($!)

failed=0
for i in "${!names[@]}"; do
  if ! wait "${pids[$i]}" || ! jq -e 'type == "array" and length > 0' "$tmp/${names[$i]}.json" > /dev/null 2>&1; then
    echo "Query '${names[$i]}' failed or returned nothing:" >&2
    cat "$tmp/${names[$i]}.err" >&2; head -c 1000 "$tmp/${names[$i]}.json" >&2
    failed=1
  fi
done
[[ $failed -eq 0 ]] || { echo "Nothing was changed." >&2; exit 1; }

jq -nr -f update-schema.jq \
  --slurpfile nodes "$tmp/nodes.json" --slurpfile props "$tmp/props.json" \
  --slurpfile rels "$tmp/rels.json" --slurpfile relprops "$tmp/relprops.json" \
  --slurpfile indexes "$tmp/indexes.json" > "$tmp/schema.md"

# The schema becomes a single-quoted Cypher string inside a YAML block scalar
{
  echo "statement: |"
  echo "  RETURN '"
  sed -e 's/\\/\\\\/g' -e "s/'/\\\\'/g" -e 's/^\(.\)/  \1/' "$tmp/schema.md"
  echo "  ' AS schema"
} > "$tmp/block"

for file in tools.yaml tools-auth.yaml; do
  awk -v block="$tmp/block" '
    /^# BEGIN GENERATED SCHEMA/ { print; while ((getline line < block) > 0) print line; skip = 1; begin++; next }
    /^# END GENERATED SCHEMA/   { skip = 0; end++ }
    !skip
    END { if (begin != 1 || end != 1) exit 1 }
  ' "$file" > "$tmp/$file" || { echo "Schema markers not found in $file. Nothing was changed." >&2; exit 1; }
done

for file in schema.md tools.yaml tools-auth.yaml; do cat "$tmp/$file" > "$file"; done
echo "Updated schema.md, tools.yaml and tools-auth.yaml"
