# blueprint.py — HTTP blueprint for the routing engine
# Layer : Blueprint
# Exposes /api/route — computes a Dijkstra-based bicycle route and returns GeoJSON.
# Exposes /api/coverage — shows the graph bounding box

from flask import Blueprint, jsonify, request

from config import get_db_conn
from routes.repository import RouteRepository
from routes.service import RouteService
from routes.dto import RouteSearchRequest


blueprint_route = Blueprint("blueprint_route", __name__)


@blueprint_route.route("/api/route", methods=["GET"])
def get_route():
    lat_start = request.args.get("lat_start", type=float)
    lon_start = request.args.get("lon_start", type=float)
    lat_end = request.args.get("lat_end", type=float)
    lon_end = request.args.get("lon_end", type=float)
    profile = request.args.get("profile")
    speed_kmh = request.args.get("speed_kmh", type=float)
    if None in (lat_start, lon_start, lat_end, lon_end, profile, speed_kmh):
        return jsonify({
            "status": "error",
            "message": "Missing or invalid parameters. "
            "Expected: lat_start, lon_start, lat_end, lon_end, profile, speed_kmh"
        }), 400
    route_search = RouteSearchRequest(lat_start=lat_start, lon_start=lon_start, lat_end=lat_end, lon_end=lon_end, profile=profile, speed_kmh=speed_kmh)
    conn = get_db_conn()
    try:
        repo = RouteRepository(conn)
        service = RouteService(repo)
        route = service.search(route_search)
        return jsonify(route.result), 200
    finally:
        conn.close()


@blueprint_route.route("/api/coverage", methods=["GET"])
def get_coverage():
    conn = get_db_conn()
    try:
        repo = RouteRepository(conn)
        service = RouteService(repo)
        coverage = service.get_coverage()
        return jsonify(coverage), 200
    finally:
        conn.close()
