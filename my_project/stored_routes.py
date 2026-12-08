
from flask import Blueprint, jsonify, request
from sqlalchemy import text
from sqlalchemy.exc import SQLAlchemyError

from my_project.extensions import db

stored_bp = Blueprint("stored", __name__, url_prefix="/api")


def call_proc(name, params=None):
    """CALL <name>(:p0, :p1, ...) і повертає рядки результату (якщо вони є)."""
    params = params or []
    placeholders = ", ".join(f":p{i}" for i in range(len(params)))
    bind = {f"p{i}": v for i, v in enumerate(params)}
    try:
        result = db.session.execute(text(f"CALL {name}({placeholders})"), bind)
        rows = [dict(r) for r in result.mappings().all()] if result.returns_rows else []
        db.session.commit()
        return jsonify({"ok": True, "rows": rows}), 200
    except SQLAlchemyError as e:
        db.session.rollback()
        # MESSAGE_TEXT із SIGNAL лежить у e.orig.args[1]
        msg = e.orig.args[1] if getattr(e, "orig", None) and len(e.orig.args) > 1 else str(e)
        return jsonify({"ok": False, "error": msg}), 400


@stored_bp.post("/customers")
def add_customer():
    d = request.get_json(force=True)
    return call_proc("sp_insert_customer",
                     [d["first_name"], d["last_name"], d["email"], d["city"]])


@stored_bp.post("/order-items")
def add_order_item():
    d = request.get_json(force=True)
    return call_proc("sp_add_order_item",
                     [d["order_id"], d["product_name"], d["quantity"]])


@stored_bp.post("/categories/noname")
def add_noname_categories():
    return call_proc("sp_insert_noname_categories")


@stored_bp.get("/stats/product-price")
def product_price_stat():
    func = request.args.get("func", "MAX")
    return call_proc("sp_product_stat", [func])


@stored_bp.post("/product-split")
def split_product_table():
    return call_proc("sp_split_product_table")
