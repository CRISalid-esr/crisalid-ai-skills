Project tools

Projects are currently accessible only through the crisalid-unrestricted toolset. 
This toolset will be made available only to users with high-level privileges because it is not possible to apply deterministic permission controls to it.
To see the associated prompt in crisalid-agents : agents/generic_agent/mcp_toolbox_unrestricted_prompt.md

We want to add several tools that allow users to access project data.
Not all projects are visible to everyone, and even when they are visible, access to certain attributes is restricted.
Projects have the following statuses:
* “aborted”
* ‘completed’
* “in_preparation”
* “ongoing”
* “awaiting_start”

Fundings attached to projects have the following statuses:
* "not_granted"
* "completed"
* "requested"
* "ongoing"
* "granted"

Non-privileged users should only see awaiting_start/ongoing/completed projects and granted/ongoing/completed fundings.
They should never see funding applications.
Contributions associated with a funding they cannot see must be hidden too: an organization linked to a visible project only through a requested or not granted funding must not appear among its participants.
When a project has descriptions, they should only see public ones, never internal or generated, as they are extracted from confidential documents.
This also applies to semantic search: internal and generated descriptions must be excluded before similarity is computed, otherwise a match would reveal their content.
They should never see "local" funding identifiers, nor monetary amounts. Oscar identifiers of projects and fundings (including the `uid`, which is built from them) are allowed.

A user is considered privileged with respect to a project and its funding if:
- the user is a participant in a project (the user has a ProjectContribution to the project, regardless of the role)
- the user holds a responsibility within an organization that has a ProjectContribution to the project, regardless of the role, or one of whose members has a ProjectContribution, regardless of the role.
Considered responsibilities include all ResponsibilityPositions, whether they are “organizational” or “access_control.” 
Only current responsibilities count: no `start_date` or `start_date` <= today, and no `end_date` or today <= `end_date` (inclusive).
Responsibilities in parent structures cascade down to all child structures, whether via PART_OF or MEMBER_OF relationships (both directed from child to parent), of any length and in any order.
Members of an organization are the people linked to it by MEMBER_OF, or by EMPLOYED_AT for institutions. This is the "Coverage" rule of the crisalid-ikg intent (docs/intents/responsibilities.md).

The goal is therefore twofold:
- To design a way to write Cypher queries that use the username parameter injected via the Keycloak token to enforce this access strategy.
- To compile a list of basic tools useful for users who want to ask questions whose answers involve project data.

It’s important to remember that the literals (titles and descriptions) associated with projects have embeddings, and that crisalid-agents is able to calculate embeddings to send them as query parameters.
