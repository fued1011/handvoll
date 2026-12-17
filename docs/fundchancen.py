"""Angebote im Jahresentwurf. Exakte Verteilung, Python 3 ohne Zusatzpakete."""
from collections import defaultdict
from math import comb, isclose


def offers(chance, limit=None, count=12):
    states = {(0, 0, 0): 1.0}
    for t in range(1, count + 1):
        next_states = defaultdict(float)
        for (misses, rares, first), mass in states.items():
            p = 1.0 if limit and misses == limit - 1 else chance
            if p < 1:
                next_states[(misses + 1, rares, first)] += mass * (1 - p)
            next_states[(0, rares + 1, first or t)] += mass * p
        states = next_states
    return states


def report(dist):
    mean = sum(n * v for (_, n, _), v in dist.items())
    none = sum(v for (_, n, _), v in dist.items() if not n)
    early = sum(v for (_, _, first), v in dist.items() if 0 < first <= 4)
    many = sum(v for (_, n, _), v in dist.items() if n >= 5)
    assert isclose(sum(dist.values()), 1)
    return [round(mean, 3), round(100 * none, 2), round(100 * early, 2), round(100 * many, 2)]


if __name__ == "__main__":
    print("Mittelwert, keine, erste bis Angebot 4, mindestens 5 (Anteile in Prozent)")
    print("frei", report(offers(.25)))
    print("gestützt", report(offers(.15, 5)))
    print("fest 3/7/10", report({(2, 3, 3): 1.0}))
    for n in (8, 10, 12, 14):
        print(n, report(offers(.15, 5, n)))
    assert report(offers(.15, 5)) == [2.966, 0, 47.8, 4.81]
    assert report(offers(.25)) == [3, 3.17, 68.36, 15.76]
    print("Plätze häufig, ungewöhnlich, selten bei zwölf Angeboten")
    rare = sum(n * v for (_, n, _), v in offers(.15, 5).items())
    slots = (18, 18 - rare, rare)
    for pool in [(30, 18, 12), (24, 24, 12)]:
        print(pool, [round(k / n, 3) for k, n in zip(slots, pool)])
    print("In fünf aus zehn: bestimmtes Paar, Person mit einem von drei Partnern")
    print(comb(8, 3) / comb(10, 5), (comb(9, 4) - comb(6, 4)) / comb(10, 5))
