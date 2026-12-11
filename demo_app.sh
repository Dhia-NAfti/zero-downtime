mkdir -p tests

cat > app.py <<'EOF'
import os

from flask import Flask, jsonify

app = Flask(__name__)

# Fictional demonstration data only; this is not a production data store.
DEMO_ORDERS = {
    "DEMO-1001": {"status": "in_transit"},
    "DEMO-1002": {"status": "delivered"},
}


@app.get("/health")
def health():
    return jsonify(status="ok"), 200


@app.get("/")
def index():
    return jsonify(
        service="fulfillment-status-api",
        version=os.getenv("APP_VERSION", "dev"),
    )


@app.get("/api/orders/<order_id>")
def order_status(order_id):
    order = DEMO_ORDERS.get(order_id)

    if order is None:
        return jsonify(
            error="order_not_found",
            order_id=order_id,
        ), 404

    return jsonify(order_id=order_id, **order), 200
EOF

cat > requirements.txt <<'EOF'
Flask==3.1.2
gunicorn==23.0.0
EOF

cat > requirements-dev.txt <<'EOF'
-r requirements.txt
pytest==8.4.2
EOF

cat > tests/test_app.py <<'EOF'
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
EOF

cat > Dockerfile <<'EOF'
FROM python:3.12-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir --disable-pip-version-check -r requirements.txt

COPY app.py .

ARG APP_VERSION=dev
ENV APP_VERSION=${APP_VERSION}

# Run as a non-root numeric user.
USER 10001:10001

EXPOSE 5000

CMD ["gunicorn", "--bind=0.0.0.0:5000", "--workers=1", "--threads=4", "app:app"]
EOF

cat > .gitignore <<'EOF'
.venv/
__pycache__/
.pytest_cache/
.env
*.tar
EOF

cat > .dockerignore <<'EOF'
.git
.venv
__pycache__
.pytest_cache
tests
.env
*.tar
EOF
