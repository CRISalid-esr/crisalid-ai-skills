"""Users, projects and expected access of the project fixtures (tests/fixtures/graph.cypher)."""

import json


def axis(dimension):
    """Unit vector along one dimension: texts on different axes are unrelated."""
    return [1.0 if i == dimension else 0.0 for i in range(1024)]


# Embeddings loaded by conftest.py. "Pigments of the past" (pa-completed) is left without a
# computed embedding, and "Humidity cycles" too.
PROJECT_TEXT_VECTORS = {
    "Colour stability of paint": axis(10),
    "Public summary of the paint project": axis(11),
    "mk-main internal description": axis(12),
    "mk-main generated description": axis(13),
    "Paint drying after Pamain": axis(14),
    "Ageing chamber": axis(19),
    # Farther from axis 18 than the 150 crowding publications.
    "Paint made by a single member": [
        {17: 0.8, 18: 0.6}.get(i, 0.0) for i in range(1024)
    ],
    "mk-prep paint project": axis(16),
    "mk-aborted paint project": axis(20),
    "mk-nostatus paint project": axis(21),
    "mk-employee paint project": axis(22),
    "mk-team paint project": axis(23),
    "mk-sibling paint project": axis(24),
}
STALE_VECTOR = axis(15)

# Visible to everybody.
PUBLIC_PROJECTS = {"pa-main", "pa-awaiting", "pa-completed", "pa-member-only"}
# Visible with full access only.
HIDDEN_PROJECTS = {
    "mk-prep",
    "mk-aborted",
    "mk-nostatus",
    "mk-employee",
    "mk-team",
    "mk-sibling",
}

_UNIT = {"pa-main", "mk-prep", "pa-completed", "mk-team", "pa-member-only"}

# Projects each user has full access to.
FULL_ACCESS = {
    "pa-participant": {"mk-aborted"},
    "pa-wp-contributor": {"pa-main"},
    "pa-task-contributor": {"pa-main"},
    "pa-two-roles": {"pa-main"},
    "pa-member": {"pa-member-only"},
    "pa-employee": {"mk-employee"},
    "pa-outsider": set(),
    "pa-unit-director": _UNIT,
    "pa-unit-director@univ.example": _UNIT,
    "pa-team-leader": {"pa-completed", "mk-team"},
    "pa-inst-admin": _UNIT | {"pa-awaiting", "mk-sibling", "mk-nostatus", "mk-employee"},
    "pa-inst2-admin": {"mk-nostatus"},
    "pa-past": set(),
    "pa-future": set(),
    "pa-last-day": _UNIT,
    "pa-undated": _UNIT,
    "pa-moved": {"pa-awaiting", "mk-sibling"},
    "pa-participant-director": {"mk-sibling", "mk-nostatus"},
    "service-account-batch": set(),
    "": set(),
}
USERS = list(FULL_ACCESS)

# Values hidden without full access to a project. "mk-<project>" is part of every hidden text.
HIDDEN_VALUES = {
    "pa-main": ["mk-main", "pa-unit-refused", "111111", "222222", "333333", "555555"],
    "mk-prep": ["mk-prep", "444444"],
    **{uid: [uid] for uid in HIDDEN_PROJECTS - {"mk-prep"}},
}


def visible_projects(user):
    return PUBLIC_PROJECTS | FULL_ACCESS[user]


def expected_access(user, projects=None):
    """{uid: access} of the projects the user can see, among the given ones."""
    visible = visible_projects(user)
    if projects is not None:
        visible = visible & set(projects)
    return {uid: "full" if uid in FULL_ACCESS[user] else "public" for uid in visible}


def leaks(user, raw_result):
    """Hidden values found in a raw tool result although the user may not see them."""
    return [
        value
        for project, values in HIDDEN_VALUES.items()
        if project not in FULL_ACCESS[user]
        for value in values
        if value in raw_result
    ]


def rows(result):
    # The toolbox serialises a Neo4j result without rows as null, not as an empty list.
    data = json.loads(result) if isinstance(result, str) else result
    return data or []


def access_by_uid(listing):
    return {project["uid"]: project["access"] for project in listing["projects"]}
