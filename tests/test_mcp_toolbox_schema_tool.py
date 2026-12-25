import json

import pytest

EXPECTED_LABELS = {"Person", "Document", "OrganizationUnit", "Concept", "Contribution"}


@pytest.mark.asyncio
async def test_schema_tool_returns_known_labels(toolbox_client):
    tools = await toolbox_client.aload_toolset("crisalid-restricted")
    schema_tool = next(t for t in tools if t.name == "get-crisalid-schema")
    result = await schema_tool.ainvoke({})
    for label in EXPECTED_LABELS:
        assert label in result, f"Expected label '{label}' not found in schema output"


@pytest.mark.asyncio
async def test_schema_tool_returns_main_relationships(toolbox_client):
    tools = await toolbox_client.aload_toolset("crisalid-unrestricted")
    schema_tool = next(t for t in tools if t.name == "get-crisalid-schema")
    # The toolbox escapes ">" in its JSON output: decode it before comparing
    schema = json.loads(await schema_tool.ainvoke({}))[0]["schema"]
    for pattern in (
        "(:Document)-[:HAS_TITLE]->(:Literal)",
        "(:Document)-[:HAS_CONTRIBUTION]->(:Contribution)",
        "(:Person)-[:HAS_CONTRIBUTION]->(:Contribution)",
        "(:Document)-[:HAS_SUBJECT]->(:Concept)",
    ):
        assert pattern in schema, f"Expected relationship '{pattern}' not found in schema output"
