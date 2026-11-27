from flask import Blueprint
from my_project.auth.controller import (
    VenueController,
    ArtistController,
    EventController,
    CustomerController,
    SeatController,
    TicketController,
    OrderController,
    OrderItemController,
    PaymentController,
    EventArtistController,
    EventReviewController,
    StoredProcedureController,
)

api_bp = Blueprint("api", __name__, url_prefix="/api")

# Instantiate controllers
venue_controller = VenueController()
artist_controller = ArtistController()
event_controller = EventController()
customer_controller = CustomerController()
seat_controller = SeatController()
ticket_controller = TicketController()
order_controller = OrderController()
order_item_controller = OrderItemController()
payment_controller = PaymentController()
event_artist_controller = EventArtistController()
event_review_controller = EventReviewController()
sp_controller = StoredProcedureController()


def register_crud(bp, prefix, controller):
    bp.add_url_rule(f"/{prefix}", f"{prefix}_find_all", controller.find_all, methods=["GET"])
    bp.add_url_rule(f"/{prefix}/<int:entity_id>", f"{prefix}_find_by_id", controller.find_by_id, methods=["GET"])
    bp.add_url_rule(f"/{prefix}", f"{prefix}_create", controller.create, methods=["POST"])
    bp.add_url_rule(f"/{prefix}/<int:entity_id>", f"{prefix}_update", controller.update, methods=["PUT"])
    bp.add_url_rule(f"/{prefix}/<int:entity_id>", f"{prefix}_delete", controller.delete, methods=["DELETE"])


# Register standard CRUD routes
register_crud(api_bp, "venues", venue_controller)
register_crud(api_bp, "artists", artist_controller)
register_crud(api_bp, "events", event_controller)
register_crud(api_bp, "customers", customer_controller)
register_crud(api_bp, "seats", seat_controller)
register_crud(api_bp, "tickets", ticket_controller)
register_crud(api_bp, "orders", order_controller)
register_crud(api_bp, "order-items", order_item_controller)
register_crud(api_bp, "payments", payment_controller)
register_crud(api_bp, "event-reviews", event_review_controller)

# EventArtist (Junction table)
api_bp.add_url_rule("/event-artists", "event_artists_find_all", event_artist_controller.find_all, methods=["GET"])
api_bp.add_url_rule("/event-artists", "event_artists_create", event_artist_controller.create, methods=["POST"])
api_bp.add_url_rule(
    "/event-artists/<int:event_id>/<int:artist_id>",
    "event_artists_delete",
    event_artist_controller.delete_link,
    methods=["DELETE"],
)

# Relationship M:1 routes
api_bp.add_url_rule("/venues/<int:venue_id>/events", "venue_events", venue_controller.get_events, methods=["GET"])
api_bp.add_url_rule("/customers/<int:customer_id>/orders", "customer_orders", customer_controller.get_orders, methods=["GET"])
api_bp.add_url_rule("/events/<int:event_id>/reviews", "event_reviews_by_event", event_review_controller.get_by_event, methods=["GET"])

# Relationship M:M routes (via junction table)
api_bp.add_url_rule("/events/<int:event_id>/artists", "event_artists_list", event_controller.get_artists, methods=["GET"])
api_bp.add_url_rule("/artists/<int:artist_id>/events", "artist_events_list", artist_controller.get_events, methods=["GET"])

# Lab 5 Stored Procedure routes
api_bp.add_url_rule("/procedures/artists", "sp_insert_artist", sp_controller.insert_artist, methods=["POST"])
api_bp.add_url_rule("/procedures/event-artists", "sp_link_event_artist", sp_controller.link_event_artist, methods=["POST"])
api_bp.add_url_rule("/procedures/artists/noname", "sp_insert_noname_artists", sp_controller.insert_noname_artists, methods=["POST"])
api_bp.add_url_rule("/procedures/tickets/stats", "sp_ticket_price_stats", sp_controller.get_ticket_price_stats, methods=["GET"])
api_bp.add_url_rule("/procedures/artists/split-cursor", "sp_split_artists_cursor", sp_controller.split_artists_by_cursor, methods=["POST"])
