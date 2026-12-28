# Proposal

## Why

Project data can only be reached through `execute-cypher-readonly`, in the `crisalid-unrestricted` toolset, which is reserved for highly privileged users because raw Cypher cannot be filtered. Other users cannot ask questions about projects, although part of this data is public and people taking part in a project, or responsible for an organization involved in it, are entitled to more. See `docs/intents/project-tools.md`.

## What Changes

- Add an access rule enforced inside the Cypher of each project tool, from the username of the access token. It decides, project by project, whether the user has full or public access.
- Add six curated tools:
  - `search-projects-by-name`: projects by acronym or name;
  - `projects-by-theme`: projects by semantic similarity;
  - `get-project`: details, participants, fundings and work packages of one project;
  - `list-person-projects`: projects of a person;
  - `list-organization-unit-projects`: projects of an internal structure, optionally with its sub-structures;
  - `list-projects-by-organization`: projects by funder or external partner.
- Add them to the `crisalid-restricted` and `crisalid-unrestricted` toolsets, not to `sorbobot`.
- Extend the test fixtures with synthetic projects, fundings and responsibilities.

No existing tool changes.

## Capabilities

### New Capabilities

- `project-access-control`: who has full or public access to a project, and what each level shows.
- `project-tools`: the curated tools answering questions about projects, their inputs and results.

### Modified Capabilities

None.

## Impact

- `mcp-toolbox/tools.yaml` and `mcp-toolbox/tools-auth.yaml`: six tools, two toolset lists. The `username` parameter of these tools joins the allowed differences between the two files.
- `tests/`: fixtures, embeddings loaded by `conftest.py`, new tests, toolset tests.
- `README.md` and `AGENTS.md`: tool list, authenticated parameters, project model, access rule.
- Depends on the responsibilities written by crisalid-ikg (`HAS_RESPONSIBILITY`). Without them, only participants have full access.

Out of scope, to be followed up separately:

- crisalid-agents: the prompt of the restricted agent must present these tools and the `access` value of each project.
- crisalid-ikg: some imported projects have no internal contributor, so nobody has full access to them.
- `publications-by-theme` uses `db.index.vector.queryNodes`, which recent Neo4j versions report as deprecated.
- The static graph schema (`mcp-toolbox/schema.md`) does not include responsibilities yet.
