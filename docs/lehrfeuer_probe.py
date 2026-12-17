from pathlib import Path
import json
import re
from collections import Counter

root = Path(__file__).resolve().parents[1]
basis = {"knecht", "tageloehner"}
teachers = set("hedda oswin kuno ilse falk gret runa rik wenzel ansgar ottilie".split())

def name(card):
    return re.split(r"[+*]", card)[0]

def measure(events):
    mornings = {r["lage_des_spiels"]["tag"] for r in events if r["art"] == "morgen"}
    total = Counter()
    for r in events:
        if r["art"] != "tag_beendet":
            continue
        day = r["lage_des_spiels"]["tag"]
        if day + 1 not in mornings:
            continue
        total["Abende"] += 1
        hand = {name(c) for c in r["lage_des_spiels"]["hand"] if "*" not in c}
        if not hand:
            continue
        total["gesund"] += 1
        if r["feuer"]:
            continue
        total["frei"] += 1
        if not hand & basis:
            continue
        total["einfach"] += 1
        played = [name(x["wer"]) for x in events if x["art"] == "zug"
                  and x["davor"]["tag"] == day]
        choices = set(played) & teachers
        total["Lehre"] += bool(choices)
        total["Auswahl"] += len(choices) >= 2
        total["letzter"] += bool(played and played[-1] in teachers)
    return total

if __name__ == "__main__":
    result = Counter()
    for start in ["15-38-15", "16-25-44", "19-43-54"]:
        path = root / "proben" / f"lauf_2026-12-15T{start}.jsonl"
        row = measure([json.loads(l) for l in path.read_text(encoding="utf-8").splitlines() if l])
        print(start, dict(row))
        result.update(row)
    print("Summe", dict(result))
