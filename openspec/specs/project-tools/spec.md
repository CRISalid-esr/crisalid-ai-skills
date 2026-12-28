# project-tools Specification

## Purpose

Curated tools that let agents answer questions about research projects: finding them, describing them, and listing those of a person, a structure, a funder or a partner.

## Requirements

### Requirement: Toolsets serving the project tools
The six project tools SHALL be served by the `crisalid-restricted` and `crisalid-unrestricted` toolsets and MUST NOT be served by `sorbobot`. All of them SHALL enforce the `project-access-control` rules.

#### Scenario: Restricted toolset
- **WHEN** a client loads `crisalid-restricted`
- **THEN** the six project tools are present

#### Scenario: SorboBot toolset
- **WHEN** a client loads `sorbobot`
- **THEN** no project tool is present

### Requirement: Common shape of project lists
Search and list tools SHALL return one result holding `total`, the number of matching projects the user can see, and `projects`, at most `limit` of them. Each project SHALL have `uid`, `acronym`, `names`, `status`, `start_date`, `end_date` and `access`.

#### Scenario: More matches than the limit
- **WHEN** 12 visible projects match and `limit` is 10
- **THEN** `total` is 12 and `projects` has 10 entries

#### Scenario: No match
- **WHEN** no visible project matches
- **THEN** `total` is 0 and `projects` is empty

### Requirement: Lists hold top-level projects
Search and list tools SHALL return top-level projects only, each at most once. A match on a work package or task SHALL return the project that contains it.

#### Scenario: Contributor to a work package
- **WHEN** listing the projects of a person who contributes only to a work package
- **THEN** the containing project is returned, and the work package is not listed as a project

#### Scenario: Several contributions
- **WHEN** a structure has two contributions to the same project
- **THEN** the project is returned once

### Requirement: Filter by status
Search and list tools SHALL accept an optional project status and then return only the projects with this status. The filter MUST NOT widen what the user can see.

#### Scenario: Ongoing projects
- **WHEN** the status is `ongoing`
- **THEN** only ongoing projects are returned

#### Scenario: Hidden status
- **WHEN** a user with public access only asks for status `aborted`
- **THEN** `total` is 0

### Requirement: Search projects by name
`search-projects-by-name` SHALL find projects whose acronym or name contains the given text, ignoring case. Exact acronym matches SHALL come first, then partial acronym matches, then name matches.

#### Scenario: Acronym in another case
- **WHEN** the text is the acronym of a visible project in lower case
- **THEN** this project comes first

#### Scenario: Shared acronym
- **WHEN** two visible projects have the same acronym
- **THEN** both are returned

### Requirement: Search projects by theme
`projects-by-theme` SHALL rank projects by semantic similarity between the theme and the names and descriptions the user can see, best match first, each with its `score`. Every visible project with an embedded text SHALL be considered. Texts without a computed embedding SHALL be ignored.

#### Scenario: Closest project first
- **WHEN** the theme is closest to the public description of one visible project
- **THEN** this project comes first

#### Scenario: Many closer publications
- **WHEN** many publications are closer to the theme than any project
- **THEN** the matching projects are returned all the same

### Requirement: Get a project
`get-project` SHALL return, for the `uid` of a project or of one of its parts, the top-level project with its common fields, descriptions with their kind and language, participants, fundings and parts, limited to what the user can see.

#### Scenario: Uid of a work package
- **WHEN** the `uid` is that of a work package
- **THEN** the containing project is returned

#### Scenario: Hidden project
- **WHEN** the `uid` is that of a project the user cannot see
- **THEN** the result is empty, as for an unknown `uid`

### Requirement: Participants of a project
`get-project` SHALL return each participant once with its `uid`, kind (person, internal structure or external organization), display names and roles, covering contributions to the project and to its parts.

#### Scenario: Person with two roles
- **WHEN** a person has one contribution to the project and one to a work package, with different roles
- **THEN** the person appears once with both roles

### Requirement: Fundings of a project
`get-project` SHALL return each funding with its status, dates and the organizations providing the money. With full access, it SHALL add the amount and currency, the identifiers and the application with its status, applicants and addressees. An amount recorded as 0 means unknown and SHALL be returned as null.

#### Scenario: Unknown amount
- **WHEN** a user with full access gets a project whose funding amount is recorded as 0
- **THEN** the amount is null

#### Scenario: Public access
- **WHEN** a user with public access gets the same project
- **THEN** neither the amount nor the application is returned

### Requirement: List the projects of a person
`list-person-projects` SHALL return the visible projects to which the person given by `person_uid` contributes, each with the roles of this person.

#### Scenario: Signed-in user
- **WHEN** the user passes their own `person_uid`
- **THEN** all their projects are returned with `access` set to `full`, applications included

#### Scenario: Somebody else
- **WHEN** a user with public access lists the projects of another person who has a refused project
- **THEN** the refused project is neither returned nor counted

### Requirement: List the projects of an internal structure
`list-organization-unit-projects` SHALL return the visible projects to which the given internal structure contributes, with the roles held. On request, it SHALL include the projects of its sub-structures. Projects of its members alone MUST NOT be included.

#### Scenario: Structure alone
- **WHEN** sub-structures are not requested
- **THEN** only the projects of the structure itself are returned

#### Scenario: With sub-structures
- **WHEN** they are requested for an institution
- **THEN** the projects of the units attached to it are returned too

### Requirement: List projects by funder or partner
`list-projects-by-organization` SHALL find projects by part of the name of an external organization or internal structure, ignoring case, acting as funder, partner or either. Each project SHALL state the matching organizations and their capacity. Funding applications SHALL be searched only for projects with full access.

#### Scenario: Funder
- **WHEN** the capacity is funder and an organization with a matching name provides a visible funding
- **THEN** the project is returned with this organization as funder

#### Scenario: Addressee of an application
- **WHEN** a matching organization was only the addressee of an application of a visible project
- **THEN** the project is returned to users with full access and not to others
