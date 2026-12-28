"""Static checks of the project access rule: they need neither Neo4j nor the toolbox.

MCP Toolbox has no include mechanism, so every project tool repeats the same access block.
These checks make sure that no tool reads projects without it, and that the LLM can never
choose the user.
"""

import copy
import re
from pathlib import Path

import pytest
import yaml

TOOLBOX_DIR = Path(__file__).resolve().parent.parent / "mcp-toolbox"
AUTH_SERVICE = "crisalid-keycloak"

BLOCK_START = "// >>> project access"
BLOCK_END = "// <<< project access\n"
PROJECT_DATA = re.compile(
    r"\b(Project|ProjectContribution|ProjectIdentifier|WorkPackage|Task"
    r"|Funding|FundingApplication|FundingIdentifier)\b"
)
# Serves a static text about the graph model, and reads no data.
STATIC_TOOLS = {"get-crisalid-schema"}


def load_tools(config):
    documents = yaml.safe_load_all((TOOLBOX_DIR / config).read_text(encoding="utf-8"))
    return {d["name"]: d for d in documents if d and d["kind"] == "tool"}


def project_tools(tools):
    return {
        name: tool
        for name, tool in tools.items()
        if name not in STATIC_TOOLS and PROJECT_DATA.search(tool.get("statement", ""))
    }


def access_block(statement):
    """The block a statement starts with, or None."""
    if not statement.startswith(BLOCK_START) or BLOCK_END not in statement:
        return None
    return statement[: statement.index(BLOCK_END) + len(BLOCK_END)]


def username_parameters(tool):
    return [p for p in tool["parameters"] if p["name"] == "username"]


def block_errors(tools, reference):
    return [
        name
        for name, tool in project_tools(tools).items()
        if access_block(tool["statement"]) != reference
    ]


def binding_errors(tools):
    binding = [{"name": AUTH_SERVICE, "field": "preferred_username"}]
    return [
        name
        for name, tool in project_tools(tools).items()
        if tool.get("authRequired") != [AUTH_SERVICE]
        or [p.get("authServices") for p in username_parameters(tool)] != [binding]
    ]


def without_authentication(tool):
    tool = copy.deepcopy(tool)
    tool.pop("authRequired", None)
    for parameter in username_parameters(tool):
        parameter.pop("authServices", None)
    return tool


@pytest.fixture(scope="module")
def plain_tools():
    return load_tools("tools.yaml")


@pytest.fixture(scope="module")
def auth_tools():
    return load_tools("tools-auth.yaml")


@pytest.fixture(scope="module")
def reference_block(plain_tools):
    return access_block(plain_tools["get-project"]["statement"])


def test_project_tools_are_detected(plain_tools, auth_tools):
    assert len(project_tools(plain_tools)) >= 6
    assert set(project_tools(plain_tools)) == set(project_tools(auth_tools))


def test_static_tools_read_no_data(plain_tools, auth_tools):
    for tools in (plain_tools, auth_tools):
        for name in STATIC_TOOLS:
            assert re.fullmatch(
                r"RETURN '(?:[^'\\]|\\.)*' AS schema\n", tools[name]["statement"]
            )


def test_statements_start_with_the_same_block(plain_tools, auth_tools, reference_block):
    assert reference_block
    assert block_errors(plain_tools, reference_block) == []
    assert block_errors(auth_tools, reference_block) == []


def test_username_comes_from_the_token(auth_tools):
    assert binding_errors(auth_tools) == []


def test_both_files_define_the_same_tools(plain_tools, auth_tools):
    for name, tool in project_tools(plain_tools).items():
        assert without_authentication(auth_tools[name]) == without_authentication(tool)


# The checks themselves must detect errors.


def test_altered_block_is_detected(plain_tools, reference_block):
    tools = copy.deepcopy(plain_tools)
    tool = tools["list-person-projects"]
    tool["statement"] = tool["statement"].replace("date() <= r.end_date", "true", 1)
    assert block_errors(tools, reference_block) == ["list-person-projects"]


def test_missing_block_is_detected(plain_tools, reference_block):
    tools = {**plain_tools, "new": {"statement": "MATCH (p:Project) RETURN p", "parameters": []}}
    assert block_errors(tools, reference_block) == ["new"]


@pytest.mark.parametrize("key", ["authServices", "authRequired"])
def test_missing_authentication_is_detected(auth_tools, key):
    tools = copy.deepcopy(auth_tools)
    tool = tools["get-project"]
    if key == "authRequired":
        del tool[key]
    else:
        del username_parameters(tool)[0][key]
    assert binding_errors(tools) == ["get-project"]
