from datetime import datetime, timezone
from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session
from ..db import get_db
from ..models import Airport, Route
from ..schemas import AirlineOut, NetworkOut

router = APIRouter(prefix="/api/v1", tags=["network"])


@router.get("/network", response_model=NetworkOut)
def get_network(db: Session = Depends(get_db)):
    """Everything the map needs: active airports (with hub/spoke role) and
    active routes (with hub_spoke / p2p kind). Public, read-only."""
    airports = db.query(Airport).filter(Airport.active).order_by(Airport.iata).all()
    codes = {a.iata for a in airports}
    routes = [r for r in db.query(Route).filter(Route.active).order_by(Route.id).all()
              if r.origin in codes and r.destination in codes]
    return NetworkOut(
        airline=AirlineOut(code="SK", name="SkyLink Airways"),
        source="simulated",
        generated_at=datetime.now(timezone.utc),
        airports=airports,
        routes=routes,
    )
