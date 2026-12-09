from sim import Level, Sim
from solver import Solver
d={"w":5,"h":6,"terrain":["....."]*6,
 "fixed":[{"x":2,"y":4,"t":"belt","dir":0},{"x":2,"y":1,"t":"belt","dir":0}],
 "stations":[{"x":2,"y":5,"kind":"source","dir":0,"emit":["gold_nugget"]*3},
             {"x":2,"y":0,"kind":"hoard"}],
 "orders":{"gold_nugget":3},"inventory":{"belt":3}}
lv=Level(d)
print(Sim(lv,{}).run().__dict__['noise'])
s=Sim(lv,{(2,3):("belt",0),(2,2):("belt",0)}).run(); print(s.won(),s.tick,s.noise,s.delivered)
print(Solver(lv).solve())
# with furnace in between at (2,2) needing turn
d2=dict(d); d2["stations"]=d["stations"]+[{"x":2,"y":2,"kind":"furnace","dir":0,"recipes":[{"in":"gold_nugget","out":"ingot_gold"}],"time":2}]
d2["orders"]={"ingot_gold":3}
lv2=Level(d2); print(Solver(lv2).solve())
