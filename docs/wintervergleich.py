from functools import lru_cache
from itertools import combinations
# H Hedda, F Falk, U Kuno, B Bolko, I Ilse, K Knecht, T Tagelöhnerin,
# O Ottilie, A Ansgar, R Runa. Keine Morgenwirkung nach Tag 24.
C = dict(H=(2,2), F=(3,0), U=(1,1), B=(4,4), I=(3,1),
         K=(2,1), T=(1,2), O=(1,1), A=(1,3), R=(2,1))

def compare(boss, need, carry):
    @lru_cache(None)
    def visit(hand, turns, hp, hunt, food, doubled):
        # Beste zusätzliche Wegstrecke bei besiegtem Heer und gedecktem Bedarf.
        best = 0 if not hp and food >= need else -1000
        if not hand or (turns <= 0 and not (hp and "U" in hand)):
            return best
        for c in hand:
            k, a = C[c]
            rest = hand.replace(c, "")
            for target in ("Heer", "Jagd", "Pass"):
                free = target == "Heer" and c == "U"
                if not turns and not free:
                    continue
                h, j, f, progress, done = hp, hunt, food, 0, False
                if target == "Heer":
                    if not hp:
                        continue
                    v = k * (1 + doubled) * (2 if c == "F" and hp < boss else 1)
                    h = max(0, hp-v)
                    done = not h
                    if done and c == "I":
                        f += 3
                    if carry == "Durchbruch":
                        progress = max(0, v-hp)
                elif target == "Jagd":
                    if not hunt:
                        continue
                    gain = min(hunt,a*(1+doubled))
                    j -= gain
                    f += gain
                    done = not j
                    if done and carry == "Proviant":
                        progress = 4
                else:
                    progress = a*(1+doubled)
                left = turns - (not free) + (done and c == "O")
                more = visit("" if c == "B" else rest, left, h, j, min(f,need), c=="H")
                if more >= 0:
                    best = max(best, progress+more)
        return best
    result = {''.join(s): visit(''.join(s),6,boss,6,0,False)
              for s in combinations(sorted(C),7)}
    visit.cache_clear()
    return result

if __name__ == "__main__":
    for hp in (6,12,18):
        for need in (0,4):
            old, battle, supply = [compare(hp,need,mode) for mode in
                                   ("Arbeit","Durchbruch","Proviant")]
            assert all(min(battle[h],supply[h])>=old[h] for h in old)
            print("Heer, Bedarf, Grundziel",hp,need,sum(v>=0 for v in old.values()))
            for goal in (6,12,18):
                a,b,c = [{h for h in d if d[h]>=goal} for d in (old,battle,supply)]
                print(goal, "Arbeit, Durchbruch, Proviant, mindestens ein Weg",
                      len(a),len(b),len(c),len(b|c),
                      "zusätzlich bei Durchbruch, davon Hedda+Falk",len(b-a),
                      sum("F" in h and "H" in h for h in b-a))
