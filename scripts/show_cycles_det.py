#!/usr/bin/env python3
import sys, collections

def read_edges(stream):
    adj = collections.defaultdict(list)
    nodes = set()
    for line in stream:
        line = line.strip()
        if not line or line.startswith("#"):
            continue
        a, b = line.split("\t", 1)
        nodes.update((a, b))
        adj[a].append(b)
        if b not in adj:
            adj[b] = []  # ensure key exists
    # dedupe + sort for determinism
    for k, v in adj.items():
        adj[k] = sorted(set(v))
    return sorted(nodes), adj

def tarjan_scc(nodes, adj):
    sys.setrecursionlimit(10**7)
    index = 0
    stack = []
    onstack = set()
    idx = {}
    low = {}
    sccs = []

    def dfs(v):
        nonlocal index
        idx[v] = low[v] = index; index += 1
        stack.append(v); onstack.add(v)
        for w in adj[v]:
            if w not in idx:
                dfs(w)
                low[v] = min(low[v], low[w])
            elif w in onstack:
                low[v] = min(low[v], idx[w])
        if low[v] == idx[v]:
            comp = []
            while True:
                w = stack.pop(); onstack.remove(w); comp.append(w)
                if w == v: break
            sccs.append(sorted(comp))
    for v in nodes:
        if v not in idx:
            dfs(v)
    return sccs

def find_explicit_cycle(comp, adj):
    comp_set = set(comp)
    visited = set()
    stack = []
    onpath = set()

    def dfs(u):
        visited.add(u); stack.append(u); onpath.add(u)
        for w in adj[u]:
            if w not in comp_set:
                continue
            if w in onpath:
                i = stack.index(w)
                return stack[i:] + [w]  # explicit cycle path
            if w not in visited:
                cyc = dfs(w)
                if cyc:
                    return cyc
        stack.pop(); onpath.remove(u)
        return None

    for v in comp:            # deterministic: comp is sorted
        if v not in visited:
            cyc = dfs(v)
            if cyc:
                return cyc
    return None

def main():
    if len(sys.argv) > 1 and sys.argv[1] != "-":
        with open(sys.argv[1], "r", encoding="utf-8") as f:
            nodes, adj = read_edges(f)
    else:
        nodes, adj = read_edges(sys.stdin)

    sccs = tarjan_scc(nodes, adj)
    found = False
    for comp in sccs:
        self_loop = any(u in adj[u] for u in comp)
        if len(comp) > 1 or self_loop:
            found = True
            cycle = find_explicit_cycle(comp, adj)
            if cycle:
                print("CYCLE:", " -> ".join(cycle))
            else:
                # Fallback: print the component members if no explicit path found (should be rare)
                print("CYCLE (component):", ", ".join(comp))
    if not found:
        print("No cycles.")

if __name__ == "__main__":
    main()
