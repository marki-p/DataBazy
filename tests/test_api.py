import pytest
from datetime import datetime, time
from my_project import create_app
from my_project.utils.db import db
from my_project.auth.domain.models import Venue, Artist, Event, EventArtist, Customer, Order

@pytest.fixture
def app():
    app = create_app({
        "TESTING": True,
        "SQLALCHEMY_DATABASE_URI": "sqlite:///:memory:",
        "SQLALCHEMY_TRACK_MODIFICATIONS": False,
    })

    with app.app_context():
        db.create_all()

        # Seed minimal test data
        v1 = Venue(name="НСК Олімпійський", city="Київ", address="вул. Велика Васильківська, 55", capacity=70000, contact_phone="+380442223344")
        v2 = Venue(name="!FESTrepublic", city="Львів", address="вул. Старознесенська, 24-26", capacity=3000, contact_phone="+380671234567")
        db.session.add_all([v1, v2])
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
            description="Благодійний концерт"
        )
        db.session.add(e1)
        db.session.commit()

        ea1 = EventArtist(event_id=e1.event_id, artist_id=a1.artist_id, performance_time=time(19, 30), is_headliner=True)
        ea2 = EventArtist(event_id=e1.event_id, artist_id=a2.artist_id, performance_time=time(19, 0), is_headliner=False)
        db.session.add_all([ea1, ea2])
        db.session.commit()

        c1 = Customer(first_name="Маркіян", last_name="Пирч", email="markiian.pyrch@gmail.com", phone="+380671112233")
        db.session.add(c1)
        db.session.commit()

        o1 = Order(customer_id=c1.customer_id, delivery_method="ELECTRONIC", total_amount=1500.00, order_status="PAID")
        db.session.add(o1)
        db.session.commit()

        yield app

        db.drop_all()


@pytest.fixture
def client(app):
    return app.test_client()


def test_get_all_venues(client):
    res = client.get("/api/venues")
    assert res.status_code == 200
    data = res.get_json()
    assert len(data) >= 2
    assert data[0]["name"] == "НСК Олімпійський"


def test_get_venue_by_id(client):
    res = client.get("/api/venues/1")
    assert res.status_code == 200
    data = res.get_json()
    assert data["venue_id"] == 1
    assert data["city"] == "Київ"


def test_create_venue(client):
    payload = {
        "name": "Палац Спорту",
        "city": "Київ",
        "address": "Спортивна площа, 1",
        "capacity": 10000,
        "contact_phone": "+380442467405"
    }
    res = client.post("/api/venues", json=payload)
    assert res.status_code == 201
    data = res.get_json()
    assert data["name"] == "Палац Спорту"
    assert data["venue_id"] is not None


def test_update_venue(client):
    update_data = {"capacity": 75000}
    res = client.put("/api/venues/1", json=update_data)
    assert res.status_code == 200
    data = res.get_json()
    assert data["capacity"] == 75000


def test_delete_venue(client):
    # First create a new venue to delete safely
    res_create = client.post("/api/venues", json={
        "name": "Тестовий зал для видалення",
        "city": "Львів",
        "address": "вул. Тестова, 1",
        "capacity": 500
    })
    created_id = res_create.get_json()["venue_id"]

    res_del = client.delete(f"/api/venues/{created_id}")
    assert res_del.status_code == 200
    assert res_del.get_json()["message"] == "Resource deleted successfully"

    # Verify 404 on subsequent get
    res_check = client.get(f"/api/venues/{created_id}")
    assert res_check.status_code == 404


def test_m1_venue_events(client):
    # M:1 relationship from event to venue, query from venue side:
    res = client.get("/api/venues/1/events")
    assert res.status_code == 200
    data = res.get_json()
    assert len(data) >= 1
    assert data[0]["title"] == "Океан Ельзи: Великий сольний концерт"


def test_m1_customer_orders(client):
    # Customer to orders
    res = client.get("/api/customers/1/orders")
    assert res.status_code == 200
    data = res.get_json()
    assert len(data) == 1
    assert float(data[0]["total_amount"]) == 1500.0


def test_mm_event_artists(client):
    # M:M junction query: for event 1, get all artists
    res = client.get("/api/events/1/artists")
    assert res.status_code == 200
    artists = res.get_json()
    assert len(artists) == 2
    names = [a["name"] for a in artists]
    assert "Океан Ельзи" in names
    assert "Jerry Heil" in names


def test_mm_artist_events(client):
    # M:M junction query: for artist 1, get all events
    res = client.get("/api/artists/1/events")
    assert res.status_code == 200
    events = res.get_json()
    assert len(events) == 1
    assert events[0]["title"] == "Океан Ельзи: Великий сольний концерт"
