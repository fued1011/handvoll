"""Kann dieselbe Winterhand nach einer anderen Eröffnung alles schließen?"""
from seltenprobe import WERTE, ZIELE, suche, probe


def start(tisch, karte, p, ziel):
    hand = "HKFU"+karte
    i = ZIELE.index(ziel)
    assert p in hand and tisch[i]
    wert = max(WERTE[p]) if i == 3 else WERTE[p][int(i>0)]
    rest = list(tisch)
    rest[i] = max(0,rest[i]-wert)
    exakt = wert == tisch[i]
    gratis = p == "U" and i == 0
    return suche(hand if exakt else hand.replace(p,""), tuple(rest),
                 4-int(not gratis),p=="H",i==0,int(p=="S"),True,p if exakt else "")


if __name__ == "__main__":
    for tisch in [(13,4,8,3),(13,3,6,7)]:
        for karte in "SIT":
            gut = [p+z for p in "HKFU"+karte for z in ZIELE
                   if start(tisch,karte,p,z) is not None]
            assert bool(gut) == (probe(tisch,karte,True) is not None)
            print(tisch,karte,len(gut),gut)
            suche.cache_clear()
