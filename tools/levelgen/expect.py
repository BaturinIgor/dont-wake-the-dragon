"""Writes HoardCore/Tests/HoardCoreTests/Resources/expect.json: what the reference sim says for every level.
The Swift tests must reproduce it exactly (same rules on both sides)."""
import json, os
from sim import Level, Sim
from solver import Solver
here = os.path.dirname(os.path.abspath(__file__))
L = json.load(open(os.path.join(here, "../../HoardCore/Sources/HoardCore/Resources/levels.json")))
out = []
for i, d in enumerate(L):
    lv = Level(d)
    sol = {(p["x"], p["y"]): (p["t"], p["dir"]) for p in d["solution"]}
    a = Sim(lv, sol).run()
    b = Sim(lv, {}).run()
    e = {"id": d["id"], "solved": {"won": a.won(), "tick": a.tick, "noise": a.noise, "delivered": a.delivered,
                                   "events": len(a.log)},
         "empty": {"won": b.won(), "tick": b.tick, "noise": b.noise, "delivered": b.delivered}}
    if i < 40:   # the Swift solver re-checks par on the first 40 levels (CI time)
        e["par"] = Solver(lv).solve()[0]
    out.append(e)
dst = os.path.join(here, "../../HoardCore/Tests/HoardCoreTests/Resources/expect.json")
json.dump(out, open(dst, "w"), separators=(",", ":"))
print(len(out), "levels")
