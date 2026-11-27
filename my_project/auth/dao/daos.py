import datetime
from decimal import Decimal
from my_project.utils.db import db
from my_project.auth.domain.models import (
    Venue,
    Artist,
    Event,
    EventArtist,
    Seat,
    Ticket,
    Customer,
    Order,
    OrderItem,
    Payment,
    EventReview,
)
from .general_dao import GeneralDAO


def _serialize_value(val):
    if isinstance(val, (datetime.datetime, datetime.date, datetime.time)):
        return val.isoformat()
    if isinstance(val, Decimal):
        return float(val)
    return val


class VenueDAO(GeneralDAO):
    def __init__(self):
        super().__init__(Venue)

    def get_events(self, venue_id):
        return Event.query.filter_by(venue_id=venue_id).all()


class ArtistDAO(GeneralDAO):
    def __init__(self):
        super().__init__(Artist)

    def get_events(self, artist_id):
        return Event.query.join(EventArtist, Event.event_id == EventArtist.event_id)\
                          .filter(EventArtist.artist_id == artist_id).all()


class EventDAO(GeneralDAO):
    def __init__(self):
        super().__init__(Event)

    def get_artists(self, event_id):
        return Artist.query.join(EventArtist, Artist.artist_id == EventArtist.artist_id)\
                           .filter(EventArtist.event_id == event_id).all()


class CustomerDAO(GeneralDAO):
    def __init__(self):
        super().__init__(Customer)

    def get_orders(self, customer_id):
        return Order.query.filter_by(customer_id=customer_id).all()


class SeatDAO(GeneralDAO):
    def __init__(self):
        super().__init__(Seat)


class TicketDAO(GeneralDAO):
    def __init__(self):
        super().__init__(Ticket)


class OrderDAO(GeneralDAO):
    def __init__(self):
        super().__init__(Order)


class OrderItemDAO(GeneralDAO):
    def __init__(self):
        super().__init__(OrderItem)


class PaymentDAO(GeneralDAO):
    def __init__(self):
        super().__init__(Payment)


class EventArtistDAO(GeneralDAO):
    def __init__(self):
        super().__init__(EventArtist)

    def find_by_composite_id(self, event_id, artist_id):
        return EventArtist.query.filter_by(event_id=event_id, artist_id=artist_id).first()

    def delete_by_composite_id(self, event_id, artist_id):
        item = self.find_by_composite_id(event_id, artist_id)
        if not item:
            return False
        db.session.delete(item)
        db.session.commit()
        return True


class EventReviewDAO(GeneralDAO):
    def __init__(self):
        super().__init__(EventReview)

    def get_by_event(self, event_id):
        return EventReview.query.filter_by(event_id=event_id).all()


class StoredProcedureDAO:
    def call_procedure(self, proc_name, args=()):
        if db.engine.dialect.name != "mysql":
            raise RuntimeError("Stored procedures require a MySQL database connection")
        raw_conn = db.session.connection().connection
        cursor = raw_conn.cursor()
        try:
            cursor.callproc(proc_name, args)
            rows = []
            while True:
                if cursor.description:
                    columns = [col[0] for col in cursor.description]
                    rows = [
                        {col: _serialize_value(val) for col, val in zip(columns, row)}
                        for row in cursor.fetchall()
                    ]
                if not cursor.nextset():
                    break
            db.session.commit()
            return rows
        except Exception:
            db.session.rollback()
            raise
        finally:
            cursor.close()
