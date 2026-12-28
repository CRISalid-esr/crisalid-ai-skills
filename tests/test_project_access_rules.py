"""Scenarios of the project-access-control spec, through get-project."""

import pytest

from tests.project_access import (
    HIDDEN_PROJECTS,
    PUBLIC_PROJECTS,
    USERS,
    expected_access,
    leaks,
    rows,
)

OUTSIDER = "pa-outsider"


@pytest.fixture
def access(call_project_tool):
    """Access of a user to a project: full, public, or None when nothing is returned."""

    async def _access(user, uid):
        data = rows(await call_project_tool("get-project", user, uid=uid))
        assert len(data) <= 1
        return data[0]["access"] if data else None

    return _access


@pytest.mark.parametrize(
    "user, project, expected",
    [
        # Identity
        pytest.param("pa-unit-director@univ.example", "mk-prep", "full", id="eppn"),
        pytest.param("service-account-batch", "pa-main", "public", id="service account"),
        pytest.param("service-account-batch", "mk-prep", None, id="service account, hidden"),
        pytest.param("", "pa-main", "public", id="empty username"),
        pytest.param("", "mk-prep", None, id="empty username, hidden"),
        # Participants
        pytest.param("pa-participant", "mk-aborted", "full", id="PI of a refused project"),
        pytest.param("pa-participant", "pa-main", "public", id="another project"),
        pytest.param("pa-participant", "mk-prep", None, id="another project, hidden"),
        pytest.param("pa-participant-director", "mk-sibling", "full", id="director, as participant"),
        pytest.param("pa-participant-director", "mk-nostatus", "full", id="participant, as director"),
        # An applicant is not a participant
        pytest.param(OUTSIDER, "mk-prep", None, id="applicant without contribution"),
        # Responsibilities
        pytest.param("pa-unit-director", "mk-prep", "full", id="host laboratory"),
        pytest.param("pa-unit-director", "pa-member-only", "full", id="project of a member"),
        pytest.param("pa-inst-admin", "mk-employee", "full", id="project of an employee"),
        pytest.param("pa-inst-admin", "mk-prep", "full", id="access_control position"),
        # Coverage
        pytest.param("pa-inst-admin", "mk-team", "full", id="mixed chain"),
        pytest.param("pa-team-leader", "mk-team", "full", id="own team"),
        pytest.param("pa-team-leader", "pa-main", "public", id="parent structure"),
        pytest.param("pa-team-leader", "mk-prep", None, id="parent structure, hidden"),
        pytest.param("pa-unit-director", "pa-awaiting", "public", id="sibling structure"),
        pytest.param("pa-unit-director", "mk-sibling", None, id="sibling structure, hidden"),
        pytest.param("pa-inst-admin", "mk-nostatus", "full", id="first supervising institution"),
        pytest.param("pa-inst2-admin", "mk-nostatus", "full", id="second supervising institution"),
        pytest.param("pa-inst2-admin", "mk-prep", None, id="unit of the other institution"),
        # Dates
        pytest.param("pa-past", "mk-prep", None, id="past mandate"),
        pytest.param("pa-future", "mk-prep", None, id="future mandate"),
        pytest.param("pa-last-day", "mk-prep", "full", id="last day"),
        pytest.param("pa-undated", "mk-prep", "full", id="no dates"),
        pytest.param("pa-moved", "mk-prep", None, id="expired mandate of two"),
        pytest.param("pa-moved", "mk-sibling", "full", id="current mandate of two"),
        # Work packages
        pytest.param("pa-wp-contributor", "pa-main", "full", id="work package contributor"),
        pytest.param("pa-wp-contributor", "pa-main-task", "full", id="other part"),
        pytest.param("pa-task-contributor", "pa-main", "full", id="task contributor"),
    ],
)
async def test_scenario(access, user, project, expected):
    assert await access(user, project) == expected


@pytest.mark.parametrize("project", sorted(PUBLIC_PROJECTS))
async def test_started_projects_are_public(access, project):
    assert await access(OUTSIDER, project) == "public"


@pytest.mark.parametrize("project", sorted(HIDDEN_PROJECTS))
async def test_hidden_project_is_like_an_unknown_one(call_project_tool, project):
    hidden = await call_project_tool("get-project", OUTSIDER, uid=project)
    unknown = await call_project_tool("get-project", OUTSIDER, uid="no-such-project")
    assert hidden == unknown
    assert rows(hidden) == []


@pytest.mark.parametrize("user", USERS)
async def test_access_of_each_user_to_each_project(access, user):
    actual = {uid: await access(user, uid) for uid in PUBLIC_PROJECTS | HIDDEN_PROJECTS}
    assert {uid: a for uid, a in actual.items() if a} == expected_access(user)


async def test_public_access_hides_confidential_data(call_project_tool):
    raw = await call_project_tool("get-project", OUTSIDER, uid="pa-main")
    assert leaks(OUTSIDER, raw) == []
    project = rows(raw)[0]
    assert {f["uid"]: f["status"] for f in project["fundings"]} == {
        "pa-funding-ongoing": "ongoing",
        "pa-funding-wp": "granted",
    }
    assert {d["kind"] for d in project["descriptions"]} == {"public"}
    # Contributions without funding, or tied to a visible one, are shown.
    assert {p["uid"] for p in project["participants"]} == {
        "pa-unit",
        "pa-unit-grant",
        "pa-partner",
        "pa-two-roles",
        "pa-wp-contributor",
        "pa-task-contributor",
    }


async def test_full_access_shows_a_pending_application(call_project_tool):
    raw = await call_project_tool("get-project", "pa-unit-director", uid="mk-prep")
    project = rows(raw)[0]
    assert project["status"] == "in_preparation"
    [funding] = project["fundings"]
    assert funding["status"] == "requested"
    assert funding["amount"] == 444444.5
    assert funding["currency"] == "EUR"
    assert funding["application"]["status"] == "submitted"
    assert [a["uid"] for a in funding["application"]["applicants"]] == [OUTSIDER]
    assert [a["uid"] for a in funding["application"]["addressees"]] == ["pa-funder"]


async def test_full_access_shows_all_the_project(call_project_tool):
    raw = await call_project_tool("get-project", "pa-unit-director", uid="pa-main")
    project = rows(raw)[0]
    assert {d["kind"] for d in project["descriptions"]} == {"public", "internal", "generated"}
    assert {f["status"] for f in project["fundings"]} == {
        "ongoing",
        "granted",
        "not_granted",
        "requested",
        "planned",
        "terminated",
        None,
    }
    assert {"pa-unit-refused", "mk-main-person"} <= {p["uid"] for p in project["participants"]}
