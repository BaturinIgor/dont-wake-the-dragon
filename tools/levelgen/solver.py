"""Finds the minimum number of pieces that solves a level with zero noise (par).
Lazy search: pieces are only tried where an item actually arrives."""
from sim import Sim, left, right

class Solver:
    def __init__(self, lv, max_nodes=60000):
        self.lv = lv
        self.max_nodes = max_nodes
        self.nodes = 0
        self.best = None
        self.best_pl = None

    def solve(self):
        inv = dict(self.lv.inventory)
        self.dfs({}, {}, frozenset(), inv)
        return self.best, self.best_pl, self.nodes >= self.max_nodes

    def dfs(self, pl, entry, merge_ok, inv):
        if self.nodes >= self.max_nodes:
            return
        self.nodes += 1
        n = len(pl)
        if self.best is not None and n >= self.best:
            return
        sim = Sim(self.lv, pl, lazy=True, entry=entry, merge_ok=merge_ok).run()
        if sim.event is None:
            if sim.won() and sim.noise == 0:
                self.best, self.best_pl = n, dict(pl)
            return
        kind, x, y, d = sim.event
        if kind == "empty":
            if self.best is not None and n + 1 >= self.best:
                return
            opts = []
            if inv.get("belt", 0) > 0:
                opts += [("belt", d), ("belt", left(d)), ("belt", right(d))]
            if inv.get("splitter", 0) > 0:
                opts.append(("splitter", d))
            if inv.get("bridge", 0) > 0:
                opts.append(("bridge", d))
            for t, od in opts:
                pl2 = dict(pl); pl2[(x, y)] = (t, od)
                en2 = dict(entry); en2[(x, y)] = d
                inv2 = dict(inv); inv2[t] -= 1
                self.dfs(pl2, en2, merge_ok, inv2)
        else:  # "side": a second flow hits a placed piece
            self.dfs(pl, entry, merge_ok | {(x, y)}, inv)
            t, od = pl[(x, y)]
            if t == "belt" and od == entry[(x, y)] and inv.get("bridge", 0) > 0:
                pl2 = dict(pl); pl2[(x, y)] = ("bridge", od)
                inv2 = dict(inv); inv2["bridge"] -= 1; inv2["belt"] = inv2.get("belt", 0) + 1
                self.dfs(pl2, entry, merge_ok | {(x, y)}, inv2)
