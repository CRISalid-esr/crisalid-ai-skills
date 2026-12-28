# Design

## Context

See proposal.md for the motivation, and `specs/` for the rules and results. What shapes the approach:

- MCP Toolbox tools are single parameterized Cypher statements. There is no code around them, and no include mechanism that we use.
- `get-current-person` already receives `username` as an authenticated parameter (`authServices`), hidden from the LLM and filled from the verified token.
- `tools.yaml` (no authentication, local development and tests) and `tools-auth.yaml` must stay in sync.
- The coverage of a responsibility is defined in crisalid-ikg, `docs/intents/responsibilities.md`. IKG stores no computed rights: clients evaluate coverage and dates themselves.
- crisalid-agents embeds any `semantic_xxx` parameter into its `semantic_xxx_vector` twin.

## Goals / Non-Goals

**Goals:**

- One access rule, written once and verifiably identical in every project tool.
- Deny by default: anything unexpected leads to public access or to no result.

**Non-Goals:**

- A policy engine or rights stored in the graph.
- Rights that depend on the position held.
- Protecting the graph from `execute-cypher-readonly`, which stays reserved to highly privileged users.

## Decisions

### 1. A canonical access block at the head of each statement

Each project tool starts with the same block, between two marker comments. It computes the set of top-level projects the user has full access to, once per call. This form was validated on Neo4j 2026.06, read-only:

```cypher
// >>> project access: identical in every project tool, see tests/test_project_access_block.py
CALL {
  OPTIONAL MATCH (me:Person)-[:HAS_IDENTIFIER]->(id:AgentIdentifier {type: 'local'})
  WHERE id.value IN [split($username, '@')[0], $username]
  WITH collect(DISTINCT me) AS mes
  CALL (mes) {
    UNWIND mes AS me
    MATCH (me)-[:HAS_RESPONSIBILITY]->(r:Responsibility)-[:HAS_TARGET]->(target:OrganizationUnit)
    WHERE (r.start_date IS NULL OR r.start_date <= date())
      AND (r.end_date IS NULL OR date() <= r.end_date)
    MATCH (unit:OrganizationUnit)-[:PART_OF|MEMBER_OF*0..]->(target)
    RETURN collect(DISTINCT unit) AS units
  }
  CALL (mes, units) {
    UNWIND mes AS agent RETURN agent
    UNION
    UNWIND units AS agent RETURN agent
    UNION
    UNWIND units AS unit MATCH (agent:Person)-[:MEMBER_OF|EMPLOYED_AT]->(unit) RETURN agent
  }
  MATCH (agent)-[:HAS_CONTRIBUTION]->(:ProjectContribution)-[:HAS_TARGET]->(:Project)-[:IS_PART_OF*0..]->(root:Project)
  WHERE NOT (root)-[:IS_PART_OF]->()
  RETURN collect(DISTINCT root) AS privileged_projects
}
WITH privileged_projects,
     ['awaiting_start', 'ongoing', 'completed'] AS public_project_statuses,
     ['granted', 'ongoing', 'completed'] AS public_funding_statuses
// <<< project access
```

The rest of the statement always follows the same steps:

```cypher
MATCH (p:Project) WHERE NOT (p)-[:IS_PART_OF]->()
WITH *, p IN privileged_projects AS full
WHERE full OR p.status IN public_project_statuses
// contributions
WHERE full OR NOT EXISTS { (c)-[:ASSOCIATED_TO]->(:Funding) }
   OR EXISTS { MATCH (c)-[:ASSOCIATED_TO]->(f:Funding) WHERE f.status IN public_funding_statuses }
// fundings
WHERE full OR f.status IN public_funding_statuses
// descriptions
WHERE full OR r.type = 'public'
```

- An unknown user gives empty lists, hence an empty set and public access.
- A null status fails the `IN` test, so the project is hidden.
- Statuses are allow-lists: a new status is hidden until it is added.

On a populated graph, the block plus the filtering of all contributions and fundings stayed well under a second, the longest for an administrator of the whole institution.

*Alternatives:*
- *Rights stored as edges by IKG*: simpler queries, but rights would be stale when a mandate starts or ends, since no event is sent then.
- *Two sets of tools, public and full*: the choice of the tool would be left to the LLM, which is not access control.
- *Filtering in crisalid-agents*: other MCP clients would bypass it.
- *Generating the YAML files from a template*: worth considering if more tools need the rule. For six tools, a test is lighter than a build step.

### 2. Static tests guard the block

A test that needs neither Neo4j nor the toolbox parses both YAML files and checks, for every tool whose statement mentions `Project`, `Funding` or `ProjectContribution`:

- the statement starts with the canonical block, identical everywhere;
- in `tools-auth.yaml`, `username` is bound to `preferred_username` and `authRequired` is set. Without this binding, the LLM could choose the user, so this is the most important check;
- the statements and parameters are the same in both files, apart from the `username` binding.

### 3. Username rule unchanged

Same rule as `get-current-person`: the domain of an eppn is dropped. This **assumes that only people of the institution can sign in to the Keycloak realm**, which is the case today. If the realm is opened to other institutions, `login@other-domain` would get the rights of the local `login`: the domain must then be checked first, in both places.

### 4. `uid` as the handle between tools

Project uids are built from the Oscar identifier, which is allowed for everybody. Lists return `uid` and `get-project` takes it. Access is evaluated again on each call, so knowing a uid gives no right.

### 5. Exact similarity rather than the vector index

`projects-by-theme` filters the texts the user can see, then computes `vector.similarity.cosine` on them, without `embeddable_embedding`.

- The index covers every type of text. Publications and concepts crowd out projects, which are a very small share of the texts. In a comparison on a few queries, the index missed some of the best projects even with thousands of candidates, and was slower than the exact computation.
- Filtering comes before scoring, so hidden descriptions cannot influence the results.

*Alternative:* a dedicated index on project texts. It needs a change in IKG and is only useful with far more projects.

The parameters are `semantic_theme` and `semantic_theme_vector`, as in `publications-by-theme`.

### 6. One result per list, with a total

Lists return a single row `{total, projects}` rather than one row per project. The agent can say "10 of 24" without a second call, and an empty result is explicit, whereas the toolbox serializes no row as null. `get-project` returns a row or none, like `get-publication`.

`total` only counts projects the user can see. Tools never report that something was hidden: `access: public` tells the agent that details may be missing, without revealing whether they exist.

### 7. Filters must not reveal hidden data

A filter or a sort on hidden data would disclose it. No tool filters or sorts by amount, and the filters by person, structure, funder or partner only use contributions and fundings that pass the filters of decision 1. Applications (`IS_ADDRESSEE_OF`, `IS_REQUESTER_IN`) are only read when `full` is true.

## Risks / Trade-offs

- [A new project tool is added without the block] → The static test detects it from the labels used in the statement.
- [`tools.yaml` takes `username` as a plain parameter, so the caller chooses who they are] → Same status as `get-current-person`: this file is for development and tests, and the Docker image runs `tools-auth.yaml`. The README will say so for project data.
- [Wrong or outdated memberships give too much access: `MEMBER_OF` and `EMPLOYED_AT` carry no dates in the graph] → Known gap in IKG, accepted. The rule follows the graph.
- [A responsibility high in the hierarchy, or in a supervising institution, gives access to many projects] → Intended by the coverage rule. Granting responsibilities is the control point.
- [Projects without an internal contributor have no user with full access] → Access stays closed. To be examined in crisalid-ikg.
- [The block is repeated six times in each file] → Accepted, see decision 1.
- [`CALL (x) { }` needs Neo4j 5.23 or later] → The CI runs the latest `neo4j:5-community` image. The README will state the minimum version.

## Migration Plan

1. Check that the responsibilities are loaded in the target graph.
2. Deploy the new toolbox image. The tools are additive and existing clients are unaffected.
3. Update the prompt of the restricted agent in crisalid-agents.

Rollback: redeploy the previous image. No data is written.
