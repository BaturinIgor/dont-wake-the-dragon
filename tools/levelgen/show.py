import json,sys
A="^>v<"
L=json.load(open('../../HoardCore/Sources/HoardCore/Resources/levels.json'))
for n in map(int,sys.argv[1:]):
    lv=L[n-1]; g=[list(r) for r in lv['terrain']]
    for p in lv['fixed']: g[p['y']][p['x']]={'belt':A[p['dir']],'splitter':'Y','bridge':'+'}[p['t']]
    for s in lv['stations']: g[s['y']][s['x']]={'source':'S','hoard':'H','chest':'C','furnace':'F','anvil':'A','jeweler':'J','mixer':'M','portal':'P'}[s['kind']]
    sol={(p['x'],p['y']):p for p in lv['solution']}
    print(n,lv['mechanic'],'orders',lv['orders'],'inv',lv['inventory'],'par',lv['par'],'breath',lv.get('breath'))
    for y,row in enumerate(g):
        print(' '.join(row),'   ',' '.join((A[sol[(x,y)]['dir']].lower() if (x,y) in sol and sol[(x,y)]['t']=='belt' else ('y' if (x,y) in sol and sol[(x,y)]['t']=='splitter' else ('b' if (x,y) in sol else c))) for x,c in enumerate(row)))
    print()
