from datetime import datetime, time
import pytest
from my_project import create_app
from my_project.utils.db import db
from my_project.auth.domain.models import (
    Venue,
    Artist,
    Event,
    EventArtist,
    Customer,
    Order,
    EventReview,
)
from my_project.auth.route.routes import sp_controller


@pytest.fixture
def app():
    app = create_app({
        "TESTING": True,
        "SQLALCHEMY_DATABASE_URI": "sqlite:///:memory:",
        "SQLALCHEMY_TRACK_MODIFICATIONS": False,
    })

    with app.app_context():
        db.create_all()

        v1 = Venue(name="НСК Олімпійський", city="Київ", address="вул. Велика Васильківська, 55", capacity=70000, contact_phone="+380442223344")
        db.session.add(v1)
        db.session.commit()

        a1 = Artist(name="Океан Ельзи", genre="Рок", country="Україна", description="Легендарний гурт")
        a2 = Artist(name="Jerry Heil", genre="Поп", country="Україна", description="Співачка")
        db.session.add_all([a1, a2])
        db.session.commit()

        e1 = Event(
            venue_id=v1.venue_id,
            title="Океан Ельзи: Великий сольний концерт",
            event_type="Концерт",
            start_datetime=datetime(2026, 11, 15, 19, 0),
            end_datetime=datetime(2026, 11, 15, 22, 30),
            age_restriction=0,
            description="Благодійний концерт",
        )
        db.session.add(e1)
        db.session.commit()

        ea1 = EventArtist(event_id=e1.event_id, artist_id=a1.artist_id, performance_time=time(19, 30), is_headliner=True)
        db.session.add(ea1)
        db.session.commit()

        c1 = Customer(first_name="Маркіян", last_name="Пирч", email="markiian.pyrch@gmail.com", phone="+380671112233")
        db.session.add(c1)
        db.session.commit()

        o1 = Order(customer_id=c1.customer_id, delivery_method="ELECTRONIC", total_amount=1500.00, order_status="PAID")
        db.session.add(o1)
        db.session.commit()

        r1 = EventReview(event_id=e1.event_id, author_name="Олена", rating=5, comment="Супер!")
        db.session.add(r1)
        db.session.commit()

        yield app
        db.drop_all()


@pytest.fixture
def client(app):
    return app.test_client()


def test_crud_and_event_reviews(client):
    res = client.get("/api/events/1/reviews")
    assert res.status_code == 200
    assert len(res.get_json()) == 1

    res_create = client.post("/api/event-reviews", json={
        "event_id": 1,
        "author_name": "Тарас",
        "rating": 5,
        "comment": "Атмосферно!",
    })
    assert res_create.status_code == 201
    review_id = res_create.get_json()["review_id"]

    res_del = client.delete(f"/api/event-reviews/{review_id}")
    assert res_del.status_code == 200


def test_stored_procedure_controllers(client, monkeypatch):
    calls = []

    def fake_call_procedure(proc_name, args=()):
        calls.append((proc_name, args))
        if proc_name == "sp_insert_artist":
            return [{"artist_id": 3, "name": args[0], "genre": args[1], "country": args[2] or "Україна", "description": args[3]}]
        if proc_name == "sp_link_event_artist_by_names":
            return [{"event_id": 1, "artist_id": 2, "performance_time": args[2], "is_headliner": args[3]}]
        if proc_name == "sp_insert_noname_artists":
            return [{"artist_id": i, "name": f"Noname{args[0] + idx}"} for idx, i in enumerate(range(10, 20))]
        if proc_name == "sp_get_ticket_price_stats":
            return [{"min_price": 600.0, "max_price": 2200.0, "sum_price": 16800.0, "avg_price": 1120.0}]
        if proc_name == "sp_split_artists_by_cursor":
            return [{"table_1": "artists_split_1_test", "table_2": "artists_split_2_test", "rows_in_table_1": 1, "rows_in_table_2": 1}]
        return []

    monkeypatch.setattr(sp_controller.service.dao, "call_procedure", fake_call_procedure)

    r1 = client.post("/api/procedures/artists", json={"name": "Klavdia Petrivna", "genre": "Поп"})
    assert r1.status_code == 201
    assert r1.get_json()["name"] == "Klavdia Petrivna"

    r2 = client.post("/api/procedures/event-artists", json={
        "event_title": "Океан Ельзи: Великий сольний концерт",
        "artist_name": "Jerry Heil",
        "performance_time": "19:00:00",
        "is_headliner": 0,
    })
    assert r2.status_code == 201
    assert r2.get_json()["artist_id"] == 2

    r3 = client.post("/api/procedures/artists/noname", json={"start_num": 5})
    assert r3.status_code == 201
    assert len(r3.get_json()) == 10
    assert r3.get_json()[0]["name"] == "Noname5"

    r4 = client.get("/api/procedures/tickets/stats")
    assert r4.status_code == 200
    assert r4.get_json()["max_price"] == 2200.0

    r5 = client.post("/api/procedures/artists/split-cursor")
    assert r5.status_code == 200
    assert "table_1" in r5.get_json()

    assert [c[0] for c in calls] == [
        "sp_insert_artist",
        "sp_link_event_artist_by_names",
        "sp_insert_noname_artists",
        "sp_get_ticket_price_stats",
        "sp_split_artists_by_cursor",
    ]


def test_stored_procedure_validation_errors(client):
    assert client.post("/api/procedures/artists", json={"name": "OnlyName"}).status_code == 400
    assert client.post("/api/procedures/event-artists", json={"event_title": "OnlyTitle"}).status_code == 400
    # Calling on SQLite without MySQL raises error cleanly handled as HTTP 400
    assert client.get("/api/procedures/tickets/stats").status_code == 400


def test_stored_procedure_dao_mysql_cursor(app, monkeypatch):
    from decimal import Decimal
    from my_project.auth.dao.daos import StoredProcedureDAO

    class FakeCursor:
        def __init__(self):
            self.description = [("min_price",), ("max_price",)]
            self._sets = 1
            self.closed = False

        def callproc(self, name, args):
            assert name == "sp_get_ticket_price_stats"
            assert args == ()

        def fetchall(self):
            return [(Decimal("600.00"), Decimal("2200.00"))]

        def nextset(self):
            self._sets -= 1
            self.description = None
            return self._sets > 0

        def close(self):
            self.closed = True

    fake_cursor = FakeCursor()

    class FakeRawConn:
        def cursor(self):
            return fake_cursor

    class FakeConn:
        connection = FakeRawConn()

    with app.app_context():
        monkeypatch.setattr(db.engine.dialect, "name", "mysql")
        monkeypatch.setattr(db.session, "connection", lambda: FakeConn())
        rows = StoredProcedureDAO().call_procedure("sp_get_ticket_price_stats", ())
        assert rows == [{"min_price": 600.0, "max_price": 2200.0}]
        assert fake_cursor.closed is True
