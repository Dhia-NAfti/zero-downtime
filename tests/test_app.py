import pytest

from app import app


@pytest.fixture()
def client():
    app.config.update(TESTING=True)
    with app.test_client() as test_client:
        yield test_client


def test_health(client):
    response = client.get("/health")

    assert response.status_code == 200
    assert response.get_json() == {"status": "ok"}


def test_home_includes_service_and_version(client):
    response = client.get("/")

    assert response.status_code == 200
    data = response.get_json()
    assert data["service"] == "fulfillment-status-api"
    assert "version" in data


def test_known_order(client):
    response = client.get("/api/orders/DEMO-1001")

    assert response.status_code == 200
    assert response.get_json() == {
        "order_id": "DEMO-1001",
        "status": "in_transit",
    }


def test_unknown_order(client):
    response = client.get("/api/orders/DEMO-9999")

    assert response.status_code == 404
    assert response.get_json()["error"] == "order_not_found"
