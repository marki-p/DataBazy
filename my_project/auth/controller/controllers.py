from flask import jsonify, request
from my_project.auth.service import (
    VenueService,
    ArtistService,
    EventService,
    CustomerService,
    SeatService,
    TicketService,
    OrderService,
    OrderItemService,
    PaymentService,
    EventArtistService,
)
from .general_controller import GeneralController


class VenueController(GeneralController):
    def __init__(self):
        super().__init__(VenueService())

    def get_events(self, venue_id):
        events = self.service.get_events(venue_id)
        return jsonify(events), 200


class ArtistController(GeneralController):
    def __init__(self):
        super().__init__(ArtistService())

    def get_events(self, artist_id):
        events = self.service.get_events(artist_id)
        return jsonify(events), 200


class EventController(GeneralController):
    def __init__(self):
        super().__init__(EventService())

    def get_artists(self, event_id):
        artists = self.service.get_artists(event_id)
        return jsonify(artists), 200


class CustomerController(GeneralController):
    def __init__(self):
        super().__init__(CustomerService())

    def get_orders(self, customer_id):
        orders = self.service.get_orders(customer_id)
        return jsonify(orders), 200


class SeatController(GeneralController):
    def __init__(self):
        super().__init__(SeatService())


class TicketController(GeneralController):
    def __init__(self):
        super().__init__(TicketService())


class OrderController(GeneralController):
    def __init__(self):
        super().__init__(OrderService())


class OrderItemController(GeneralController):
    def __init__(self):
        super().__init__(OrderItemService())


class PaymentController(GeneralController):
    def __init__(self):
        super().__init__(PaymentService())


class EventArtistController(GeneralController):
    def __init__(self):
        super().__init__(EventArtistService())

    def delete_link(self, event_id, artist_id):
        success = self.service.delete_link(event_id, artist_id)
        if not success:
            return jsonify({"error": "Link not found"}), 404
        return jsonify({"message": "Link deleted successfully"}), 200
