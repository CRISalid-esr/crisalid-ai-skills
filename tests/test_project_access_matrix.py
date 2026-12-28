"""Every project tool called as every kind of user, with inputs aimed at the hidden data.

Two checks for each call: no hidden value in the raw result, and exactly the expected projects
and access levels, so that access that is too strict fails as well.
"""

import json

import pytest

from tests.project_access import (
    HIDDEN_PROJECTS,
    PUBLIC_PROJECTS,
    USERS,
    access_by_uid,
    axis,
    expected_access,
    leaks,
    rows,
)
from tests.test_project_access_block import load_tools, project_tools

ALL = PUBLIC_PROJECTS | HIDDEN_PROJECTS
# pa-completed has no text with a computed embedding.
EMBEDDED = ALL - {"pa-completed"}


def name(text, matching):
    return {"name": text}, matching, set()


def theme(dimension):
    return {"semantic_theme": "t", "semantic_theme_vector": axis(dimension)}, EMBEDDED, set()


def person(uid, matching, full_only=()):
    return {"person_uid": uid}, matching, set(full_only)


def structure(uid, matching, full_only=(), sub_structures=False):
    arguments = {"organization_unit_uid": uid, "include_sub_structures": sub_structures}
    return arguments, matching, set(full_only)


def organization(text, matching, full_only=()):
    return {"organization_name": text}, matching, set(full_only)


# For each tool: (arguments, matching projects, those matched through hidden data only).
CASES = {
    "get-project": [({"uid": uid}, {uid}, set()) for uid in sorted(ALL)]
    + [({"uid": "pa-main-wp"}, {"pa-main"}, set())],
    "search-projects-by-name": [
        name("", ALL),
        name("mk-", HIDDEN_PROJECTS),
        name("mk-prep-acronym", {"mk-prep"}),
        # Hidden descriptions are not names.
        name("mk-main", set()),
    ],
    # Internal and generated descriptions of pa-main, then names of hidden projects.
    "projects-by-theme": [theme(d) for d in (12, 13, 15, 16, 20, 21, 22, 23, 24)],
    "list-person-projects": [
        person("mk-main-person", {"pa-main"}, full_only={"pa-main"}),
        person("pa-participant", {"mk-aborted"}),
        person("pa-participant-director", {"mk-sibling"}),
        person("pa-colleague", {"mk-sibling", "mk-nostatus"}),
        person("pa-employee", {"mk-employee"}),
        person("pa-member", {"pa-member-only"}),
        person("pa-two-roles", {"pa-main"}),
        person("pa-outsider", set()),
    ],
    "list-organization-unit-projects": [
        structure("pa-unit-refused", {"pa-main"}, full_only={"pa-main"}),
        structure("pa-unit-grant", {"pa-main"}),
        structure("pa-unit", {"pa-main", "mk-prep"}),
        structure("pa-team", {"pa-completed", "mk-team"}),
        structure("pa-unit-joint", {"mk-nostatus"}),
        structure(
            "pa-inst",
            ALL - {"mk-aborted", "mk-employee", "pa-member-only"},
            sub_structures=True,
        ),
    ],
    "list-projects-by-organization": [
        organization("mk-main refused", {"pa-main"}, full_only={"pa-main"}),
        organization("mk-main addressee", {"pa-main"}, full_only={"pa-main"}),
        organization("mk-main applicant", {"pa-main"}, full_only={"pa-main"}),
        organization("paext", {"pa-main", "mk-prep"}),
        organization("paint", ALL - {"mk-aborted", "mk-employee", "pa-member-only"}),
    ],
}


async def test_every_project_tool_has_cases(toolbox_client):
    toolset = await toolbox_client.aload_toolset("crisalid-unrestricted")
    # By their name, or by the data their statement reads.
    served = {t.name for t in toolset}
    expected = {t for t in served if "project" in t}
    expected |= set(project_tools(load_tools("tools.yaml"))) & served
    assert set(CASES) == expected


@pytest.mark.parametrize("user", USERS)
@pytest.mark.parametrize("tool", CASES)
async def test_access(call_project_tool, tool, user):
    for arguments, matching, full_only in CASES[tool]:
        limit = {} if tool == "get-project" else {"limit": 100}
        raw = await call_project_tool(tool, user, **arguments, **limit)
        raw = raw if isinstance(raw, str) else json.dumps(raw)
        case = {k: v for k, v in arguments.items() if k != "semantic_theme_vector"}
        assert leaks(user, raw) == [], case

        expected = {
            uid: access
            for uid, access in expected_access(user, matching).items()
            if access == "full" or uid not in full_only
        }
        if tool == "get-project":
            actual = {row["uid"]: row["access"] for row in rows(raw)}
        else:
            [listing] = rows(raw)
            assert listing["total"] == len(expected), case
            actual = access_by_uid(listing)
        assert actual == expected, case


@pytest.mark.parametrize("dimension", [12, 13])
@pytest.mark.parametrize("user", USERS)
async def test_scores_reveal_hidden_descriptions_with_full_access_only(
    call_project_tool, user, dimension
):
    arguments, _, _ = theme(dimension)
    [listing] = rows(await call_project_tool("projects-by-theme", user, limit=100, **arguments))
    score = {p["uid"]: p["score"] for p in listing["projects"]}["pa-main"]
    full = expected_access(user)["pa-main"] == "full"
    assert score == pytest.approx(1.0 if full else 0.5)
