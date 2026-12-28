# project-access-control Specification

## Purpose

Defines who has full or public access to a research project, and which projects and data each level of access shows, so that project data can be served to users who are not highly privileged.

## Requirements

### Requirement: Identity comes from the access token
In the authenticated configuration, project tools SHALL identify the user from the `preferred_username` claim of the verified token. The username MUST NOT be visible to, or supplied by, the caller. It SHALL be resolved to a person by the same rule as `get-current-person`.

#### Scenario: Username hidden from the caller
- **WHEN** a client loads a project tool from the authenticated toolbox
- **THEN** the tool declares no username among the inputs the caller can fill

#### Scenario: Username given as an eppn
- **WHEN** the token carries `login@domain` and a person has the local identifier `login`
- **THEN** the user is identified as that person

#### Scenario: Username supplied by the caller
- **WHEN** a caller with a valid token also sends the username of another person
- **THEN** the call is refused or the supplied value is ignored, and the other person's rights are never applied

#### Scenario: Missing or invalid token
- **WHEN** a project tool is called without a token, or with one that is expired, wrongly signed or issued for another audience
- **THEN** the call is refused and no project data is returned

### Requirement: Unknown users have public access
A user who matches no person of the graph SHALL have public access to projects, never full access and never an error.

#### Scenario: Service account
- **WHEN** a project tool is called with the token of a service account
- **THEN** it returns only what public access shows

#### Scenario: Empty username
- **WHEN** the username is empty
- **THEN** the tool returns only what public access shows

### Requirement: Participants have full access
A user who has a contribution to a project, whatever its role, SHALL have full access to that project.

#### Scenario: Principal investigator of a refused project
- **WHEN** the user is principal investigator of a project with status `aborted`
- **THEN** the user has full access to that project

#### Scenario: Another project
- **WHEN** the user takes part in one project and asks for another they have no link to
- **THEN** the user has public access to the other project

#### Scenario: Participant who is also a director
- **WHEN** the user takes part in a project of another laboratory and directs their own
- **THEN** the user has full access to that project and to those of their own laboratory

### Requirement: People responsible for an organization have full access
A user holding a current responsibility SHALL have full access to every project to which a covered organization, or one of its members, contributes, whatever the role. All positions count, `organizational` as well as `access_control`. Members are people linked by `MEMBER_OF` or `EMPLOYED_AT`.

#### Scenario: Director of the host laboratory
- **WHEN** the user directs a laboratory that is host structure of a project
- **THEN** the user has full access to that project

#### Scenario: Project of a member
- **WHEN** a member of the user's laboratory takes part in a project to which the laboratory does not contribute
- **THEN** the user has full access to that project

#### Scenario: Employee of an institution
- **WHEN** the user holds a responsibility in an institution, and a project's only contributor is a person employed there
- **THEN** the user has full access to that project

#### Scenario: Functional administrator
- **WHEN** the user's only responsibility has a position of category `access_control`
- **THEN** it gives the same access as an `organizational` one

### Requirement: Responsibilities cover sub-structures
A responsibility SHALL cover its target organization and every organization from which a chain of `PART_OF` or `MEMBER_OF` links, of any length and in any order, goes up to the target. It MUST NOT cover the parents of the target.

#### Scenario: Mixed chain
- **WHEN** the user holds a responsibility in an institution, a unit is `MEMBER_OF` it and a team is `PART_OF` that unit
- **THEN** the user has full access to the projects of the team

#### Scenario: Parent structure
- **WHEN** the user holds a responsibility in a team only
- **THEN** a project of the parent unit, to which no member of the team contributes, stays in public access

#### Scenario: Sibling structure
- **WHEN** the user directs a unit, and another unit of the same institution, with no member in common, hosts a project
- **THEN** the user has public access to that project

#### Scenario: Unit with two supervising institutions
- **WHEN** a unit is `MEMBER_OF` two institutions, with different supervision positions, and the user holds a responsibility in either one
- **THEN** the user has full access to the projects of the unit

### Requirement: Only current responsibilities count
A responsibility SHALL count only if it has no start date or a start date not after today, and no end date or an end date not before today.

#### Scenario: Past mandate
- **WHEN** the user's only responsibility ended yesterday
- **THEN** it gives no access

#### Scenario: Future mandate
- **WHEN** the user's only responsibility starts tomorrow
- **THEN** it gives no access

#### Scenario: Last day
- **WHEN** the responsibility ends today
- **THEN** it still gives full access

#### Scenario: Responsibility without dates
- **WHEN** the responsibility has neither a start date nor an end date
- **THEN** it gives full access

#### Scenario: Expired and current responsibilities
- **WHEN** the user holds an expired responsibility in one unit and a current one in another
- **THEN** the user has full access to the projects of the second unit only

### Requirement: Work packages follow their project
Access SHALL be decided on the top-level project and apply to all its work packages and tasks. A contribution to a part SHALL give full access to the whole project.

#### Scenario: Contributor to a work package
- **WHEN** the user contributes only to a work package of a project
- **THEN** the user has full access to the project and all its parts

### Requirement: Projects visible with public access
With public access, only projects with status `awaiting_start`, `ongoing` or `completed` SHALL be returned. A hidden project MUST be indistinguishable from one that does not exist, including in counts.

#### Scenario: Pending or abandoned project
- **WHEN** a user with public access searches for a project with status `in_preparation` or `aborted`
- **THEN** the result is the same as for a project that does not exist

#### Scenario: Project without a known status
- **WHEN** a top-level project has no status
- **THEN** it is hidden from users with public access

### Requirement: Fundings visible with public access
With public access, only fundings with status `granted`, `ongoing` or `completed` SHALL be returned. Monetary amounts, `local` funding identifiers and funding applications, with their applicants and addressees, MUST NOT be.

#### Scenario: Earlier refused funding
- **WHEN** a visible project has a `not_granted` and an `ongoing` funding
- **THEN** only the `ongoing` one is returned, without its amount or its `local` identifier

#### Scenario: Oscar identifiers
- **WHEN** a visible project or funding has an `oscar` identifier
- **THEN** this identifier may be returned

### Requirement: Contributions tied to hidden fundings are hidden
With public access, a contribution associated with a funding SHALL be returned or used to select a project only if that funding is visible. Contributions associated with no funding SHALL be visible.

#### Scenario: Structure linked to a refused funding only
- **WHEN** a structure contributes to a visible project only through a `not_granted` funding
- **THEN** it is not among the participants, and the project is not in the list of projects of this structure

### Requirement: Descriptions visible with public access
With public access, only descriptions of kind `public` SHALL be returned or used for searching. `internal` and `generated` descriptions MUST influence neither the results nor their scores.

#### Scenario: Theme found in an internal description only
- **WHEN** a user with public access searches a theme that only the `internal` description of a visible project matches
- **THEN** the project's score is the one given by its name and public descriptions alone

### Requirement: Full access shows all project data
With full access, tools SHALL return the project whatever its status, all its fundings with amounts, identifiers and applications, all its contributions, and all its descriptions with their kind.

#### Scenario: Director and pending application
- **WHEN** a laboratory director asks for a project of the laboratory with status `in_preparation`
- **THEN** the project is returned with its requested funding, amount and application

### Requirement: Access level is stated
Each project returned SHALL carry an `access` value, `full` or `public`, telling which level applied to it for this user.

#### Scenario: Mixed list
- **WHEN** a list holds a project the user takes part in and another one that is only public
- **THEN** the first has `access` set to `full` and the second to `public`
