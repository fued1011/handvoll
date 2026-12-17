"""Entwurfsrechnung, keine Simulation menschlicher Spielzeit."""
from pathlib import Path
import json
from itertools import product

def history():
    for stamp in ("16-25-44", "19-43-54"):
        path = Path(__file__).resolve().parents[1] / "proben" / f"lauf_2026-12-15T{stamp}.jsonl"
        events = [json.loads(row) for row in path.read_text(encoding="utf-8").splitlines() if row]
        print(stamp, sum(e["art"] == "zug" for e in events),
              sum(e["art"].startswith("wahl_") for e in events),
              [round(sum(min(e["sek"], cap) for e in events)/60,2) for cap in (float("inf"),60,30)])

# Pro Jahreszeit: gewöhnliche, besondere, Schlussbegegnung, Zwischenhalt
# Die Zeiten schließen Entscheidungen über Route und Belohnung ein.
chapters = [(5,0,1,2), (4,1,1,2), (3,2,1,2), (4,1,1,2)]
def budget(seconds):
    return [sum(n*t for n,t in zip(chapter,seconds))/60 for chapter in chapters]

if __name__ == "__main__":
    history()
    for seconds in ((100,170,230,60),(150,240,330,90),(190,310,430,120)):
        times = budget(seconds)
        print(seconds,times,round(sum(times),2))
    assert sum(budget((150,240,330,90))) == 90
    print("Bauten vor dem Finale: 1 Gründung, 4 Orte, 3 Saisonabschlüsse, Gefahr und Handel")
    for risks, trades in product(range(5), repeat=2):
        print(risks,trades,1+4+3+risks+trades)
