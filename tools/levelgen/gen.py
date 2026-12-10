"""Level generator: builds a full working factory, then removes belts -> the player's pieces.
Every level is checked by the solver (par = minimum pieces). Output: HoardCore/Sources/HoardCore/Resources/levels.json

usage: python3 gen.py [count]
"""
import json, random, sys, os, heapq
from sim import Level, Sim, DX, DY, opp, left, right
from solver import Solver

W, H = 6, 9


def dims(n):
    """board grows with the game: small and readable first, big puzzles later"""
    if n <= 10: return 5, 7
    if n <= 40: return 6, 8
    if n <= 120: return 6, 9
    if n <= 300: return 7, 10
    return 7, 11

FURNACE = {"gold_nugget": "ingot_gold", "silver_ore": "ingot_silver", "iron_ore": "ingot_iron", "copper_ore": "ingot_copper"}
ANVIL = {"ingot_gold": ["coin_gold", "crown", "goblet", "bracelet", "key_gold"],
         "ingot_silver": ["coin_silver", "tiara"], "ingot_iron": ["nails", "sword", "shield"],
         "ingot_copper": ["gold_wire"]}
JEWEL = {"ruby_raw": "ruby", "sapphire_raw": "sapphire", "emerald_raw": "emerald", "amethyst_raw": "amethyst", "diamond_raw": "diamond"}
MIX = [(["ingot_gold", "ruby"], "ring"), (["ingot_gold", "ruby"], "necklace"), (["ingot_gold", "sapphire"], "amulet"),
       (["ingot_gold", "emerald"], "scepter"), (["ingot_silver", "diamond"], "wizard_ring")]
RAW = ["gold_nugget", "silver_ore", "copper_ore", "iron_ore"]


def tier(n):
    """mechanic introduced by level number (see concept doc)"""
    if n <= 10: return "raw"
    if n <= 30: return "furnace"
    if n <= 60: return "anvil"
    if n <= 90: return "splitter"
    if n <= 120: return "coal"
    if n <= 150: return "bridge"
    if n <= 200: return "lava"
    if n <= 250: return "breath"
    if n <= 300: return "mixer"
    # 301+: everything mixed, the boss levels are the hardest kinds
    mix = ["anvil", "splitter", "coal", "bridge", "lava", "breath", "mixer", "splitter", "bridge", "coal"]
    if n % 10 == 0: return ["mixer", "bridge", "splitter"][(n // 10) % 3]
    return mix[(n * 7) % len(mix)]


TIER_START = [1, 11, 31, 61, 91, 121, 151, 201, 251]


def difficulty(n):
    """saw-tooth: number of removed pieces. Grows all game long, dips after a new mechanic,
    every 5th level is hard, every 10th is a boss."""
    if n <= 20: base = 1 + (n - 1) // 5                 # 1..4
    elif n <= 100: base = 4 + (n - 21) // 20            # 4..7
    elif n <= 300: base = 7 + (n - 101) // 50           # 7..10
    else: base = 10 + min(2, (n - 301) // 100)          # 10..12
    start = max(t for t in TIER_START if t <= n)
    if n - start < 3 and n > 10:
        base = max(2, base - 3)     # a new mechanic is introduced gently
    if n % 10 == 0: base += 4 if n > 100 else 2         # boss
    elif n % 5 == 0: base += 2 if n > 100 else 1        # hard level
    return min(base, 16)


class Board:
    def __init__(self, rnd):
        self.r = rnd
        self.terrain = [["."] * W for _ in range(H)]
        self.stations = {}
        self.pieces = {}            # (x,y) -> [type, dir]

    def free(self, x, y):
        return 0 <= x < W and 0 <= y < H and self.terrain[y][x] == "." and (x, y) not in self.stations and (x, y) not in self.pieces

    def add_station(self, x, y, s):
        s["x"], s["y"] = x, y
        self.stations[(x, y)] = s
        return s

    def route(self, start_station, target_station, allow_bridge=False, wiggle=3.0):
        """belt path from the cell in front of start_station into target_station. Returns True if laid."""
        sx, sy = start_station["x"] + DX[start_station["dir"]], start_station["y"] + DY[start_station["dir"]]
        tx, ty = target_station["x"], target_station["y"]
        return self.route_from(sx, sy, start_station["dir"], tx, ty, allow_bridge, wiggle)

    def route_from(self, sx, sy, d0, tx, ty, allow_bridge=False, wiggle=3.0):
        if not self.free(sx, sy):
            return False
        cost = {(x, y): 1 + self.r.random() * wiggle for x in range(W) for y in range(H)}
        # dijkstra over (cell, incoming dir)
        start = (sx, sy, d0)
        dist = {start: 0}
        prev = {}
        pq = [(0, start)]
        goal = None
        while pq:
            c, (x, y, d) = heapq.heappop(pq)
            if dist.get((x, y, d)) != c:
                continue
            for nd in (d, left(d), right(d)):
                nx, ny = x + DX[nd], y + DY[nd]
                if (nx, ny) == (tx, ty):
                    goal = (x, y, d, nd)
                    break
                ok = self.free(nx, ny)
                bridge = False
                if not ok and allow_bridge and (nx, ny) in self.pieces:
                    t, pd = self.pieces[(nx, ny)]
                    # cross a straight belt at right angle, keep going straight
                    if t == "belt" and pd % 2 != nd % 2 and self.straight(nx, ny):
                        bx, by = nx + DX[nd], ny + DY[nd]
                        if self.free(bx, by) or (bx, by) == (tx, ty):
                            ok, bridge = True, True
                if not ok:
                    continue
                key = (nx, ny, nd)
                nc = c + cost[(nx, ny)] + (0.6 if nd != d else 0) + (4 if bridge else 0)
                if nc < dist.get(key, 1e9):
                    dist[key] = nc
                    prev[key] = (x, y, d)
                    heapq.heappush(pq, (nc, key))
            if goal:
                break
        if not goal:
            return False
        x, y, d, nd = goal
        path = [(x, y, nd)]
        cur = (x, y, d)
        while cur != start:
            p = prev[cur]
            path.append((p[0], p[1], cur[2]))
            cur = p
        path.reverse()
        # a path must not visit the same cell twice (except bridges, handled below)
        cells = [(a, b) for a, b, _ in path]
        if len(set(cells)) != len(cells):
            return False
        for x, y, od in path:
            if (x, y) in self.pieces:
                self.pieces[(x, y)] = ["bridge", self.pieces[(x, y)][1]]
            else:
                self.pieces[(x, y)] = ["belt", od]
        return True

    def straight(self, x, y):
        """belt at x,y continues straight (its predecessor is behind it)"""
        t, d = self.pieces[(x, y)]
        bx, by = x - DX[d], y - DY[d]
        if (bx, by) in self.pieces and self.pieces[(bx, by)][1] == d:
            return True
        s = self.stations.get((bx, by))
        return bool(s and s.get("dir") == d)


def make_level(n, seed):
    global W, H
    W, H = dims(n)
    r = random.Random(seed)
    T = tier(n)
    for attempt in range(400):
        b = Board(r)
        hx = r.randrange(W)
        hoard = b.add_station(hx, 0, {"kind": "hoard"})
        orders = {}
        ok = True
        def src(x, y, d, items, interval=2, delay=0):
            return b.add_station(x, y, {"kind": "source", "dir": d, "emit": items, "interval": interval, "delay": delay})
        k = 3 + n // 60 + (2 if n % 10 == 0 else 0)
        k = min(k, 9)
        sx = r.randrange(W)
        if T == "raw":
            item = RAW[min(n // 4, 3)] if n > 3 else "gold_nugget"
            s = src(sx, H - 1, 0, [item] * (k + 1))
            ok = b.route(s, hoard, wiggle=2 + n * 0.3)
            orders = {item: k}
        elif T in ("furnace", "anvil", "lava", "breath"):
            ore = r.choice(RAW if n > 15 else ["gold_nugget"])
            s = src(sx, H - 1, 0, [ore] * (k + 1))
            fx, fy = r.randrange(W), r.randrange(3, 6)
            fdir = r.randrange(4)
            f = b.add_station(fx, fy, {"kind": "furnace", "dir": fdir, "recipes": [{"in": ore, "out": FURNACE[ore]}], "time": 2})
            last, prod = f, FURNACE[ore]
            if T != "furnace" and (T == "anvil" or r.random() < 0.6):
                ax, ay = r.randrange(W), r.randrange(1, 4)
                if (ax, ay) in b.stations:
                    continue
                out = r.choice(ANVIL[prod])
                a = b.add_station(ax, ay, {"kind": "anvil", "dir": r.randrange(4), "recipes": [{"in": prod, "out": out}], "time": 2})
                ok = b.route(s, f) and b.route(f, a) and b.route(a, hoard)
                prod = out
            else:
                ok = b.route(s, f) and b.route(f, hoard)
            orders = {prod: k}
            if T == "lava":
                for _ in range(r.randrange(3, 7)):
                    x, y = r.randrange(W), r.randrange(1, H - 1)
                    if b.free(x, y):
                        b.terrain[y][x] = r.choice("~~#")
        elif T == "splitter":
            ore = r.choice(RAW)
            s = src(sx, H - 1, 0, [ore] * (2 * k))
            # splitter right in front of the source; its two outputs go to furnace->hoard and straight to hoard
            spx, spy = sx, H - 2
            sd = 0
            b.pieces[(spx, spy)] = ["splitter", sd]
            fx, fy = r.randrange(W), r.randrange(2, 6)
            f = b.add_station(fx, fy, {"kind": "furnace", "dir": r.randrange(4), "recipes": [{"in": ore, "out": FURNACE[ore]}], "time": 2})
            first, second = (f, hoard) if r.random() < 0.5 else (hoard, f)
            ok = b.route_from(spx + DX[left(sd)], spy + DY[left(sd)], left(sd), first["x"], first["y"], wiggle=3) \
                and b.route_from(spx + DX[right(sd)], spy + DY[right(sd)], right(sd), second["x"], second["y"], wiggle=3) \
                and b.route(f, hoard)
            orders = {ore: k, FURNACE[ore]: k}
        elif T == "coal":
            ore = r.choice(RAW)
            s = src(sx, H - 1, 0, [ore] * (k + 1))
            cx = r.choice([0, W - 1])
            cy = r.randrange(3, H - 1)
            if (cx, cy) in b.stations:
                continue
            c = src(cx, cy, 1 if cx == 0 else 3, ["coal"] * (k + 1), interval=2, delay=1)
            fx, fy = r.randrange(1, W - 1), r.randrange(2, 5)
            f = b.add_station(fx, fy, {"kind": "furnace", "dir": r.randrange(4), "fuel": "coal",
                                       "recipes": [{"in": ore, "out": FURNACE[ore]}], "time": 2})
            ok = b.route(s, f) and b.route(c, f) and b.route(f, hoard)
            orders = {FURNACE[ore]: k}
        elif T == "bridge":
            # two independent lines that must cross
            o1, o2 = r.sample(RAW, 2)
            s1 = src(0, r.randrange(2, H - 1), 1, [o1] * (k + 1))
            h2x = r.randrange(W)
            hy = H - 1
            s2 = src(r.randrange(1, W), 0 if False else H - 1, 0, [o2] * (k + 1))
            # second sink: a hoard on the right edge
            h2 = b.add_station(W - 1, r.randrange(1, H - 2), {"kind": "chest", "wants": [o1]})
            hoard["wants"] = [o2]
            if (s1["x"], s1["y"]) == (h2["x"], h2["y"]):
                continue
            ok = b.route(s1, h2, wiggle=1) and b.route(s2, hoard, allow_bridge=True, wiggle=2)
            if ok and not any(t == "bridge" for t, _ in b.pieces.values()):
                continue
            orders = {o1: k, o2: k}
        elif T == "mixer":
            ore = "gold_nugget"
            ins, out = r.choice(MIX)
            gem_raw = {v: k2 for k2, v in JEWEL.items()}[ins[1]]
            metal_ore = {v: k2 for k2, v in FURNACE.items()}[ins[0]]
            s = src(sx, H - 1, 0, [metal_ore] * (k + 1))
            gx = r.choice([0, W - 1])
            g = src(gx, r.randrange(3, H - 1), 1 if gx == 0 else 3, [gem_raw] * (k + 1), delay=1)
            f = b.add_station(r.randrange(W), r.randrange(4, 7), {"kind": "furnace", "dir": r.randrange(4),
                              "recipes": [{"in": metal_ore, "out": ins[0]}], "time": 2})
            j = b.add_station(r.randrange(W), r.randrange(3, 6), {"kind": "jeweler", "dir": r.randrange(4),
                              "recipes": [{"in": gem_raw, "out": ins[1]}], "time": 2})
            m = b.add_station(r.randrange(W), r.randrange(1, 3), {"kind": "mixer", "dir": r.randrange(4),
                              "recipes": [{"in": ins, "out": out}], "time": 3})
            if len({(st["x"], st["y"]) for st in (s, g, f, j, m, hoard)}) < 6:
                continue
            ok = b.route(s, f) and b.route(g, j) and b.route(f, m) and b.route(j, m) and b.route(m, hoard)
            orders = {out: k}
        if not ok:
            continue
        # decoration rocks off the path (more later)
        for _ in range(r.randrange(0, 2 + n // 50)):
            x, y = r.randrange(W), r.randrange(1, H - 1)
            if b.free(x, y):
                b.terrain[y][x] = "#"
        # full solution must work
        full = {(x, y): (t, d) for (x, y), (t, d) in b.pieces.items()}
        lvd = {"w": W, "h": H, "terrain": ["".join(row) for row in b.terrain], "fixed": [],
               "stations": list(b.stations.values()), "orders": orders, "inventory": {}}
        sim = Sim(Level(lvd), full).run()
        if not sim.won() or sim.noise:
            continue
        # remove pieces -> inventory
        gaps = difficulty(n)
        cells = list(full)
        # prefer turns and special pieces
        def weight(c):
            t, d = full[c]
            if t != "belt": return 6
            x, y = c
            bx, by = x - DX[d], y - DY[d]
            prevd = full.get((bx, by), (None, None))[1]
            return 3 if prevd is not None and prevd != d else 1
        removed = set()
        pool = cells[:]
        target = min(gaps, len(cells))
        # mostly contiguous runs: the player has to design a piece of the route, not just fill single holes
        while len(removed) < target:
            c = r.choices(pool, weights=[weight(p) for p in pool])[0]
            run_len = r.choice([1, 2, 3, 3, 4]) if n > 5 else 1
            while c in full and c not in removed and len(removed) < target and run_len > 0:
                removed.add(c)
                if c in pool: pool.remove(c)
                t, d = full[c]
                c = (c[0] + DX[d], c[1] + DY[d]) if t != "bridge" else None
                run_len -= 1
            if not pool:
                break
        if T in ("splitter", "bridge"):
            for c in cells:
                if full[c][0] != "belt" and r.random() < (0.5 if n % 30 < 15 else 1.0):
                    removed.add(c)
        inv = {}
        for c in removed:
            t = full[c][0]
            inv[t] = inv.get(t, 0) + 1
        spare = (1 if n % 5 == 0 else 0) + (1 if n > 60 else 0) + (1 if n > 200 and n % 3 == 0 else 0)
        if spare:
            inv["belt"] = inv.get("belt", 0) + spare
        fixed = [{"x": x, "y": y, "t": t, "dir": d} for (x, y), (t, d) in sorted(full.items()) if (x, y) not in removed]
        lvd["fixed"] = fixed
        lvd["inventory"] = inv
        if T == "breath":
            lvd["breath"] = sim.tick + 6 + max(0, 12 - n // 20)
        lv = Level(lvd)
        if Sim(lv, {}).run().won():
            continue
        par, sol, capped = Solver(lv, max_nodes=80000).solve()
        if par is None and not capped:
            continue
        if capped:
            # search too big: the removed pieces are a known solution, so par is at most that
            known = {c: full[c] for c in removed}
            if par is None or par > len(known):
                par, sol = len(known), known
        lvd["par"] = par
        lvd["solution"] = [{"x": x, "y": y, "t": t, "dir": d} for (x, y), (t, d) in sorted(sol.items())]
        lvd["id"] = n
        lvd["mechanic"] = T
        lvd["boss"] = n % 10 == 0
        return lvd
    raise RuntimeError(f"level {n}: no layout")


if __name__ == "__main__":
    count = int(sys.argv[1]) if len(sys.argv) > 1 else 150
    out = []
    for n in range(1, count + 1):
        lv = make_level(n, seed=1000 + n * 7919)
        out.append(lv)
        print(n, lv["mechanic"], "par", lv["par"], "inv", lv["inventory"], "orders", lv["orders"], flush=True)
    dst = os.path.join(os.path.dirname(__file__), "../../HoardCore/Sources/HoardCore/Resources/levels.json")
    os.makedirs(os.path.dirname(dst), exist_ok=True)
    json.dump(out, open(dst, "w"), separators=(",", ":"))
