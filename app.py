from my_project import create_app

app = create_app()

if __name__ == "__main__":
    host = app.config.get("SERVER_HOST", "0.0.0.0")
    port = app.config.get("SERVER_PORT", 5000)
    debug = app.config.get("DEBUG", True)
    print(f"Starting Concert.ua Backend on http://{host}:{port}")
    app.run(host=host, port=port, debug=debug)
