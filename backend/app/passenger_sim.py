"""Passenger funnel for ONE flight, driven by time-to-departure.

Deterministic for a given seed, so a scenario can be replayed.
Each step emits an event dict that the event bus / DB writer consumes.
"""
import random

# Outcome probabilities for a booked passenger (tune per route/airline).
P = dict(cancel_before=0.04, no_show=0.06, miss_connection=0.03,
         wants_reroute=0.02, late_arrival=0.04)


def simulate_funnel(flight_no, pax_ids, seed=1):
    rnd = random.Random(f"{flight_no}-{seed}")
    events = []
    for pid in pax_ids:
        r = rnd.random()
        acc = 0.0
        outcome = "boards"
        for k in ("cancel_before", "no_show", "miss_connection",
                  "wants_reroute", "late_arrival"):
            acc += P[k]
            if r < acc:
                outcome = k
                break
        # minutes before departure when this pax reaches each step
        events.append({"pax": pid, "flight": flight_no, "outcome": outcome,
                       "checkin_t_minus": rnd.randint(45, 1440),
                       "gate_t_minus": rnd.randint(15, 40)})
    return events


def counts(events):
    out = {}
    for e in events:
        out[e["outcome"]] = out.get(e["outcome"], 0) + 1
    return out


if __name__ == "__main__":
    ev = simulate_funnel("SK101", [f"PAX-{i}" for i in range(180)])
    print(counts(ev))
