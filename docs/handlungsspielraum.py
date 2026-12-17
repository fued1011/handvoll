"""Entwurf 15. Python 3.10+, ohne Godot. Vergleich mit Runde 12."""
from functools import lru_cache
from itertools import combinations, product
from bauweisen import WERTE, wert


@lru_cache(None)
def bedarf(hand, rest, doppelt, belegt, kueche, gerberei):
    """Kleinste nötige Zahl an Startaktionen. 99 steht für unerreichbar."""
    if not any(rest):
        return 0
    best = 99
    for p in hand:
        for i, offen in enumerate(rest):
            if not offen:
                continue
            kraft = wert(p, i) * (2 if doppelt else 1)
            if p == 'F' and i == 0 and belegt:
                kraft *= 2
            neu = list(rest)
            neu[i] = max(0, offen-kraft)
            if gerberei and i == 0 and kraft > offen:
                neu[2] = max(0, neu[2]-(kraft-offen))
            rueck = kueche and i == 1 and not neu[i]
            nachher = bedarf(hand if rueck else hand.replace(p,''), tuple(neu),
                             p=='H', belegt or i==0, kueche and not rueck, gerberei)
            if nachher == 99:
                continue
            kosten = int(not (p=='U' and i==0))
            erstattung = int(rueck) + int(p=='O' and not neu[i])
            # Vor dem Erstatten muss der aktuelle Einsatz bezahlbar sein.
            best = min(best, kosten + max(0, nachher-erstattung))
            if best == 0:
                return 0
    return best


def messen():
    for bau in ('-', 'G', 'K', 'GK'):
        for n,ap in ((5,3),(5,4),(6,4),(6,5),(7,6)):
            ok = set()
            faelle = 0
            for h in combinations(WERTE,n):
                for t in product((5,9,13),(2,4),(3,5)):
                    faelle += 1
                    if bedarf(''.join(h),t,False,False,'K' in bau,'G' in bau) <= ap:
                        ok.add((h,t))
            if (n,ap)==(5,3):
                assert len(ok)=={'-':61,'G':151,'K':245,'GK':312}[bau]
            print(bau,n,ap,len(ok),faelle,round(100*len(ok)/faelle,1))
        bedarf.cache_clear()


if __name__ == '__main__':
    messen()
