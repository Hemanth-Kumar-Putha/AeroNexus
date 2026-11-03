"""The plug-in boundary. Your platform only ever sees CanonicalEvent.

Real airline  -> writes an adapter that maps its DCS/crew/fuel messages.
Simulator     -> is just another adapter. Swap one for the other, nothing else changes.
"""
from abc import ABC, abstractmethod
from dataclasses import dataclass, field
from datetime import datetime
from typing import Iterator


@dataclass
class CanonicalEvent:
    airline: str            # "SK"
    type: str               # PassengerBoarded, FuelingCompleted, FlightDeparted...
    flight: str | None      # "SK101"
    payload: dict = field(default_factory=dict)
    ts: datetime = field(default_factory=datetime.utcnow)
    source: str = "sim"     # "sim" | "dcs" | "flightaware" ...  (real vs simulated)
    id: str = ""            # idempotency key from the source


class SourceAdapter(ABC):
    @abstractmethod
    def events(self) -> Iterator[CanonicalEvent]: ...
