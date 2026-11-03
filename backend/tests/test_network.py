import os
import tempfile

os.environ["DATABASE_URL"] = f"sqlite:///{tempfile.mkdtemp()}/test.db"
os.environ["ADMIN_KEY"] = "k"

from fastapi.testclient import TestClient  # noqa: E402
from app.main import app  # noqa: E402

H = {"X-Admin-Key": "k"}


def test_network_public_and_seeded():
    with TestClient(app) as c:
        r = c.get("/api/v1/network")
        assert r.status_code == 200
        j = r.json()
        assert len(j["airports"]) == 10 and len(j["routes"]) == 13
        assert {a["iata"] for a in j["airports"] if a["role"] == "hub"} == {"HYD", "DEL"}
        assert {x["kind"] for x in j["routes"]} == {"hub_spoke", "p2p"}


def test_admin_needs_key():
    with TestClient(app) as c:
        assert c.post("/api/v1/admin/routes", json={"origin": "GOI", "destination": "COK", "kind": "p2p"}).status_code == 401


def test_hub_spoke_route_needs_hub():
    with TestClient(app) as c:
        r = c.post("/api/v1/admin/routes", headers=H, json={"origin": "GOI", "destination": "COK", "kind": "hub_spoke"})
        assert r.status_code == 422
        r = c.post("/api/v1/admin/routes", headers=H, json={"origin": "COK", "destination": "GOI", "kind": "p2p"})
        assert r.status_code == 201 and r.json()["origin"] == "COK" and r.json()["distance_km"] > 0


def test_cannot_demote_hub_that_routes_depend_on():
    with TestClient(app) as c:
        r = c.patch("/api/v1/admin/airports/HYD", headers=H, json={"role": "spoke"})
        assert r.status_code == 409


def test_promote_then_new_hub_spoke_route_and_map_changes():
    with TestClient(app) as c:
        assert c.patch("/api/v1/admin/airports/BLR", headers=H, json={"role": "hub"}).status_code == 200
        assert c.post("/api/v1/admin/routes", headers=H, json={"origin": "BLR", "destination": "COK", "kind": "hub_spoke"}).status_code == 201
        hubs = {a["iata"] for a in c.get("/api/v1/network").json()["airports"] if a["role"] == "hub"}
        assert hubs == {"HYD", "DEL", "BLR"}
