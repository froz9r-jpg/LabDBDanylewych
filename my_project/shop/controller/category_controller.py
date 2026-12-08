from flask import Blueprint, jsonify, request
from ..service import category_service

category_bp = Blueprint("category", __name__, url_prefix="/categories")


@category_bp.get("")
def get_all():
    return jsonify([x.to_dto() for x in category_service.get_all()])


@category_bp.get("/<int:obj_id>")
def get_one(obj_id):
    obj = category_service.get_by_id(obj_id)
    return (jsonify(obj.to_dto()), 200) if obj else (jsonify(error="Not found"), 404)


@category_bp.post("")
def create():
    try:
        obj = category_service.create(request.get_json(silent=True) or {})
    except (ValueError, TypeError) as e:
        return jsonify(error=str(e)), 400
    return jsonify(obj.to_dto()), 201


@category_bp.put("/<int:obj_id>")
def update(obj_id):
    try:
        obj = category_service.update(obj_id, request.get_json(silent=True) or {})
    except (ValueError, TypeError) as e:
        return jsonify(error=str(e)), 400
    return (jsonify(obj.to_dto()), 200) if obj else (jsonify(error="Not found"), 404)


@category_bp.delete("/<int:obj_id>")
def delete(obj_id):
    try:
        ok = category_service.delete(obj_id)
    except ValueError as e:
        return jsonify(error=str(e)), 409
    return ("", 204) if ok else (jsonify(error="Not found"), 404)


# M:1 — усі товари категорії
@category_bp.get("/<int:obj_id>/products")
def products(obj_id):
    result = category_service.get_products(obj_id)
    if result is None:
        return jsonify(error="Not found"), 404
    return jsonify([p.to_dto() for p in result])
