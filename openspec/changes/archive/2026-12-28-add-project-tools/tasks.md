# Tasks

Each tool is added to `tools.yaml` and `tools-auth.yaml` with the canonical access block, and at the same time to the `crisalid-restricted` and `crisalid-unrestricted` toolsets of both files and to `tests/test_mcp_toolbox_toolsets.py`, since the tests load tools through the toolsets.

## 1. Access block and fixtures

- [x] 1.1 Add synthetic data to `tests/fixtures/graph.cypher`: an institution, a unit (`MEMBER_OF`) and its team (`PART_OF`), and one user of each kind (participant, work package contributor, unit director, team leader, institution administrator with an `access_control` position, past, future, ending-today and undated mandates, one expired mandate plus a current one in another unit, a participant who is also a director). Add a sibling unit with no common member and a unit supervised by two institutions. Use `date()` arithmetic for mandates. Verify the fixtures load and the existing tests still pass
- [x] 1.2 Add synthetic projects to the fixtures: one per status plus one without status, a shared acronym, a work package, a project with a `not_granted` and an `ongoing` funding, a structure linked only to the `not_granted` one, a member-only and an employee-only project, the three kinds of description, an amount of 0, `local` and `oscar` identifiers, applications with applicants and addressees. Give each hidden value a unique marker (amount, `local` identifier, internal and generated descriptions, name of a hidden project, applicant, addressee, structure tied to a refused funding). Verify with a count by status
- [x] 1.3 Set test embeddings on project names and descriptions in `tests/conftest.py`, with a distinct vector for an `internal` description and one text left without embedding. Verify the existing semantic search tests still pass
- [x] 1.4 Add `tests/test_project_access_block.py`, the static checks of design decision 2. Verify it fails on a statement whose block is altered and on a missing `authServices` binding

## 2. Get a project

- [x] 2.1 Add `get-project` to `tools.yaml` and `tools-auth.yaml`. Verify the static and toolset tests pass
- [x] 2.2 Test the access rules through `get-project`, covering every scenario of `specs/project-access-control/spec.md` except search scores and lists. Verify they pass for each kind of user, unknown and empty usernames included
- [x] 2.3 Test the content of `get-project`: uid of a work package, participant with two roles, unknown amount, fundings and applications by access level. Verify they pass

## 3. Search tools

- [x] 3.1 Add `search-projects-by-name` to both files, with tests for ranking, case, shared acronym, status filter, `total` and `limit`, and hidden projects. Verify they pass
- [x] 3.2 Add `projects-by-theme` to both files, with tests for ranking, a theme matching an `internal` description only (public and full access), a text without embedding, and closer publications. Verify they pass

## 4. List tools

- [x] 4.1 Add `list-person-projects` to both files, with tests for one's own projects, another person's hidden projects, and a work package contributor. Verify they pass
- [x] 4.2 Add `list-organization-unit-projects` to both files, with tests with and without sub-structures, a structure linked to a refused funding only, and double contributions. Verify they pass
- [x] 4.3 Add `list-projects-by-organization` to both files, with tests for funder, partner, either, and an addressee of an application by access level. Verify they pass

## 5. Documentation

- [x] 5.1 Update `README.md`: tool list, authenticated parameters (`get-current-person` is no longer the only tool using one), access rule, assumption on the Keycloak realm, development-only status of `tools.yaml`, minimum Neo4j version. Verify that `grep -n "only tool" README.md` finds no outdated statement
- [x] 5.2 Update `AGENTS.md`: toolset table, allowed differences between the two files, project and responsibility model, canonical block and its test, embeddable types `project_name` and `project_description`. Verify each statement against the YAML files

## 6. Access tests across all tools

- [x] 6.1 Add `tests/test_project_access_matrix.py`: call each of the six tools as each kind of user, with inputs that target the hidden data, and fail if a marker appears in a result where the spec hides it. Also compare the projects and `access` values with an explicit expected list per user, so that access that is too strict fails as well. Read the project tools from the toolset, so that a new one without a test case fails. Verify it passes
- [x] 6.2 Check that the tests detect errors: on a temporary copy of `tools.yaml`, remove or alter one access condition at a time (project status, contribution, funding and description filters of each tool, responsibility dates, cascade) and run the tests. Verify at least one test fails each time, and add the missing test otherwise
- [x] 6.3 Add automated token tests against a toolbox running `tools-auth.yaml`, with a small local identity provider serving a discovery document and test keys generated at run time: valid token of a director and of a service account, missing, expired, wrongly signed and wrong-audience tokens, and a username supplied by the caller. Run them in the CI. Verify they pass, and that they fail when the `authServices` binding of one tool is removed

## 7. Integration checks

- [x] 7.1 Run `uv run ruff check .` and `uv run pytest tests/ -v`. Verify both pass
- [x] 7.2 Run `diff mcp-toolbox/tools.yaml mcp-toolbox/tools-auth.yaml`. Verify it only shows the allowed differences
- [x] 7.3 Against the real Keycloak, start the toolbox with `tools-auth.yaml` and call a project tool with a user token and with a service account token. Verify that `username` is absent from the tool inputs and that the access levels are as expected
- [x] 7.4 Check `git diff --cached` before committing. Verify it holds no real data or credentials
