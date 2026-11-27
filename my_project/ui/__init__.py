# UI blueprint or static assets placeholder
from flask import Blueprint, jsonify, Response

ui_bp = Blueprint("ui", __name__, url_prefix="/")

@ui_bp.route("/favicon.ico")
def favicon():
    return Response(status=204)

@ui_bp.route("/")
def home():
    return jsonify({
        "status": "online",
        "service": "Concert.ua RESTful API Service",
        "version": "1.0.0",
        "docs": {
            "venues": "/api/venues",
            "events": "/api/events",
            "artists": "/api/artists",
            "customers": "/api/customers",
            "orders": "/api/orders",
            "tickets": "/api/tickets",
            "seats": "/api/seats",
            "payments": "/api/payments",
            "order_items": "/api/order-items",
            "event_artists": "/api/event-artists",
            "event_reviews": "/api/event-reviews",
            "relationship_m1_venue_events": "/api/venues/<id>/events",
            "relationship_m1_customer_orders": "/api/customers/<id>/orders",
            "relationship_m1_event_reviews": "/api/events/<id>/reviews",
            "relationship_mm_event_artists": "/api/events/<id>/artists",
            "relationship_mm_artist_events": "/api/artists/<id>/events",
            "sp_insert_artist": "POST /api/procedures/artists",
            "sp_link_event_artist": "POST /api/procedures/event-artists",
            "sp_insert_noname_artists": "POST /api/procedures/artists/noname",
            "sp_ticket_price_stats": "GET /api/procedures/tickets/stats",
            "sp_split_artists_cursor": "POST /api/procedures/artists/split-cursor",
        }
    })
