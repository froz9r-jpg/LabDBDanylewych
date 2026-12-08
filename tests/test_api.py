import sys, os
import pytest

sys.path.insert(0, os.path.join(os.path.dirname(__file__), ".."))


@pytest.fixture()
def client(monkeypatch):
    import yaml
    monkeypatch.setattr(yaml, "safe_load", lambda f: {"default": {
        "SQLALCHEMY_DATABASE_URI": "sqlite://", "JSON_AS_ASCII": False}})
    from my_project import create_app
    return create_app().test_client()


def test_full_flow(client):
    assert client.post("/categories", json={"name": "Смартфони"}).status_code == 201
    p = client.post("/products", json={"name": "Phone", "price": 100, "stock": 5, "category_id": 1})
    assert p.status_code == 201
    assert client.post("/customers", json={"first_name": "A", "last_name": "B", "email": "a@b.c"}).status_code == 201
    assert client.post("/orders", json={"customer_id": 1}).status_code == 201
    assert client.post("/orders/1/items", json={"product_id": 1, "quantity": 2}).status_code == 201
    assert client.get("/orders/1/items").json["total"] == 200
    assert len(client.get("/categories/1/products").json) == 1
    assert len(client.get("/customers/1/orders").json) == 1
    assert len(client.get("/products/1/orders").json) == 1
    assert client.post("/orders/1/items", json={"product_id": 1, "quantity": 99}).status_code == 400
    assert client.delete("/categories/1").status_code == 409
