"""Reference rules of «Don't Wake the Dragon!» (Python).

This file is the specification. HoardCore/Sources/HoardCore/Simulation.swift is a line-by-line port;
the Swift tests replay the levels produced here and must get the same results.

Grid: x right, y down. Dirs: 0 up, 1 right, 2 down, 3 left.
One tick = every item moves one cell.
"""
from __future__ import annotations
import json

DX = [0, 1, 0, -1]
DY = [-1, 0, 1, 0]
def opp(d): return (d + 2) % 4
def left(d): return (d + 3) % 4
def right(d): return (d + 1) % 4

JAM_LIMIT = 6        # an item that cannot move for this many ticks falls off -> noise
WAKE_LIMIT = 3       # noise points that wake the dragon (level lost)
MAX_TICKS = 600

# ---- outcome codes of an item trying to enter a cell
MOVE, ABSORB, BLOCK, SPILL, BRANCH = range(5)


class Level:
    def __init__(self, d: dict):
        self.d = d
        self.w, self.h = d["w"], d["h"]
        # terrain: list of strings, '.' floor, '#' rock, '~' lava
        self.terrain = d["terrain"]
        # fixed pieces: {"x","y","t": belt|splitter|bridge, "dir"}
        self.fixed = {(p["x"], p["y"]): (p["t"], p.get("dir", 0)) for p in d.get("fixed", [])}
        self.stations = {(s["x"], s["y"]): s for s in d["stations"]}
        self.orders = d["orders"]            # {item: count}
        self.inventory = d["inventory"]      # {belt: n, splitter: n, bridge: n}
        self.breath = d.get("breath")        # optional tick limit (orders must be done by then)

    def terrain_at(self, x, y):
        return self.terrain[y][x]

    def placeable(self, x, y):
        return (0 <= x < self.w and 0 <= y < self.h and self.terrain_at(x, y) == '.'
                and (x, y) not in self.fixed and (x, y) not in self.stations)


class StationState:
    def __init__(self, s):
        self.s = s
        self.kind = s["kind"]
        self.dir = s.get("dir", 0)
        self.queue = list(s.get("emit", []))  # source only
        self.interval = s.get("interval", 2)
        self.next_emit = s.get("delay", 0)
        self.busy = None        # (out_item, ticks_left) while processing
        self.out = None         # finished product waiting to leave
        self.buf = {}           # mixer ingredients / furnace fuel
        self.recipes = {tuple(r["in"]) if isinstance(r["in"], list) else (r["in"],): r["out"] for r in s.get("recipes", [])}
        self.time = s.get("time", 2)
        self.fuel_item = s.get("fuel")
        self.fuel = 0

    # can this station EVER take the item?
    def takes(self, item):
        if self.kind in ("hoard", "chest", "portal"):
            return True
        if self.kind == "source":
            return False
        if self.fuel_item and item == self.fuel_item:
            return True
        return any(item in ins for ins in self.recipes)

    # can it take it NOW?
    def room_for(self, item):
        if self.kind in ("hoard", "chest", "portal"):
            return True
        if self.fuel_item and item == self.fuel_item:
            return self.fuel < 3
        if self.busy or self.out:
            return False
        if self.kind == "mixer":
            return self.buf.get(item, 0) == 0
        return True

    def accept(self, item):
        if self.fuel_item and item == self.fuel_item:
            self.fuel += 1
            return
        if self.kind == "mixer":
            self.buf[item] = 1
            for ins, out in self.recipes.items():
                if all(self.buf.get(i, 0) for i in ins):
                    for i in ins:
                        self.buf[i] = 0
                    self.busy = [out, self.time]
            return
        for ins, out in self.recipes.items():
            if item in ins:
                self.busy = [out, self.time]
                return

    def step(self):
        if self.busy:
            if self.fuel_item and self.fuel == 0:
                return  # furnace waits for coal
            self.busy[1] -= 1
            if self.busy[1] <= 0:
                if self.fuel_item:
                    self.fuel -= 1
                self.out = self.busy[0]
                self.busy = None


class Sim:
    """Deterministic simulation. placements: {(x,y): (type, dir)}.
    lazy=True: instead of spilling onto an empty placeable cell, stop and report a branch event (solver)."""

    def __init__(self, lv: Level, placements: dict, lazy=False, entry=None, merge_ok=frozenset()):
        self.lv = lv
        self.pl = placements
        self.lazy = lazy
        self.entry = entry or {}      # solver: placed belt -> dir of the flow it was placed for
        self.merge_ok = merge_ok      # solver: cells where a second flow may merge into that belt
        self.items = []         # dicts: id,item,x,y,d(travel dir),jam
        self.next_id = 0
        self.st = {pos: StationState(s) for pos, s in lv.stations.items()}
        self.delivered = {}
        self.noise = 0
        self.tick = 0
        self.event = None       # branch event for the solver
        self.log = []           # (tick, kind, x, y, item) for UI/tests
        self.split_state = {}   # splitter pos -> next side (0 left, 1 right)

    def piece(self, x, y):
        if (x, y) in self.lv.fixed:
            return self.lv.fixed[(x, y)]
        return self.pl.get((x, y))

    # where does an item standing on (x,y) with travel dir d want to go next
    def exit_dir(self, x, y, d):
        p = self.piece(x, y)
        t, pd = p
        if t == "belt":
            return pd
        if t == "bridge":
            return d
        if t == "splitter":
            side = self.split_state.get((x, y), 0)
            return left(pd) if side == 0 else right(pd)
        raise ValueError(t)

    def slot(self, x, y, d):
        """occupancy key: bridges hold one item per axis"""
        p = self.piece(x, y)
        if p and p[0] == "bridge":
            return (x, y, d % 2)
        return (x, y, 0)

    def try_enter(self, x, y, d, item):
        """item travelling in dir d tries to enter cell (x,y). Returns outcome."""
        lv = self.lv
        if not (0 <= x < lv.w and 0 <= y < lv.h):
            return SPILL
        if (x, y) in self.st:
            s = self.st[(x, y)]
            if not s.takes(item):
                return SPILL           # wrong item thrown at a station
            return ABSORB if s.room_for(item) else BLOCK
        ter = lv.terrain_at(x, y)
        if ter != '.':
            return SPILL
        p = self.piece(x, y)
        if p is None:
            return BRANCH if (self.lazy and lv.placeable(x, y)) else SPILL
        t, pd = p
        if t == "belt" and pd == opp(d):
            return BLOCK               # head-on
        if t == "splitter" and pd != d:
            return BLOCK               # splitters only take items from behind
        return MOVE

    def add_noise(self, kind, x, y, item):
        self.noise += 1
        self.log.append((self.tick, kind, x, y, item))

    def deliver(self, s, x, y, item):
        if s.kind in ("hoard", "chest"):
            wants = s.s.get("wants") or list(self.lv.orders)
            if item in wants and item in self.lv.orders:
                self.delivered[item] = self.delivered.get(item, 0) + 1
                self.log.append((self.tick, "deliver", x, y, item))
            else:
                self.add_noise("junk", x, y, item)
        elif s.kind == "portal":
            self.log.append((self.tick, "portal", x, y, item))
        else:
            s.accept(item)

    def orders_done(self):
        return all(self.delivered.get(k, 0) >= v for k, v in self.lv.orders.items())

    def finished(self):
        if self.orders_done() or self.noise >= WAKE_LIMIT or self.event:
            return True
        if self.tick >= MAX_TICKS:
            return True
        if self.lv.breath and self.tick >= self.lv.breath:
            return True
        busy = any(s.queue or s.busy or s.out for s in self.st.values())
        return not self.items and not busy

    def won(self):
        return self.orders_done() and self.noise < WAKE_LIMIT and (not self.lv.breath or self.tick <= self.lv.breath)

    # ---------------------------------------------------------------- one tick
    def step(self):
        self.tick += 1
        for s in self.st.values():
            s.step()
        # 1) items on belts move (oldest first, repeated so chains move together)
        occ = {self.slot(it["x"], it["y"], it["d"]): it for it in self.items}
        moved = set()
        gone = set()
        changed = True
        while changed and not self.event:
            changed = False
            for it in sorted(self.items, key=lambda i: i["id"]):
                if it["id"] in moved or it["id"] in gone:
                    continue
                x, y = it["x"], it["y"]
                nd = self.exit_dir(x, y, it["d"])
                tx, ty = x + DX[nd], y + DY[nd]
                r = self.try_enter(tx, ty, nd, it["item"])
                if r == BRANCH:
                    self.event = ("empty", tx, ty, nd)
                    return
                if r == BLOCK:
                    continue
                if r == MOVE:
                    key = self.slot_for_enter(tx, ty, nd)
                    if key in occ:
                        continue
                    if self.lazy and (tx, ty) in self.entry and self.entry[(tx, ty)] != nd \
                            and (tx, ty) not in self.merge_ok:
                        # a second flow hits a placed belt from the side: solver may turn it into a bridge
                        self.event = ("side", tx, ty, nd)
                        return
                    del occ[self.slot(x, y, it["d"])]
                    self.after_leave(x, y)
                    it["x"], it["y"], it["d"], it["jam"] = tx, ty, nd, 0
                    occ[key] = it
                    moved.add(it["id"])
                    changed = True
                    continue
                # leaves the board area
                del occ[self.slot(x, y, it["d"])]
                self.after_leave(x, y)
                gone.add(it["id"])
                changed = True
                if r == ABSORB:
                    self.deliver(self.st[(tx, ty)], tx, ty, it["item"])
                else:
                    kind = "burn" if (0 <= tx < self.lv.w and 0 <= ty < self.lv.h and self.lv.terrain_at(tx, ty) == '~') else "spill"
                    self.add_noise(kind, tx, ty, it["item"])
        self.items = [i for i in self.items if i["id"] not in gone]
        # 2) jammed items
        for it in self.items:
            if it["id"] not in moved:
                it["jam"] += 1
        stuck = [i for i in self.items if i["jam"] >= JAM_LIMIT]
        for it in stuck:
            self.add_noise("jam", it["x"], it["y"], it["item"])
        self.items = [i for i in self.items if i["jam"] < JAM_LIMIT]
        occ = {self.slot(it["x"], it["y"], it["d"]): it for it in self.items}
        # 3) stations output (sources emit), in reading order
        for (x, y) in sorted(self.st, key=lambda p: (p[1], p[0])):
            s = self.st[(x, y)]
            if s.kind == "source" and s.queue and self.tick >= s.next_emit and not s.out:
                s.out = s.queue.pop(0)
                s.next_emit = self.tick + s.interval
            if not s.out:
                continue
            d = s.dir
            tx, ty = x + DX[d], y + DY[d]
            r = self.try_enter(tx, ty, d, s.out)
            if r == BRANCH:
                self.event = ("empty", tx, ty, d)
                return
            if r == BLOCK:
                continue
            if r == MOVE:
                key = self.slot_for_enter(tx, ty, d)
                if key in occ:
                    continue
                if self.lazy and (tx, ty) in self.entry and self.entry[(tx, ty)] != d \
                        and (tx, ty) not in self.merge_ok:
                    self.event = ("side", tx, ty, d)
                    return
                it = {"id": self.next_id, "item": s.out, "x": tx, "y": ty, "d": d, "jam": 0}
                self.next_id += 1
                self.items.append(it)
                occ[key] = it
            elif r == ABSORB:
                self.deliver(self.st[(tx, ty)], tx, ty, s.out)
            else:
                self.add_noise("spill", tx, ty, s.out)
            self.log.append((self.tick, "emit", x, y, s.out))
            s.out = None

    def slot_for_enter(self, x, y, d):
        p = self.piece(x, y)
        if p and p[0] == "bridge":
            return (x, y, d % 2)
        return (x, y, 0)

    def after_leave(self, x, y):
        p = self.piece(x, y)
        if p and p[0] == "splitter":
            self.split_state[(x, y)] = 1 - self.split_state.get((x, y), 0)

    def run(self):
        while not self.finished():
            self.step()
        return self


def load(path):
    return Level(json.load(open(path)))
