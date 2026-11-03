from datetime import datetime
from typing import Literal
from pydantic import BaseModel, ConfigDict, Field

Role = Literal["hub", "spoke"]
Kind = Literal["hub_spoke", "p2p"]


class AirportOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)
    iata: str
    icao: str
    name: str
    city: str
    country: str
    lat: float
    lon: float
    role: Role


class RouteOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)
    id: int
    origin: str
    destination: str
    kind: Kind
    distance_km: int


class AirlineOut(BaseModel):
    code: str
    name: str


class NetworkOut(BaseModel):
    airline: AirlineOut
    source: Literal["simulated", "live"]
    generated_at: datetime
    airports: list[AirportOut]
    routes: list[RouteOut]


class AirportIn(BaseModel):
    iata: str = Field(min_length=3, max_length=3)
    icao: str = Field(min_length=4, max_length=4)
    name: str
    city: str
    country: str = "IN"
    lat: float = Field(ge=-90, le=90)
    lon: float = Field(ge=-180, le=180)
    role: Role = "spoke"


class AirportPatch(BaseModel):
    role: Role | None = None
    active: bool | None = None


class RouteIn(BaseModel):
    origin: str = Field(min_length=3, max_length=3)
    destination: str = Field(min_length=3, max_length=3)
    kind: Kind
