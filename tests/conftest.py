import os
import socket  # noqa: F401 used in toolbox_url fixture
from urllib.parse import urlsplit

import pytest
import pytest_asyncio
import toolbox_core.protocol as _tc_protocol
from dotenv import load_dotenv
from neo4j import GraphDatabase
from toolbox_langchain import ToolboxClient

from tests.project_access import PROJECT_TEXT_VECTORS, STALE_VECTOR

# toolbox server serialises float parameters as JSON Schema "number";
# the client type map only has "float" — add the alias so float array
# parameters (e.g. embedding vectors) load without ValueError.
_tc_protocol.__TYPE_MAP["number"] = float  # type: ignore[attr-defined]

load_dotenv("mcp-toolbox/.env.test", override=True)

TOOLBOX_URL = os.environ.get("TOOLBOX_URL", "http://127.0.0.1:5000")
FIXTURE_PATH = "tests/fixtures/graph.cypher"


@pytest.fixture(scope="session", autouse=True)
def load_fixtures():
    """Clear the test Neo4j instance and load fixture data."""
    uri = os.environ["NEO4J_URI"]
    user = os.environ.get("NEO4J_USER") or None
    password = os.environ.get("NEO4J_PASSWORD") or None
    auth = (user, password) if user else ("neo4j", "")
    driver = GraphDatabase.driver(uri, auth=auth)
    with driver.session() as session:
        session.run("MATCH (n) DETACH DELETE n")
        cypher = open(FIXTURE_PATH).read()
        for statement in cypher.split(";"):
            statement = statement.strip()
            if statement:
                session.run(statement).consume()
        session.run(
            "CREATE FULLTEXT INDEX person_fulltext_name IF NOT EXISTS "
            "FOR (p:Person) ON EACH [p.display_name, p.display_name_variants] "
            "OPTIONS { indexConfig: { `fulltext.analyzer`: 'standard-no-stop-words' } }"
        )
        session.run(
            "CREATE VECTOR INDEX embeddable_embedding IF NOT EXISTS "
            "FOR (n:Embeddable) ON n.embedding "
            "OPTIONS {indexConfig: {`vector.dimensions`: 1024, `vector.similarity_function`: 'cosine'}}"
        )
        title_vec = [1.0 if i == 0 else 0.0 for i in range(1024)]
        abstract_vec = [1.0 if i == 1 else 0.0 for i in range(1024)]
        session.run(
            "MATCH (doc:Document {uid: 'doc1'})-[:HAS_TITLE]->(t:Literal {language: 'en'}) "
            "SET t:Embeddable, t.type = 'document_title', t.embedding_status = 'success', "
            "    t.embedding_model = 'bge-m3', t.embedding = $vec",
            vec=title_vec,
        )
        session.run(
            "MATCH (doc:Document {uid: 'doc1'})-[:HAS_ABSTRACT]->(a:TextLiteral {language: 'en'}) "
            "SET a:Embeddable, a.type = 'document_abstract', a.embedding_status = 'success', "
            "    a.embedding_model = 'bge-m3', a.embedding = $vec",
            vec=abstract_vec,
        )
        for text, vector in PROJECT_TEXT_VECTORS.items():
            session.run(
                "MATCH (t:Embeddable {value: $text}) "
                "WHERE t.type IN ['project_name', 'project_description'] "
                "SET t.embedding_status = 'success', t.embedding_model = 'bge-m3', t.embedding = $vec",
                text=text,
                vec=vector,
            ).consume()
        # A stale vector, whose computation is pending again: it must be ignored.
        session.run(
            "MATCH (t:Embeddable {value: 'Pigments of the past'}) SET t.embedding = $vec",
            vec=STALE_VECTOR,
        ).consume()
        session.run("CALL db.awaitIndexes(30)")
    driver.close()


@pytest.fixture(scope="session")
def toolbox_url():
    try:
        address = urlsplit(TOOLBOX_URL)
        with socket.create_connection((address.hostname, address.port), timeout=2):
            pass
    except OSError:
        pytest.fail(
            f"Toolbox server not reachable at {TOOLBOX_URL}. "
            "Start it with: cd mcp-toolbox && source .env.test && ./toolbox --config tools.yaml"
        )
    return TOOLBOX_URL


@pytest_asyncio.fixture(scope="session")
async def toolbox_client(toolbox_url):
    async with ToolboxClient(toolbox_url) as client:
        yield client


@pytest_asyncio.fixture
async def call_project_tool(toolbox_client):
    """Call a tool of the restricted toolset as a user, and return its raw result."""
    tools = {t.name: t for t in await toolbox_client.aload_toolset("crisalid-restricted")}

    async def call(tool_name, user, **arguments):
        return await tools[tool_name].ainvoke({"username": user, **arguments})

    return call
