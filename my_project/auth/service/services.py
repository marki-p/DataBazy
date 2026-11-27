from my_project.auth.dao import (
    VenueDAO,
    ArtistDAO,
    EventDAO,
    CustomerDAO,
    SeatDAO,
    TicketDAO,
    OrderDAO,
    OrderItemDAO,
    PaymentDAO,
    EventArtistDAO,
)
from .general_service import GeneralService


class VenueService(GeneralService):
    def __init__(self):
        super().__init__(VenueDAO())

    def get_events(self, venue_id):
        events = self.dao.get_events(venue_id)
        return [e.to_dto() for e in events]


class ArtistService(GeneralService):
    def __init__(self):
        super().__init__(ArtistDAO())

    def get_events(self, artist_id):
        events = self.dao.get_events(artist_id)
        return [e.to_dto() for e in events]


class EventService(GeneralService):
    def __init__(self):
        super().__init__(EventDAO())

    def get_artists(self, event_id):
        artists = self.dao.get_artists(event_id)
        return [a.to_dto() for a in artists]


class CustomerService(GeneralService):
    def __init__(self):
        super().__init__(CustomerDAO())

    def get_orders(self, customer_id):
        orders = self.dao.get_orders(customer_id)
        return [o.to_dto() for o in orders]


class SeatService(GeneralService):
    def __init__(self):
        super().__init__(SeatDAO())


class TicketService(GeneralService):
    def __init__(self):
        super().__init__(TicketDAO())


class OrderService(GeneralService):
    def __init__(self):
        super().__init__(OrderDAO())


class OrderItemService(GeneralService):
    def __init__(self):
        super().__init__(OrderItemDAO())


class PaymentService(GeneralService):
    def __init__(self):
        super().__init__(PaymentDAO())


class EventArtistService(GeneralService):
    def __init__(self):
        super().__init__(EventArtistDAO())

    def delete_link(self, event_id, artist_id):
        return self.dao.delete_by_composite_id(event_id, artist_id)
