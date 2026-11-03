"""Route network: hub-and-spoke + point-to-point, and itinerary search.

Pure Python, no framework, so it is easy to test and reuse in the simulator.
Run:  python network.py
"""
from dataclasses import dataclass
from datetime import datetime, timedelta
import heapq

HUBS = {"HYD", "DEL"}
# (origin, destination, kind). Both directions are added below.
ROUTES = [
    ("HYD", "DEL", "hub"), ("HYD", "BOM", "hub"), ("HYD", "BLR", "hub"),
    ("HYD", "MAA", "hub"), ("HYD", "CCU", "hub"), ("HYD", "GOI", "hub"),
    ("DEL", "AMD", "hub"), ("DEL", "BOM", "hub"), ("DEL", "CCU", "hub"),
    ("DEL", "PNQ", "hub"),
    ("BOM", "BLR", "p2p"), ("MAA", "COK", "p2p"), ("AMD", "BOM", "p2p"),
]
MIN_CONNECT = timedelta(minutes=60)   # minimum connection time (domestic)
MAX_CONNECT = timedelta(hours=6)


@dataclass(frozen=True)
class Flight:
    number: str
    origin: str
    dest: str
    dep: datetime
    arr: datetime


def route_graph():
    g = {}
    for a, b, kind in ROUTES:
        g.setdefault(a, {})[b] = kind
        g.setdefault(b, {})[a] = kind
    return g


def itineraries(flights, origin, dest, after, max_stops=1):
    """All valid itineraries origin->dest departing after `after`.

    Direct flights, plus connections where the layover is between
    MIN_CONNECT and MAX_CONNECT. Sorted by arrival time. This is what the
    rebooking engine calls when a flight is cancelled or a connection missed.
    """
    out = [[f] for f in flights
           if f.origin == origin and f.dest == dest and f.dep >= after]
    if max_stops >= 1:
        for f1 in flights:
            if f1.origin != origin or f1.dep < after or f1.dest == dest:
                continue
            for f2 in flights:
                if f2.origin == f1.dest and f2.dest == dest:
                    gap = f2.dep - f1.arr
                    if MIN_CONNECT <= gap <= MAX_CONNECT:
                        out.append([f1, f2])
    return sorted(out, key=lambda it: it[-1].arr)


def shortest_path_km(dist_km, src, dst):
    """Dijkstra over the route graph (dist_km[(a,b)] = distance)."""
    g = route_graph()
    best, pq = {src: 0.0}, [(0.0, src)]
    while pq:
        d, u = heapq.heappop(pq)
        if u == dst:
            return d
        if d > best.get(u, 1e18):
            continue
        for v in g.get(u, {}):
            nd = d + dist_km.get((u, v), dist_km.get((v, u), 1e9))
            if nd < best.get(v, 1e18):
                best[v] = nd
                heapq.heappush(pq, (nd, v))
    return None


if __name__ == "__main__":
    t = datetime(2026, 11, 1, 6, 0)
    fl = [
        Flight("SK101", "BLR", "HYD", t, t + timedelta(hours=1, minutes=20)),
        Flight("SK102", "HYD", "DEL", t + timedelta(hours=3), t + timedelta(hours=5, minutes=5)),
        Flight("SK103", "HYD", "DEL", t + timedelta(hours=9), t + timedelta(hours=11, minutes=5)),
    ]
    for it in itineraries(fl, "BLR", "DEL", t):
        print(" -> ".join(f.number for f in it), "arrives", it[-1].arr.time())
