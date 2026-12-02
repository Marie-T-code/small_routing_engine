# validation.py

# parse_profile : parse string in RouteProfile or fails
# common function used by routes and pois (depending on routes)

from routes.enums import RouteProfile
from routes.exceptions import InvalidProfileError

def parse_profile(value: str | None) -> RouteProfile:
    try:
        return RouteProfile(value)
        # raw str accepted, converted in __post_init__
    except ValueError as e:
        valid = ", ".join(c.value for c in RouteProfile)
        raise InvalidProfileError(
            f"Invalid profile. Expected: {valid}"
        ) from e
