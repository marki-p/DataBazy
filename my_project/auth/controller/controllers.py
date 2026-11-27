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
    EventReviewService,
    StoredProcedureService,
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


class EventReviewController(GeneralController):
    def __init__(self):
        super().__init__(EventReviewService())

    def get_by_event(self, event_id):
        reviews = self.service.get_by_event(event_id)
        return jsonify(reviews), 200


class StoredProcedureController:
    def __init__(self, service=None):
        self.service = service or StoredProcedureService()

    def _run(self, fn, status=200):
        try:
            return jsonify(fn()), status
        except Exception as e:
            return jsonify({"error": str(e)}), 400

    def insert_artist(self):
        data = request.get_json() or {}
        if not data.get("name") or not data.get("genre"):
            return jsonify({"error": "Fields 'name' and 'genre' are required"}), 400
        return self._run(
            lambda: self.service.insert_artist(
                data["name"], data["genre"], data.get("country"), data.get("description")
            ),
            status=201,
        )

    def link_event_artist(self):
        data = request.get_json() or {}
        if not data.get("event_title") or not data.get("artist_name"):
            return jsonify({"error": "Fields 'event_title' and 'artist_name' are required"}), 400
        return self._run(
            lambda: self.service.link_event_artist_by_names(
                data["event_title"],
                data["artist_name"],
                data.get("performance_time"),
                data.get("is_headliner", 0),
            ),
            status=201,
        )

    def insert_noname_artists(self):
        data = request.get_json(silent=True) or {}
        start_num = data.get("start_num", 1)
        return self._run(lambda: self.service.insert_noname_artists(start_num), status=201)

    def get_ticket_price_stats(self):
        return self._run(self.service.get_ticket_price_stats, status=200)

    def split_artists_by_cursor(self):
        return self._run(self.service.split_artists_by_cursor, status=200)
