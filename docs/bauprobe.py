"""Papiervergleich für Handvoll. Python 3, keine Zusatzpakete."""
from functools import lru_cache
from itertools import combinations, product
from pathlib import Path
import json

C = dict(H=(2,2), K=(2,1), T=(1,2), F=(3,0), I=(3,1),
         B=(4,4), U=(1,1), O=(1,1))
modes = ("-", "W", "K", "G", "WK", "WG", "KG")
def solve(board, mode, size, actions, return_worker):
    wolves, work, goal, need = board

    @lru_cache(None)
    def visit(hand, turns, w, f, g, food, double, ready, master):
        if not w and not g and food>=need:
            return ()
        if not hand or (not turns and not (w and "U" in hand)):
            return None
        if food + f + (4 if w else 0)<need:
            return None
        for c in hand:
            k,a = C[c]
            for j,r in enumerate((w,f,g)):
                free = j==0 and c=="U"
                if not r or (not turns and not free):
                    continue
                value = (k,a,max(k,a))[j]*(1+double)
                if c=="F" and j==0 and w<wolves:
                    value *= 2
                t = turns - (not free)
                s = food
                left = [w,f,g]
                left[j] = max(0,r-value)
                if not left[j]:
                    t += c=="O"
                    if j==0:
                        s += 4 if c=="I" else 1
                        if "G" in mode:
                            left[2] = max(0,g-(value-r))
                    if j==1 and "K" in mode:
                        t += 1
                if j==1:
                    s += min(f,value)
                for use in ((False,True) if master and ready else (False,)):
                    back = return_worker and j==1 and not left[1] and "K" in mode
                    tail = visit("" if c=="B" else (hand if back else hand.replace(c,"")),t,*left,s,
                                 c=="H" or use,ready or j==1,master and not use)
                    if tail is not None:
                        return (c+"WAG"[j]+("+" if use else ""),)+tail
        return None

    wins = {}
    for h in combinations(sorted(C),size):
        for extra in sorted(set(C)-set(h)):
            hand = "".join(h)
            if "W" in mode and "H" in hand:
                hand = "".join(sorted(hand.replace("H",extra)))
            seq = visit(hand,actions,wolves,work,goal,0,False,False,"W" in mode)
            if seq is not None:
                wins[("".join(h),extra)] = seq
    visit.cache_clear()
    return wins

def logs():
    for time in ("15-38-15","16-25-44","19-43-54"):
        path = Path(__file__).resolve().parents[1]/"proben"/f"lauf_2026-12-15T{time}.jsonl"
        events = [json.loads(l) for l in path.read_text(encoding="utf-8").splitlines() if l]
        moves = [x for x in events if x["art"]=="zug"]
        made = [x for x in moves if x["auf"]=="schmiede"]
        uses = [x for x in moves if x["werkstatt"]]
        early = [x for x in uses if not any(y["davor"]["tag"]==x["davor"]["tag"]
                 and y["t"]<x["t"] and y["auf"] in ("acker","fischgrund","jagd","schmiede")
                 for y in moves)]
        print(time,len(made),[x["davor"]["tag"] for x in made if not x["nachher"]],
              len(uses),sum(x["werkstatt"] for x in uses),len(early))

def compare(size, actions, return_worker=False):
    print('Hand, Handlungen',size,actions)
    counts = dict.fromkeys(modes,0)
    pairs = dict.fromkeys(modes[4:],0)
    unique = dict.fromkeys(modes[1:4],0)
    for board in product((5,8),(4,6),(3,5),(5,7)):
        wins = {m:solve(board,m,size,actions,return_worker) for m in modes}
        print(board,*[len(wins[m]) for m in modes])
        for m in modes:
            counts[m] += len(wins[m])
        for m in unique:
            unique[m] += len(set(wins[m])-set(wins["-"])-set().union(
                *(set(wins[n]) for n in unique if n!=m)))
        for m in pairs:
            new = set(wins[m])-set(wins[m[0]])-set(wins[m[1]])-set(wins["-"])
            pairs[m] += len(new)
            if new and board[0]==8:
                h = min(new)
                print("Paar",m,h,wins[m][h])
    print(counts,unique,pairs)

if __name__=="__main__":
    logs()
    for size,actions in [(5,4),(6,4),(6,5),(7,6)]:
        compare(size,actions)
    print("Mit Rückkehr")
    for size,actions in [(5,4),(6,5)]:
        compare(size,actions,True)
