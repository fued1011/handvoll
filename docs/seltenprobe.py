"""Entwurfsrunde 13. Python 3.10+, keine Abhängigkeiten."""
from itertools import combinations, product
from functools import lru_cache

WERTE = dict(H=(2,2), F=(3,0), U=(1,1), K=(2,1), T=(1,2), I=(3,1), S=(1,1), X=(1,1))
ZIELE = "GABZ"


@lru_cache(None)
def suche(hand, rest, ap, doppelt, belegt, tausch, tanz, frei="", getanzt=""):
    if not any(rest):
        return ()
    if tausch == 1:
        for i,j in combinations(range(4),2):
            if not rest[i] or not rest[j] or rest[i] == rest[j]:
                continue
            neu = list(rest)
            neu[i], neu[j] = neu[j], neu[i]
            w = suche(hand, tuple(neu), ap, doppelt, belegt, 2, tanz, frei, getanzt)
            if w is not None:
                return (ZIELE[i]+"<>"+ZIELE[j],) + w
    for p in hand:
        for i,r in enumerate(rest):
            gratis = p in frei or (p == "U" and i == 0)
            if not r or (not ap and not gratis):
                continue
            wert = WERTE[p][int(i>0)] if i < 3 else max(WERTE[p])
            if p == "F" and belegt and i == 0:
                wert *= 2
            if doppelt:
                wert *= 2
            neu = list(rest)
            neu[i] = max(0, r-wert)
            exakt = tanz and wert == r and p not in getanzt
            karten = hand if exakt else hand.replace(p,"")
            marken = frei.replace(p,"") + (p if exakt else "")
            w = suche(karten, tuple(neu), ap-int(not gratis), p=="H",
                      belegt or i==0, tausch or int(p=="S"), tanz, marken, getanzt + (p if exakt and tanz == "einmal" else ""))
            if w is not None:
                return (p+ZIELE[i]+("+" if exakt else ""),) + w
    return None


def probe(t, karte, haus):
    return suche("HKFU"+karte, t, 4, False, False, 0, haus)


def messen():
    faelle = list(product((5,9,13,17), (1,2,3,4), (0,4,6,8), (3,5,7)))
    gut = {}
    for haus,karte in product((False,True),"XTIS"):
        gut[haus,karte] = {t:w for t in faelle if (w:=probe(t,karte,haus)) is not None}
        print(haus,karte,len(gut[haus,karte]))
        suche.cache_clear()
    for haus in (False,True):
        s,i,t,x0 = (gut[haus,k].keys() for k in "SITX")
        assert x0 <= s
        print("T statt S",len(t-s), "S statt T",len(s-t))
        print("S statt I",len(s-i),"I statt S",len(i-s),"Tausch nötig",len(s-x0))
        if i-s:
            x=min(i-s)
            print(x,gut[haus,"I"][x])
    neu = gut[True,"S"].keys()-gut[True,"X"].keys()-gut[False,"S"].keys()
    print("beide Effekte nötig",len(neu))
    einzig = neu-gut[True,"I"].keys()-gut[True,"T"].keys()
    print("S mit Tanzboden exklusiv",len(einzig))
    print("Tagelöhnerin", sorted(gut[True,"T"].keys()-gut[True,"S"].keys()))
    assert gut[True,"S"][13,4,8,3] == ("KB","UG","SZ","B<>Z","HB+","HA+","HZ","FG+","FZ+")
    assert (13,4,8,3) in einzig
    for (haus,k), werte in gut.items():
        for t,folge in werte.items():
            n = sum("<>" not in schritt for schritt in folge)
            assert n <= 5 + sum(x>0 for x in t) - 1
            assert len(folge)-n <= 1
    for t in sorted(einzig,key=lambda x:(-len(gut[True,"S"][x]),x))[:4]:
        print(t,gut[True,"S"][t])
    for k in "TIS":
        print("einmal",k,sum(bool(probe(t,k,"einmal")) for t in faelle))
        suche.cache_clear()
    return gut


if __name__ == "__main__":
    messen()
