from flask import Blueprint, jsonify, request
from ..service import order_service

order_bp = Blueprint("order", __name__, url_prefix="/orders")


@order_bp.get("")
def get_all():
    return jsonify([x.to_dto() for x in order_service.get_all()])


@order_bp.get("/<int:obj_id>")
def get_one(obj_id):
    obj = order_service.get_by_id(obj_id)
    return (jsonify(obj.to_dto()), 200) if obj else (jsonify(error="Not found"), 404)


@order_bp.post("")
def create():
    try:
        obj = order_service.create(request.get_json(silent=True) or {})
    except (ValueError, TypeError) as e:
        return jsonify(error=str(e)), 400
    return jsonify(obj.to_dto()), 201


@order_bp.put("/<int:obj_id>")
def update(obj_id):
    try:
        obj = order_service.update(obj_id, request.get_json(silent=True) or {})
    except (ValueError, TypeError) as e:
        return jsonify(error=str(e)), 400
    return (jsonify(obj.to_dto()), 200) if obj else (jsonify(error="Not found"), 404)


@order_bp.delete("/<int:obj_id>")
def delete(obj_id):
    try:
        ok = order_service.delete(obj_id)
    except ValueError as e:
        return jsonify(error=str(e)), 409
    return ("", 204) if ok else (jsonify(error="Not found"), 404)


# M:M — товари замовлення (з кількістю та сумою)
@order_bp.get("/<int:obj_id>/items")
def items(obj_id):
    result = order_service.get_items(obj_id)
    if result is None:
        return jsonify(error="Not found"), 404
    return jsonify({"items": [i.to_dto() for i in result], "total": order_service.total(obj_id)})


@order_bp.post("/<int:obj_id>/items")
def add_item(obj_id):
    try:
        item = order_service.add_item(obj_id, request.get_json(silent=True) or {})
    except (ValueError, TypeError) as e:
        return jsonify(error=str(e)), 400
    return (jsonify(item.to_dto()), 201) if item else (jsonify(error="Not found"), 404)


@order_bp.delete("/<int:obj_id>/items/<int:product_id>")
def remove_item(obj_id, product_id):
    return ("", 204) if order_service.remove_item(obj_id, product_id) else (jsonify(error="Not found"), 404)
