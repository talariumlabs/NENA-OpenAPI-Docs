import sys,collections

edges=collections.defaultdict(set)

for line in sys.stdin:
    a,b=line.strip().split('\t')
    edges[a].add(b); edges[b]  # ensure node exists

sys.setrecursionlimit(10**8)

idx,stack,on,ids,low,scc=0,[],set(),{}, {},[]

def dfs(v):
    global idx
    ids[v]=low[v]=idx; idx+=1
    stack.append(v); on.add(v)
    for w in edges[v]:
        if w not in ids: dfs(w); low[v]=min(low[v],low[w])
        elif w in on:   low[v]=min(low[v],ids[w])
    if low[v]==ids[v]:
        comp=[]
        while True:
            w=stack.pop(); on.remove(w); comp.append(w)
            if w==v: break
        if len(comp)>1 or v in edges[v]:
            scc.append(comp)

for v in list(edges):
    if v not in ids: dfs(v)

for comp in scc:
    print("CYCLE:", " -> ".join(comp))
