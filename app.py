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
