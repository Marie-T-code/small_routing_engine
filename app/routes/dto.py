# dto.py —  data transfer objects for the route service
# layer: DTO
# defines RouteSearchRequest (input validation) and RouteSearchResponse (Wraps SQL GeoJSON output)
# No use for a "model" module yet as the Database returns the geojson

from dataclasses import dataclass

from routes.enums import RouteProfile
from routes.exceptions import InvalidSpeedError, InvalidProfileError
from utils.validation import check_endpoints


@dataclass
class RouteSearchRequest:
    lat_start: float
    lon_start: float
    lat_end: float
    lon_end: float
    profile: RouteProfile
    speed_kmh: float

    def __post_init__(self):
        try:
            self.profile = RouteProfile(self.profile)
            # raw str accepted, converted in __post_init__
        except ValueError as e:
            valid = ", ".join(c.value for c in RouteProfile)
            raise InvalidProfileError(
                f"Invalid profile. Expected: {valid}"
            ) from e
        check_endpoints(self.lat_start, self.lon_start, self.lat_end, self.lon_end)
        if not (10 <= self.speed_kmh <= 25):
            raise InvalidSpeedError(
                f"Invalid speed: {self.speed_kmh}. Expected between 10 and 25 km/h")


@dataclass
class RouteSearchResponse:
    result: dict
