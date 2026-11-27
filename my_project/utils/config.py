import os
import yaml

def load_config():
    config_paths = [
        os.path.join(os.getcwd(), "config", "app.yml"),
        os.path.join(os.path.dirname(os.path.dirname(os.path.dirname(__file__))), "config", "app.yml"),
        os.path.join(os.path.dirname(__file__), "..", "..", "config", "app.yml"),
    ]
    
    cfg = {}
    for path in config_paths:
        if os.path.exists(path):
            with open(path, "r", encoding="utf-8") as f:
                cfg = yaml.safe_load(f) or {}
            break

    db_cfg = cfg.get("db", {})
    env_db_url = os.environ.get("DATABASE_URL")
    if env_db_url:
        database_uri = env_db_url
    elif os.environ.get("USE_SQLITE") == "1":
        database_uri = "sqlite:///concert_ua.db"
    else:
        user = db_cfg.get("user", "root")
        password = db_cfg.get("password", "rootpassword")
        host = db_cfg.get("host", "localhost")
        port = db_cfg.get("port", 3306)
        database = db_cfg.get("database", "concert_ua_db")
        
        # Check if MySQL port is accessible, otherwise fallback to local SQLite for convenience
        import socket
        sock = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
        sock.settimeout(0.5)
        is_mysql_up = False
        try:
            if sock.connect_ex((host, int(port))) == 0:
                is_mysql_up = True
        except Exception:
            pass
        finally:
            sock.close()

        if is_mysql_up:
            database_uri = f"mysql+pymysql://{user}:{password}@{host}:{port}/{database}"
        else:
            # Fallback to local SQLite if MySQL server is not active
            database_uri = "sqlite:///concert_ua.db"

    server_cfg = cfg.get("server", {})
    return {
        "SQLALCHEMY_DATABASE_URI": database_uri,
        "SQLALCHEMY_TRACK_MODIFICATIONS": False,
        "SERVER_HOST": server_cfg.get("host", "0.0.0.0"),
        "SERVER_PORT": server_cfg.get("port", 5000),
        "DEBUG": server_cfg.get("debug", True),
    }
