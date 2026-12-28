"""Project tools of tools-auth.yaml, called with real signed tokens.

Needs the identity provider of tests/identity_provider.py and a toolbox running
tools-auth.yaml with mcp-toolbox/.env.test-auth on port 5001 (see README.md).
The calls are raw MCP requests: the SDK would refuse some of them on the client side.
"""

import os
import time

import httpx
import pytest
from toolbox_core.protocol import Protocol
from toolbox_langchain import ToolboxClient

from tests.identity_provider import ISSUER
from tests.project_access import axis, leaks
from tests.test_project_access_block import load_tools, project_tools

AUTH_TOOLBOX_URL = os.environ.get("AUTH_TOOLBOX_URL", "http://127.0.0.1:5001")
AUDIENCE = "crisalid-graph-mcp"
DIRECTOR = "pa-unit-director"
SERVICE_ACCOUNT = "service-account-batch"

# For each tool, a call whose result holds pa-main with public access as well as full access.
CALLS = {
    "get-project": {"uid": "pa-main"},
    "search-projects-by-name": {"name": "pamain"},
    "projects-by-theme": {"semantic_theme": "t", "semantic_theme_vector": axis(12)},
    "list-person-projects": {"person_uid": "pa-two-roles"},
    "list-organization-unit-projects": {"organization_unit_uid": "pa-unit"},
    "list-projects-by-organization": {"organization_name": "paext"},
}


@pytest.fixture(scope="module", autouse=True)
def services():
    for url in (f"{ISSUER}/jwks", AUTH_TOOLBOX_URL):
        try:
            httpx.get(url, timeout=2)
        except httpx.TransportError:
            pytest.fail(f"{url} is not reachable. See 'Run the tests' in README.md.")


def make_token(username, trusted=True, **claims):
    now = int(time.time())
    claims = {
        "iss": ISSUER,
        "aud": AUDIENCE,
        "sub": f"sub-{username}",
        "iat": now,
        "exp": now + 300,
        "preferred_username": username,
        **claims,
    }
    response = httpx.post(f"{ISSUER}/token", json={"claims": claims, "trusted": trusted})
    return response.raise_for_status().json()["access_token"]


def mcp(method, params, token=None):
    headers = {
        "Accept": "application/json, text/event-stream",
        "MCP-Protocol-Version": "2025-06-18",
    }
    if token is not None:
        headers["crisalid-keycloak_token"] = token
    return httpx.post(
        f"{AUTH_TOOLBOX_URL}/mcp/crisalid-restricted",
        json={"jsonrpc": "2.0", "id": 1, "method": method, "params": params},
        headers=headers,
        timeout=30,
    )


def call_tool(name, token, /, **arguments):
    return mcp("tools/call", {"name": name, "arguments": arguments}, token)


def succeeded(response):
    body = response.json()
    return response.status_code == 200 and "result" in body and not body["result"].get("isError")


def test_every_project_tool_is_called():
    assert set(CALLS) == set(project_tools(load_tools("tools-auth.yaml")))


@pytest.mark.parametrize("tool", CALLS)
def test_username_is_declared_as_filled_from_the_token(tool):
    """The raw listing keeps the parameter, but marks it so that the SDKs hide it."""
    tools = {t["name"]: t for t in mcp("tools/list", {}).json()["result"]["tools"]}
    assert tools[tool]["_meta"]["toolbox/authParam"] == {"username": ["crisalid-keycloak"]}


@pytest.mark.asyncio
async def test_username_is_hidden_from_the_caller():
    async with ToolboxClient(AUTH_TOOLBOX_URL, protocol=Protocol.MCP_LATEST) as client:
        tools = await client.aload_toolset(
            "crisalid-restricted",
            auth_token_getters={"crisalid-keycloak": lambda: make_token(DIRECTOR)},
        )
    inputs = {t.name: set(t.args) for t in tools if t.name in CALLS}
    assert set(inputs) == set(CALLS)
    for tool, arguments in CALLS.items():
        assert set(arguments) <= inputs[tool]
        assert "username" not in inputs[tool]


@pytest.mark.parametrize("tool", CALLS)
def test_token_of_a_director(tool):
    response = call_tool(tool, make_token(DIRECTOR), **CALLS[tool])
    assert succeeded(response), response.text
    assert "pa-main" in response.text
    assert '\\"access\\":\\"full\\"' in response.text


@pytest.mark.parametrize("tool", CALLS)
def test_token_of_a_service_account(tool):
    response = call_tool(tool, make_token(SERVICE_ACCOUNT), **CALLS[tool])
    assert succeeded(response), response.text
    assert "pa-main" in response.text
    assert '\\"access\\":\\"public\\"' in response.text
    assert '\\"access\\":\\"full\\"' not in response.text
    assert leaks(SERVICE_ACCOUNT, response.text) == []


@pytest.mark.parametrize("tool", CALLS)
def test_username_supplied_by_the_caller_is_not_applied(tool):
    token = make_token(SERVICE_ACCOUNT)
    response = call_tool(tool, token, username=DIRECTOR, **CALLS[tool])
    assert '\\"access\\":\\"full\\"' not in response.text
    assert leaks(SERVICE_ACCOUNT, response.text) == []


@pytest.mark.parametrize("tool", CALLS)
@pytest.mark.parametrize("case", ["missing", "expired", "wrong signature", "wrong audience"])
def test_invalid_token_is_refused(tool, case):
    token = {
        "missing": lambda: None,
        "expired": lambda: make_token(DIRECTOR, exp=int(time.time()) - 3600),
        "wrong signature": lambda: make_token(DIRECTOR, trusted=False),
        "wrong audience": lambda: make_token(DIRECTOR, aud="another-service"),
    }[case]()
    # With a username, so that a tool which lost its authentication would answer.
    for arguments in (CALLS[tool], {**CALLS[tool], "username": DIRECTOR}):
        response = call_tool(tool, token, **arguments)
        assert not succeeded(response), response.text
        assert "pa-main" not in response.text
