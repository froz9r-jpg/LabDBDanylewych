from flask import Blueprint, jsonify, request
from ..service import customer_service

customer_bp = Blueprint("customer", __name__, url_prefix="/customers")


@customer_bp.get("")
def get_all():
    return jsonify([x.to_dto() for x in customer_service.get_all()])


@customer_bp.get("/<int:obj_id>")
def get_one(obj_id):
    obj = customer_service.get_by_id(obj_id)
    return (jsonify(obj.to_dto()), 200) if obj else (jsonify(error="Not found"), 404)


@customer_bp.post("")
def create():
    try:
        obj = customer_service.create(request.get_json(silent=True) or {})
    except (ValueError, TypeError) as e:
        return jsonify(error=str(e)), 400
    return jsonify(obj.to_dto()), 201


@customer_bp.put("/<int:obj_id>")
def update(obj_id):
    try:
        obj = customer_service.update(obj_id, request.get_json(silent=True) or {})
    except (ValueError, TypeError) as e:
        return jsonify(error=str(e)), 400
    return (jsonify(obj.to_dto()), 200) if obj else (jsonify(error="Not found"), 404)


@customer_bp.delete("/<int:obj_id>")
def delete(obj_id):
    try:
        ok = customer_service.delete(obj_id)
    except ValueError as e:
        return jsonify(error=str(e)), 409
    return ("", 204) if ok else (jsonify(error="Not found"), 404)


# M:1 — усі замовлення клієнта
@customer_bp.get("/<int:obj_id>/orders")
def orders(obj_id):
    result = customer_service.get_orders(obj_id)
    if result is None:
        return jsonify(error="Not found"), 404
    return jsonify([o.to_dto() for o in result])
