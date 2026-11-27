from flask import Flask
from my_project.utils.config import load_config
from my_project.utils.db import db
from my_project.ui import ui_bp
from my_project.auth.route import api_bp

def create_app(config_override=None):
    app = Flask(__name__)
    
    cfg = load_config()
    app.config.update(cfg)
    
    if config_override:
        app.config.update(config_override)

    db.init_app(app)

    app.register_blueprint(ui_bp)
    app.register_blueprint(api_bp)

    return app
