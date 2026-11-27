import datetime
from decimal import Decimal
from my_project.utils.db import db

def utc_now():
    return datetime.datetime.now(datetime.timezone.utc)

class DTOModelMixin:
    def to_dto(self):
        result = {}
        for c in self.__table__.columns:
            val = getattr(self, c.name)
            if isinstance(val, (datetime.datetime, datetime.date, datetime.time)):
                val = val.isoformat()
            elif isinstance(val, Decimal):
                val = float(val)
            result[c.name] = val
        return result


class Venue(db.Model, DTOModelMixin):
    __tablename__ = "venues"
    venue_id = db.Column(db.Integer, primary_key=True, autoincrement=True)
    name = db.Column(db.String(150), nullable=False)
    city = db.Column(db.String(100), nullable=False)
    address = db.Column(db.String(255), nullable=False)
    capacity = db.Column(db.Integer, nullable=False)
    contact_phone = db.Column(db.String(30), nullable=True)

    events = db.relationship("Event", back_populates="venue", cascade="all, delete-orphan", lazy="select")
    seats = db.relationship("Seat", back_populates="venue", cascade="all, delete-orphan", lazy="select")


class Artist(db.Model, DTOModelMixin):
    __tablename__ = "artists"
    artist_id = db.Column(db.Integer, primary_key=True, autoincrement=True)
    name = db.Column(db.String(150), nullable=False)
    genre = db.Column(db.String(100), nullable=False)
    country = db.Column(db.String(100), nullable=False, default="Україна")
    description = db.Column(db.Text, nullable=True)

    event_artists = db.relationship("EventArtist", back_populates="artist", cascade="all, delete-orphan", lazy="select")


class Event(db.Model, DTOModelMixin):
    __tablename__ = "events"
    event_id = db.Column(db.Integer, primary_key=True, autoincrement=True)
    venue_id = db.Column(db.Integer, db.ForeignKey("venues.venue_id", ondelete="RESTRICT", onupdate="CASCADE"), nullable=False)
    title = db.Column(db.String(200), nullable=False)
    event_type = db.Column(db.String(50), nullable=False, default="Концерт")
    start_datetime = db.Column(db.DateTime, nullable=False)
    end_datetime = db.Column(db.DateTime, nullable=False)
    age_restriction = db.Column(db.Integer, nullable=False, default=0)
    description = db.Column(db.Text, nullable=True)

    venue = db.relationship("Venue", back_populates="events", lazy="select")
    event_artists = db.relationship("EventArtist", back_populates="event", cascade="all, delete-orphan", lazy="select")
    tickets = db.relationship("Ticket", back_populates="event", cascade="all, delete-orphan", lazy="select")


class EventArtist(db.Model, DTOModelMixin):
    __tablename__ = "event_artists"
    event_id = db.Column(db.Integer, db.ForeignKey("events.event_id", ondelete="CASCADE", onupdate="CASCADE"), primary_key=True)
    artist_id = db.Column(db.Integer, db.ForeignKey("artists.artist_id", ondelete="RESTRICT", onupdate="CASCADE"), primary_key=True)
    performance_time = db.Column(db.Time, nullable=True)
    is_headliner = db.Column(db.Boolean, nullable=False, default=False)

    event = db.relationship("Event", back_populates="event_artists", lazy="select")
    artist = db.relationship("Artist", back_populates="event_artists", lazy="select")


class Seat(db.Model, DTOModelMixin):
    __tablename__ = "seats"
    seat_id = db.Column(db.Integer, primary_key=True, autoincrement=True)
    venue_id = db.Column(db.Integer, db.ForeignKey("venues.venue_id", ondelete="CASCADE", onupdate="CASCADE"), nullable=False)
    sector_name = db.Column(db.String(50), nullable=False)
    row_num = db.Column(db.Integer, nullable=True)
    seat_number = db.Column(db.Integer, nullable=True)

    venue = db.relationship("Venue", back_populates="seats", lazy="select")
    tickets = db.relationship("Ticket", back_populates="seat", lazy="select")


class Ticket(db.Model, DTOModelMixin):
    __tablename__ = "tickets"
    ticket_id = db.Column(db.Integer, primary_key=True, autoincrement=True)
    event_id = db.Column(db.Integer, db.ForeignKey("events.event_id", ondelete="CASCADE", onupdate="CASCADE"), nullable=False)
    seat_id = db.Column(db.Integer, db.ForeignKey("seats.seat_id", ondelete="RESTRICT", onupdate="CASCADE"), nullable=False)
    price = db.Column(db.Numeric(10, 2), nullable=False)
    status = db.Column(db.String(20), nullable=False, default="AVAILABLE")
    barcode = db.Column(db.String(64), nullable=False, unique=True)

    event = db.relationship("Event", back_populates="tickets", lazy="select")
    seat = db.relationship("Seat", back_populates="tickets", lazy="select")


class Customer(db.Model, DTOModelMixin):
    __tablename__ = "customers"
    customer_id = db.Column(db.Integer, primary_key=True, autoincrement=True)
    first_name = db.Column(db.String(50), nullable=False)
    last_name = db.Column(db.String(50), nullable=False)
    email = db.Column(db.String(120), nullable=False, unique=True)
    phone = db.Column(db.String(25), nullable=False)
    created_at = db.Column(db.DateTime, nullable=False, default=utc_now)

    orders = db.relationship("Order", back_populates="customer", lazy="select")


class Order(db.Model, DTOModelMixin):
    __tablename__ = "orders"
    order_id = db.Column(db.Integer, primary_key=True, autoincrement=True)
    customer_id = db.Column(db.Integer, db.ForeignKey("customers.customer_id", ondelete="RESTRICT", onupdate="CASCADE"), nullable=False)
    order_date = db.Column(db.DateTime, nullable=False, default=utc_now)
    delivery_method = db.Column(db.String(30), nullable=False, default="ELECTRONIC")
    delivery_cost = db.Column(db.Numeric(10, 2), nullable=False, default=0.00)
    delivery_address = db.Column(db.String(255), nullable=True)
    total_amount = db.Column(db.Numeric(10, 2), nullable=False, default=0.00)
    order_status = db.Column(db.String(20), nullable=False, default="PENDING")

    customer = db.relationship("Customer", back_populates="orders", lazy="select")
    order_items = db.relationship("OrderItem", back_populates="order", cascade="all, delete-orphan", lazy="select")
    payments = db.relationship("Payment", back_populates="order", cascade="all, delete-orphan", lazy="select")


class OrderItem(db.Model, DTOModelMixin):
    __tablename__ = "order_items"
    order_item_id = db.Column(db.Integer, primary_key=True, autoincrement=True)
    order_id = db.Column(db.Integer, db.ForeignKey("orders.order_id", ondelete="CASCADE", onupdate="CASCADE"), nullable=False)
    ticket_id = db.Column(db.Integer, db.ForeignKey("tickets.ticket_id", ondelete="RESTRICT", onupdate="CASCADE"), nullable=False, unique=True)
    unit_price = db.Column(db.Numeric(10, 2), nullable=False)

    order = db.relationship("Order", back_populates="order_items", lazy="select")
    ticket = db.relationship("Ticket", lazy="select")


class Payment(db.Model, DTOModelMixin):
    __tablename__ = "payments"
    payment_id = db.Column(db.Integer, primary_key=True, autoincrement=True)
    order_id = db.Column(db.Integer, db.ForeignKey("orders.order_id", ondelete="CASCADE", onupdate="CASCADE"), nullable=False)
    payment_date = db.Column(db.DateTime, nullable=False, default=utc_now)
    amount = db.Column(db.Numeric(10, 2), nullable=False)
    payment_method = db.Column(db.String(50), nullable=False)
    payment_status = db.Column(db.String(50), nullable=False)
    transaction_reference = db.Column(db.String(100), nullable=True)

    order = db.relationship("Order", back_populates="payments", lazy="select")


class EventReview(db.Model, DTOModelMixin):
    __tablename__ = "event_reviews"
    review_id = db.Column(db.Integer, primary_key=True, autoincrement=True)
    # 1:M referential integrity with events is enforced by MySQL triggers instead of physical FK
    event_id = db.Column(db.Integer, nullable=False)
    author_name = db.Column(db.String(100), nullable=False)
    rating = db.Column(db.Integer, nullable=False)
    comment = db.Column(db.String(500), nullable=True)
    created_at = db.Column(db.DateTime, nullable=False, default=utc_now)
