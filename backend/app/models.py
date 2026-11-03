from sqlalchemy import CheckConstraint, ForeignKey, String, UniqueConstraint
from sqlalchemy.orm import Mapped, mapped_column
from .db import Base


class Airport(Base):
    __tablename__ = "airports"
    iata: Mapped[str] = mapped_column(String(3), primary_key=True)
    icao: Mapped[str] = mapped_column(String(4), unique=True)
    name: Mapped[str] = mapped_column(String(120))
    city: Mapped[str] = mapped_column(String(80))
    country: Mapped[str] = mapped_column(String(2), default="IN")
    lat: Mapped[float]
    lon: Mapped[float]
    # Decided by the admin: 'hub' or 'spoke'.
    role: Mapped[str] = mapped_column(String(8), default="spoke")
    # Only active airports are part of the airline's network.
    active: Mapped[bool] = mapped_column(default=True)


class Route(Base):
    """One row per city pair (both directions). origin < destination alphabetically."""
    __tablename__ = "routes"
    __table_args__ = (
        UniqueConstraint("origin", "destination"),
        CheckConstraint("origin < destination"),
    )
    id: Mapped[int] = mapped_column(primary_key=True, autoincrement=True)
    origin: Mapped[str] = mapped_column(ForeignKey("airports.iata"))
    destination: Mapped[str] = mapped_column(ForeignKey("airports.iata"))
    # Decided by the admin: 'hub_spoke' or 'p2p'.
    kind: Mapped[str] = mapped_column(String(10))
    distance_km: Mapped[int]
    active: Mapped[bool] = mapped_column(default=True)
