from sqlalchemy.orm import Session
from .geo import haversine_km
from .models import Airport, Route

AIRPORTS = [
    # iata, icao, name, city, lat, lon, role
    ("HYD", "VOHS", "Rajiv Gandhi International", "Hyderabad", 17.2403, 78.4294, "hub"),
    ("DEL", "VIDP", "Indira Gandhi International", "Delhi", 28.5562, 77.1000, "hub"),
    ("BOM", "VABB", "Chhatrapati Shivaji Maharaj International", "Mumbai", 19.0896, 72.8656, "spoke"),
    ("BLR", "VOBL", "Kempegowda International", "Bengaluru", 13.1986, 77.7066, "spoke"),
    ("MAA", "VOMM", "Chennai International", "Chennai", 12.9900, 80.1693, "spoke"),
    ("CCU", "VECC", "Netaji Subhas Chandra Bose International", "Kolkata", 22.6547, 88.4467, "spoke"),
    ("GOI", "VOGO", "Goa International (Dabolim)", "Goa", 15.3808, 73.8314, "spoke"),
    ("AMD", "VAAH", "Sardar Vallabhbhai Patel International", "Ahmedabad", 23.0772, 72.6347, "spoke"),
    ("PNQ", "VAPO", "Pune International", "Pune", 18.5821, 73.9197, "spoke"),
    ("COK", "VOCC", "Cochin International", "Kochi", 10.1520, 76.4019, "spoke"),
]
ROUTES = [
    ("HYD", "DEL", "hub_spoke"), ("HYD", "BOM", "hub_spoke"), ("HYD", "BLR", "hub_spoke"),
    ("HYD", "MAA", "hub_spoke"), ("HYD", "CCU", "hub_spoke"), ("HYD", "GOI", "hub_spoke"),
    ("DEL", "AMD", "hub_spoke"), ("DEL", "BOM", "hub_spoke"), ("DEL", "CCU", "hub_spoke"),
    ("DEL", "PNQ", "hub_spoke"),
    ("BOM", "BLR", "p2p"), ("MAA", "COK", "p2p"), ("AMD", "BOM", "p2p"),
]


def seed(db: Session) -> None:
    if db.query(Airport).count():
        return
    by = {}
    for iata, icao, name, city, lat, lon, role in AIRPORTS:
        a = Airport(iata=iata, icao=icao, name=name, city=city, country="IN",
                    lat=lat, lon=lon, role=role)
        db.add(a)
        by[iata] = a
    db.flush()
    for x, y, kind in ROUTES:
        o, d = sorted((x, y))
        km = haversine_km(by[o].lat, by[o].lon, by[d].lat, by[d].lon)
        db.add(Route(origin=o, destination=d, kind=kind, distance_km=km))
    db.commit()
