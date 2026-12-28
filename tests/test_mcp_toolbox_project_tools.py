"""Results of the project tools (project-tools spec). Access rules: test_project_access_*.py."""

import pytest

from tests.project_access import access_by_uid, axis, rows

OUTSIDER = "pa-outsider"
DIRECTOR = "pa-unit-director"
LIST_FIELDS = {"uid", "acronym", "names", "status", "start_date", "end_date", "access"}


@pytest.fixture
def get_project(call_project_tool):
    async def _get(user, uid):
        [project] = rows(await call_project_tool("get-project", user, uid=uid))
        return project

    return _get


@pytest.fixture
def list_projects(call_project_tool):
    """Call a search or list tool, which always returns one row."""

    async def _list(tool_name, user, **arguments):
        [listing] = rows(await call_project_tool(tool_name, user, **arguments))
        assert set(listing) == {"total", "projects"}
        uids = [p["uid"] for p in listing["projects"]]
        assert len(uids) == len(set(uids)), "a project is listed twice"
        for project in listing["projects"]:
            assert LIST_FIELDS <= set(project)
        return listing

    return _list


def uids(listing):
    return [p["uid"] for p in listing["projects"]]


# --- get-project ---


@pytest.mark.parametrize("uid", ["pa-main-wp", "pa-main-task"])
async def test_uid_of_a_part_returns_the_project(get_project, uid):
    project = await get_project(OUTSIDER, uid)
    assert project == await get_project(OUTSIDER, "pa-main")
    assert project["uid"] == "pa-main"


async def test_project_fields(get_project):
    project = await get_project(OUTSIDER, "pa-main")
    assert LIST_FIELDS <= set(project)
    assert project["acronym"] == "PAMAIN"
    assert project["names"] == ["Colour stability of paint"]
    assert project["start_date"] == "2024-01-01"
    assert project["descriptions"] == [
        {"kind": "public", "language": "en", "value": "Public summary of the paint project"}
    ]


async def test_project_parts(get_project):
    parts = {p["uid"]: p for p in (await get_project(OUTSIDER, "pa-main"))["parts"]}
    assert set(parts) == {"pa-main-wp", "pa-main-task"}
    assert parts["pa-main-wp"]["kind"] == "work_package"
    assert parts["pa-main-wp"]["parent_uid"] == "pa-main"
    assert parts["pa-main-task"]["kind"] == "task"
    assert parts["pa-main-task"]["parent_uid"] == "pa-main-wp"


async def test_participants(get_project):
    participants = (await get_project(OUTSIDER, "pa-main"))["participants"]
    by_uid = {p["uid"]: p for p in participants}
    assert len(by_uid) == len(participants)
    # One contribution to the project, the other to its work package.
    assert set(by_uid["pa-two-roles"]["roles"]) == {"principal_investigator", "project_manager"}
    assert by_uid["pa-two-roles"]["kind"] == "person"
    assert by_uid["pa-unit"]["kind"] == "internal_structure"
    assert by_uid["pa-unit"]["names"] == ["PACU", "Paint Chemistry Unit"]
    assert by_uid["pa-partner"]["kind"] == "external_organization"
    assert by_uid["pa-partner"]["names"] == ["Paext Partner University"]


async def test_fundings_with_full_access(get_project):
    fundings = {f["uid"]: f for f in (await get_project(DIRECTOR, "pa-main"))["fundings"]}
    funding = fundings["pa-funding-ongoing"]
    assert funding["amount"] == 111111.5
    assert {i["type"] for i in funding["identifiers"]} == {"oscar", "local"}
    assert [p["uid"] for p in funding["providers"]] == ["pa-funder"]
    assert [a["uid"] for a in funding["application"]["applicants"]] == ["mk-main-applicant"]
    assert [a["uid"] for a in funding["application"]["addressees"]] == ["mk-main-addressee"]
    # Recorded as 0: unknown.
    assert fundings["pa-funding-wp"]["amount"] is None


async def test_fundings_with_public_access(get_project):
    for funding in (await get_project(OUTSIDER, "pa-main"))["fundings"]:
        assert set(funding) == {"uid", "status", "start_date", "end_date", "providers"}
        assert [p["uid"] for p in funding["providers"]] == ["pa-funder"]


# --- search-projects-by-name ---


# In both ranking tests, the alphabetical order of the acronyms would give another result.


async def test_name_search_ranks_partial_acronyms_before_names(list_projects):
    # The acronym of pa-main, part of the one of pa-member-only, part of the name of pa-awaiting.
    listing = await list_projects("search-projects-by-name", OUTSIDER, name="pamain")
    assert uids(listing) == ["pa-main", "pa-member-only", "pa-awaiting"]


async def test_name_search_ranks_shared_exact_acronyms_first(list_projects):
    # The acronym of two projects, part of the one of a work package of pa-main.
    listing = await list_projects("search-projects-by-name", OUTSIDER, name="pashared")
    assert uids(listing) == ["pa-awaiting", "pa-completed", "pa-main"]


async def test_name_search_finds_the_project_of_a_part(list_projects):
    listing = await list_projects("search-projects-by-name", OUTSIDER, name="humidity")
    assert uids(listing) == ["pa-main"]


async def test_name_search_status_filter(list_projects):
    listing = await list_projects(
        "search-projects-by-name", OUTSIDER, name="pashared", status="completed"
    )
    assert uids(listing) == ["pa-completed"]


async def test_name_search_total_exceeds_limit(list_projects):
    listing = await list_projects("search-projects-by-name", OUTSIDER, name="pa", limit=3)
    assert listing["total"] == 4
    assert len(listing["projects"]) == 3


async def test_name_search_hidden_projects(list_projects):
    listing = await list_projects("search-projects-by-name", OUTSIDER, name="mk-prep")
    assert listing == {"total": 0, "projects": []}
    listing = await list_projects("search-projects-by-name", DIRECTOR, name="mk-prep")
    assert access_by_uid(listing) == {"mk-prep": "full"}


@pytest.mark.parametrize(
    "tool, arguments",
    [
        ("search-projects-by-name", {"name": "paint"}),
        ("projects-by-theme", {"semantic_theme": "t", "semantic_theme_vector": axis(20)}),
        ("list-person-projects", {"person_uid": "pa-participant"}),
        (
            "list-organization-unit-projects",
            {"organization_unit_uid": "pa-inst", "include_sub_structures": True},
        ),
        ("list-projects-by-organization", {"organization_name": "paint"}),
    ],
)
async def test_status_filter_does_not_widen_access(list_projects, tool, arguments):
    listing = await list_projects(tool, OUTSIDER, status="aborted", **arguments)
    assert listing == {"total": 0, "projects": []}


@pytest.mark.parametrize(
    "tool, arguments",
    [
        ("projects-by-theme", {"semantic_theme": "t", "semantic_theme_vector": axis(10)}),
        ("list-person-projects", {"person_uid": "pa-colleague"}),
        (
            "list-organization-unit-projects",
            {"organization_unit_uid": "pa-inst", "include_sub_structures": True},
        ),
        ("list-projects-by-organization", {"organization_name": "paint"}),
    ],
)
async def test_status_filter(list_projects, tool, arguments):
    everything = await list_projects(tool, "pa-inst-admin", limit=100, **arguments)
    statuses = {p["status"] for p in everything["projects"]}
    assert "aborted" in statuses and len(statuses) > 1
    listing = await list_projects(tool, "pa-inst-admin", status="aborted", **arguments)
    assert {p["status"] for p in listing["projects"]} == {"aborted"}


# --- projects-by-theme ---


@pytest.fixture
def by_theme(list_projects):
    async def _search(user, vector, **arguments):
        listing = await list_projects(
            "projects-by-theme",
            user,
            semantic_theme="a theme",
            semantic_theme_vector=vector,
            **arguments,
        )
        scores = [p["score"] for p in listing["projects"]]
        assert scores == sorted(scores, reverse=True)
        return listing

    return _search


async def test_theme_ranks_the_closest_project_first(by_theme):
    # Axis 11: the public description of pa-main. Axis 14: the name of pa-awaiting.
    listing = await by_theme(OUTSIDER, axis(11))
    assert uids(listing)[0] == "pa-main"
    assert listing["projects"][0]["score"] == pytest.approx(1.0)
    assert uids(await by_theme(OUTSIDER, axis(14)))[0] == "pa-awaiting"


async def test_theme_finds_the_project_of_a_part(by_theme):
    listing = await by_theme(OUTSIDER, axis(19))
    assert uids(listing)[0] == "pa-main"
    assert listing["projects"][0]["score"] == pytest.approx(1.0)


@pytest.mark.parametrize("dimension", [12, 13], ids=["internal", "generated"])
async def test_theme_ignores_descriptions_hidden_from_the_user(by_theme, dimension):
    # An unrelated theme scores 0.5: the hidden description must not raise the score.
    public = await by_theme(OUTSIDER, axis(dimension))
    assert {p["uid"]: p["score"] for p in public["projects"]}["pa-main"] == pytest.approx(0.5)
    full = await by_theme(DIRECTOR, axis(dimension))
    assert uids(full)[0] == "pa-main"
    assert full["projects"][0]["score"] == pytest.approx(1.0)


async def test_theme_ignores_texts_without_computed_embedding(by_theme):
    # The only text of pa-completed holds a stale vector along axis 15.
    listing = await by_theme(OUTSIDER, axis(15), limit=100)
    assert set(uids(listing)) == {"pa-main", "pa-awaiting", "pa-member-only"}
    assert listing["total"] == 3


async def test_theme_is_not_crowded_out_by_publications(by_theme):
    # 150 publication titles are on axis 18, closer than any project.
    listing = await by_theme(OUTSIDER, axis(18), limit=1)
    assert uids(listing) == ["pa-member-only"]
    assert listing["total"] == 3


# --- list-person-projects ---


async def test_own_projects(list_projects):
    listing = await list_projects(
        "list-person-projects", "pa-participant", person_uid="pa-participant"
    )
    assert access_by_uid(listing) == {"mk-aborted": "full"}
    assert listing["projects"][0]["roles"] == ["principal_investigator"]


async def test_projects_of_another_person(list_projects):
    listing = await list_projects("list-person-projects", OUTSIDER, person_uid="pa-participant")
    assert listing == {"total": 0, "projects": []}


@pytest.mark.parametrize("person", ["pa-wp-contributor", "pa-task-contributor"])
async def test_projects_of_a_contributor_to_a_part(list_projects, person):
    listing = await list_projects("list-person-projects", OUTSIDER, person_uid=person)
    assert access_by_uid(listing) == {"pa-main": "public"}


async def test_roles_of_a_person(list_projects):
    listing = await list_projects("list-person-projects", OUTSIDER, person_uid="pa-two-roles")
    [project] = listing["projects"]
    assert set(project["roles"]) == {"principal_investigator", "project_manager"}


async def test_person_linked_to_a_refused_funding_only(list_projects):
    listing = await list_projects("list-person-projects", OUTSIDER, person_uid="mk-main-person")
    assert listing["total"] == 0
    listing = await list_projects("list-person-projects", DIRECTOR, person_uid="mk-main-person")
    assert access_by_uid(listing) == {"pa-main": "full"}


# --- list-organization-unit-projects ---


async def test_projects_of_a_structure_alone(list_projects):
    listing = await list_projects(
        "list-organization-unit-projects", DIRECTOR, organization_unit_uid="pa-unit"
    )
    # Neither the projects of the team, nor pa-member-only, to which only a member contributes.
    assert uids(listing) == ["pa-main", "mk-prep"]
    [structure] = listing["projects"][0]["structures"]
    assert structure["uid"] == "pa-unit"
    assert set(structure["roles"]) == {"host_structure", "managing_structure"}


async def test_projects_of_a_structure_and_its_sub_structures(list_projects):
    arguments = {"organization_unit_uid": "pa-inst", "include_sub_structures": True}
    listing = await list_projects("list-organization-unit-projects", OUTSIDER, **arguments)
    assert uids(listing) == ["pa-awaiting", "pa-main", "pa-completed"]
    listing = await list_projects(
        "list-organization-unit-projects", OUTSIDER, organization_unit_uid="pa-inst"
    )
    assert listing["total"] == 0


async def test_structure_linked_to_a_refused_funding_only(list_projects):
    arguments = {"organization_unit_uid": "pa-unit-refused"}
    listing = await list_projects("list-organization-unit-projects", OUTSIDER, **arguments)
    assert listing["total"] == 0
    listing = await list_projects("list-organization-unit-projects", DIRECTOR, **arguments)
    assert access_by_uid(listing) == {"pa-main": "full"}


# --- list-projects-by-organization ---


@pytest.fixture
def by_organization(list_projects):
    """{project uid: {organization uid: capacities}}"""

    async def _search(user, name, **arguments):
        listing = await list_projects(
            "list-projects-by-organization", user, organization_name=name, **arguments
        )
        return {
            p["uid"]: {o["uid"]: set(o["capacities"]) for o in p["organizations"]}
            for p in listing["projects"]
        }

    return _search


async def test_projects_by_funder_and_partner(by_organization):
    funder = {"pa-funder": {"funder"}}
    partner = {"pa-partner": {"partner"}}
    assert await by_organization(OUTSIDER, "PAEXT", capacity="funder") == {"pa-main": funder}
    assert await by_organization(OUTSIDER, "PAEXT", capacity="partner") == {"pa-main": partner}
    assert await by_organization(OUTSIDER, "PAEXT") == {"pa-main": funder | partner}


async def test_projects_by_internal_structure(by_organization):
    assert await by_organization(OUTSIDER, "pacu") == {"pa-main": {"pa-unit": {"partner"}}}


async def test_people_are_not_organizations(by_organization):
    assert await by_organization(DIRECTOR, "User pa-") == {}


async def test_projects_by_application(by_organization):
    assert await by_organization(OUTSIDER, "main addressee") == {}
    assert await by_organization(OUTSIDER, "main applicant") == {}
    addressee = {"pa-main": {"mk-main-addressee": {"application_addressee"}}}
    applicant = {"pa-main": {"mk-main-applicant": {"applicant"}}}
    assert await by_organization(DIRECTOR, "main addressee") == addressee
    assert await by_organization(DIRECTOR, "main addressee", capacity="partner") == {}
    assert await by_organization(DIRECTOR, "main applicant") == applicant
    assert await by_organization(DIRECTOR, "main applicant", capacity="funder") == {}


@pytest.mark.parametrize("name", ["refused funder", "refused structure"])
async def test_organization_of_a_refused_funding(by_organization, name):
    assert await by_organization(OUTSIDER, name) == {}
    assert set(await by_organization(DIRECTOR, name)) == {"pa-main"}
