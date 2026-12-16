"""Entwurfsrunde 14. Python 3.10+, Standardbibliothek, keine Spielsimulation."""
from collections import Counter
from random import Random

SERIEN = 2000
# IDs 0 bis 23 häufig, 24 bis 47 ungewöhnlich, 48 bis 59 selten.
SENTA = 48


def jahr(rng, ziel, anzahl):
    gesehen, aufgenommen, letzte = set(), set(), set()
    leer = 0
    for _ in range(anzahl):
        selten = rng.random() < 0.15 or leer == 4
        leer = 0 if selten else leer + 1
        angebot = []
        for start in (0, rng.choice((0,24)), 48 if selten else 24):
            pool = [i for i in range(start, min(start+24,60))
                    if i not in aufgenommen and i not in angebot]
            auswahl = [i for i in pool if i not in letzte] or pool
            # Auch bei zwölf Annahmen bleiben in dieser Probe genug Namen.
            angebot.append(rng.choice(auswahl))
        assert len(set(angebot)) == 3 and not aufgenommen.intersection(angebot)
        wahl = rng.choice(angebot)
        if ziel and SENTA in angebot:
            wahl = SENTA
        aufgenommen.add(wahl)
        gesehen.update(angebot)
        letzte = set(angebot) - {wahl}
    return gesehen, aufgenommen


def messen(anzahl, ziel):
    summen = Counter()
    for seed in range(SERIEN):
        rng = Random(160000+seed)
        bekannt, eigen = set(), set()
        for nr in range(1,11):
            sichtbar, genommen = jahr(rng,ziel,anzahl)
            summen[nr,"neu"] += len(sichtbar-bekannt)
            summen[nr,"erstmals"] += len(genommen-eigen)
            summen[nr,"kein_neuer"] += sichtbar <= bekannt
            summen[nr,"bekannt_neu"] += len((genommen & bekannt)-eigen)
            summen["senta"] += SENTA in genommen
            summen["angebot"] += SENTA in sichtbar
            bekannt |= sichtbar
            eigen |= genommen
            assert eigen <= bekannt and len(bekannt) <= 60
    print("Angebote", anzahl, "Senta bevorzugt", ziel)
    for nr in (1,2,3,5,10):
        print(nr,*(round(summen[nr,k]/SERIEN,4)
                   for k in ("neu","erstmals","kein_neuer","bekannt_neu")))
    p = summen["senta"]/(10*SERIEN)
    print("Senta sichtbar / gewählt",summen["angebot"]/(10*SERIEN),p)
    # Unabhängige Ortsauswahl. Ein einziger Versuch je Jahr.
    for wege in (1,2,3):
        q = p*wege/6
        print(wege, "pro Jahr", round(q,5), "bis Jahr 10", round(1-(1-q)**10,5))


if __name__ == "__main__":
    messen(12,False)
    messen(12,True)
    messen(6,False)
