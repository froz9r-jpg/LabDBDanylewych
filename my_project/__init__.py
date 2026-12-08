from flask import Flask, jsonify

from my_project import config
from my_project.extensions import db


def create_app():
    app = Flask(__name__)
    app.config.from_object(config)
    app.json.ensure_ascii = False
    db.init_app(app)

    from my_project.stored_routes import stored_bp
    app.register_blueprint(stored_bp)

    @app.get("/")
    def index():
        return jsonify({
            "endpoints": [
                "POST /api/customers",
                "POST /api/order-items",
                "POST /api/categories/noname",
                "GET  /api/stats/product-price?func=MAX|MIN|SUM|AVG",
                "POST /api/product-split",
            ]
        })

    return app
