"""Local identity provider for the token tests. Never use it outside of tests.

    uv run python -m tests.identity_provider

Serves on the loopback interface a discovery document and the matching public keys, generated
at startup, and signs any claims it is given: POST /token {"claims": {...}, "trusted": true}.
With "trusted": false, the token is signed with a key that is not published.
"""

import json
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

import jwt
from cryptography.hazmat.primitives.asymmetric import rsa

PORT = 5555
ISSUER = f"http://127.0.0.1:{PORT}"
KEY_ID = "test-key"

TRUSTED_KEY = rsa.generate_private_key(public_exponent=65537, key_size=2048)
OTHER_KEY = rsa.generate_private_key(public_exponent=65537, key_size=2048)

DISCOVERY = {
    "issuer": ISSUER,
    "authorization_endpoint": f"{ISSUER}/authorize",
    "token_endpoint": f"{ISSUER}/token",
    "jwks_uri": f"{ISSUER}/jwks",
    "response_types_supported": ["code"],
    "subject_types_supported": ["public"],
    "id_token_signing_alg_values_supported": ["RS256"],
}
JWKS = {
    "keys": [
        {
            **jwt.algorithms.RSAAlgorithm.to_jwk(TRUSTED_KEY.public_key(), as_dict=True),
            "kid": KEY_ID,
            "use": "sig",
            "alg": "RS256",
        }
    ]
}


class Handler(BaseHTTPRequestHandler):
    def _send(self, status, document):
        body = json.dumps(document).encode()
        self.send_response(status)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self):
        documents = {"/.well-known/openid-configuration": DISCOVERY, "/jwks": JWKS}
        document = documents.get(self.path)
        self._send(200 if document else 404, document or {})

    def do_POST(self):
        if self.path != "/token":
            self._send(404, {})
            return
        request = json.loads(self.rfile.read(int(self.headers["Content-Length"])))
        key = TRUSTED_KEY if request.get("trusted", True) else OTHER_KEY
        token = jwt.encode(request["claims"], key, algorithm="RS256", headers={"kid": KEY_ID})
        self._send(200, {"access_token": token})


if __name__ == "__main__":
    print(f"Test identity provider on {ISSUER}", flush=True)
    ThreadingHTTPServer(("127.0.0.1", PORT), Handler).serve_forever()
