from math import asin, cos, radians, sin, sqrt


def haversine_km(lat1, lon1, lat2, lon2) -> int:
    r = 6371.0
    p1, p2 = radians(lat1), radians(lat2)
    dphi, dl = p2 - p1, radians(lon2 - lon1)
    a = sin(dphi / 2) ** 2 + cos(p1) * cos(p2) * sin(dl / 2) ** 2
    return round(2 * r * asin(sqrt(a)))
