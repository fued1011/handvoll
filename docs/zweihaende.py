"""Zwei Hände, ein Zuzug und ein Platz am Feuer. Python 3.10+."""
from itertools import combinations, product
from handlungsspielraum import bedarf, wert


def ort(wahl, ort, rueckruf=False, ap=4, schwelle=3):
    # G: Händler bleibt am Steg. K: zwei verschiedene Arbeitsabschlüsse.
    start = (5,4) if ort == "G" else (5,2,2)
    ausgang = {}

    def spiele(hand, rest, aktionen, bonus, essen, gewonnen, pfad):
        if not any(rest):
            for feuer in (("HKTO"+wahl) if rueckruf else hand)+"-":
                ausgang.setdefault((gewonnen,essen,feuer),pfad)
            return
        for p in hand:
            for i,z in enumerate(rest):
                kosten = int(not (p=="U" and i==0))
                if not z or aktionen < kosten:
                    continue
                kraft = wert(p,int(i>0)) * (2 if bonus else 1)
                if p=="F" and i==0 and z<start[0]:
                    kraft *= 2
                neu = list(rest)
                neu[i] = max(0,z-kraft)
                fertig = not neu[i]
                lohn = min(kraft,z) if i else (1 + 3*(p=="I"))*fertig
                haus = gewonnen or (i==0 and kraft-z>=schwelle if ort=="G" else not any(neu[1:]))
                spiele(hand.replace(p,"",1),neu,aktionen-kosten+int(p=="O" and fertig),
                       p=="H",essen+lohn,haus,pfad+(p+"GAB"[i],))

    spiele("HKTO"+wahl,start,ap,False,0,False,())
    return ausgang


def vergleich(rueckruf=False, vorrat=3, schwelle=3):
    tafeln = list(product(range(3,14),range(2,7),range(2,7)))
    ergebnisse = {}
    for wahl,weg in product("FIU","GK"):
        gut = {}
        for (haus,essen,feuer),folge in ort(wahl,weg,rueckruf,schwelle=schwelle).items():
            if not haus or essen+vorrat<8:
                continue
            stapel = ("HKTO"+wahl).replace(feuer,"")
            haende = ["KTT"+feuer.replace("-","")+"".join(k)
                      for k in combinations(stapel,1 if feuer!="-" else 2)]
            for t in tafeln:
                chance = sum(bedarf(h,t,False,False,weg=="K",weg=="G") <= 4
                             for h in haende)/len(haende)
                if chance > gut.get(t,(0,))[0]:
                    gut[t] = (chance,folge,feuer,essen)
        ergebnisse[wahl+weg] = gut
        print(wahl+weg,len(gut),round(sum(x[0] for x in gut.values())/len(tafeln)*100,2))
    gruppen = {}
    for t in tafeln:
        m = max(g.get(t,(0,))[0] for g in ergebnisse.values())
        muster = tuple(k for k,g in ergebnisse.items() if t in g and g[t][0]==m)
        gruppen.setdefault(muster,[]).append(t)
    for m, ts in gruppen.items():
        print(m,len(ts),ts[len(ts)//2])
    return ergebnisse


if __name__ == "__main__":
    # ein K und zwei T im Reststapel, also acht Menschen insgesamt.
    for r,v in ((False,3),(True,3),(False,1)):
        print("Rückruf",r,"Vorrat",v)
        daten = vergleich(r,v)
        if not r and v == 3:
            assert daten["FG"][7,4,6][0] == 0.1
            assert daten["FK"][11,2,3][0] == 0.25
            assert not daten["UG"]
            assert sum(all(t not in g for g in daten.values())
                       for t in product(range(3,14),range(2,7),range(2,7))) == 98
        if v == 1:
            assert not any(daten[k] for k in ("FG","FK","UG","UK"))
        for t in ((7,4,6),(11,2,3),(5,3,3)):
            print(t,{k:g[t] for k,g in daten.items() if t in g})
    print("Geringerer Überschuss")
    vergleich(schwelle=1)
