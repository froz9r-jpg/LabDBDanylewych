import os
import yaml
from flask import Flask
from flask_sqlalchemy import SQLAlchemy

db = SQLAlchemy()


def create_app() -> Flask:
    app = Flask(__name__)
    cfg_path = os.path.join(os.path.dirname(__file__), "..", "config", "app.yml")
    with open(cfg_path, encoding="utf-8") as f:
        app.config.update(yaml.safe_load(f)["default"])

    db.init_app(app)

    from .shop.route import register_routes
    register_routes(app)

    with app.app_context():
        from .shop import domain  # noqa: F401
        db.create_all()
    return app
