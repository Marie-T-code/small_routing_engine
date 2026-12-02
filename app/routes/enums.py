# enums.py - valid catégories for Route profiles
# Layer : Enum
# Defines RouteProfile - used for input validation and database filtering.

from enum import Enum

class RouteProfile(Enum):
    FLAT = "flat"
    SLOPE = "slope"