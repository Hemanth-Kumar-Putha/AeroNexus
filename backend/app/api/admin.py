from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from ..db import get_db
from ..geo import haversine_km
from ..models import Airport, Route
from ..schemas import AirportIn, AirportOut, AirportPatch, RouteIn, RouteOut
from ..security import require_admin

router = APIRouter(prefix="/api/v1/admin", tags=["admin"], dependencies=[Depends(require_admin)])


def _hub_ok(db: Session, o: str, d: str) -> bool:
    return db.query(Airport).filter(Airport.iata.in_([o, d]), Airport.role == "hub").count() > 0


@router.post("/airports", response_model=AirportOut, status_code=201)
def add_airport(body: AirportIn, db: Session = Depends(get_db)):
    iata = body.iata.upper()
    if db.get(Airport, iata):
        raise HTTPException(409, f"{iata} already exists.")
    a = Airport(**{**body.model_dump(), "iata": iata, "icao": body.icao.upper()})
    db.add(a)
    db.commit()
    return a


@router.patch("/airports/{iata}", response_model=AirportOut)
def update_airport(iata: str, body: AirportPatch, db: Session = Depends(get_db)):
    a = db.get(Airport, iata.upper())
    if not a:
        raise HTTPException(404, "Airport not found.")
    if body.role == "spoke" and a.role == "hub":
        # Demoting a hub must not strand hub_spoke routes that depend on it.
        broken = [r for r in db.query(Route).filter(
            (Route.origin == a.iata) | (Route.destination == a.iata), Route.kind == "hub_spoke")
            if not _other_is_hub(db, r, a.iata)]
        if broken:
            ids = [r.id for r in broken]
            raise HTTPException(409, f"Routes {ids} are hub_spoke and need this hub. Change or delete them first.")
    if body.role is not None:
        a.role = body.role
    if body.active is not None:
        a.active = body.active
    db.commit()
    return a


def _other_is_hub(db: Session, r: Route, leaving: str) -> bool:
    other = r.destination if r.origin == leaving else r.origin
    o = db.get(Airport, other)
    return bool(o and o.role == "hub")


@router.post("/routes", response_model=RouteOut, status_code=201)
def add_route(body: RouteIn, db: Session = Depends(get_db)):
    o, d = sorted((body.origin.upper(), body.destination.upper()))
    if o == d:
        raise HTTPException(422, "Origin and destination must differ.")
    ao, ad = db.get(Airport, o), db.get(Airport, d)
    if not ao or not ad:
        raise HTTPException(404, "Both airports must exist. Add them first.")
    if body.kind == "hub_spoke" and not _hub_ok(db, o, d):
        raise HTTPException(422, "A hub_spoke route needs at least one hub. Use p2p, or make an airport a hub first.")
    if db.query(Route).filter_by(origin=o, destination=d).first():
        raise HTTPException(409, "That route already exists.")
    r = Route(origin=o, destination=d, kind=body.kind,
              distance_km=haversine_km(ao.lat, ao.lon, ad.lat, ad.lon))
    db.add(r)
    db.commit()
    return r


@router.delete("/routes/{route_id}", status_code=204)
def delete_route(route_id: int, db: Session = Depends(get_db)):
    r = db.get(Route, route_id)
    if not r:
        raise HTTPException(404, "Route not found.")
    db.delete(r)
    db.commit()
