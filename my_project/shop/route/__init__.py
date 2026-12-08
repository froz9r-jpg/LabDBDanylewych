from ..controller import category_bp, product_bp, customer_bp, order_bp
from ...utils.errors import register_error_handlers


def register_routes(app):
    for bp in (category_bp, product_bp, customer_bp, order_bp):
        app.register_blueprint(bp)
    register_error_handlers(app)
