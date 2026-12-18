#!/usr/bin/env python3
"""Wertet aufgezeichnete Proben aus (proben/*.jsonl, geschrieben von game/ui/probe.gd).
Aufruf: python3 game/tools/auswertung.py proben/*.jsonl"""
import sys, json
for pfad in sys.argv[1:]:
    ev = [json.loads(z) for z in open(pfad) if z.strip()]
    if not ev: continue
    st = ev[0]
    print(f"\n== {pfad}\nStand {st.get('stand')}  Hof {st.get('hof')}  Start {st.get('p1')} {st.get('p2')}  Startwert {st.get('seed')}")
    tag = {}
    for e in ev:
        t = e.get('tag', 0)
        g = tag.setdefault(t, dict(zuege=[], sek=0.0, neu=0, feuer='', wunden=0, name=''))
        g['sek'] += e.get('dt', 0)
        if e['art'] == 'morgen': g['name'] = e.get('name', ''); g['hand'] = e.get('hand', ''); g['essen'] = e.get('essen')
        if e['art'] == 'zug': g['zuege'].append(f"{e['wer']}>{e['ziel']}({e['wert']}{' frei' if e.get('frei') else ''})")
        if e['art'] == 'hilfe': g['zuege'].append(e['was'])
        if e['art'] == 'schieben': g['zuege'].append(f"schiebt {e['punkte']} {e['von']}>{e['nach']}")
        if e['art'] == 'neu': g['neu'] += 1
        if e['art'] == 'wahl': g['zuege'].append(f"Wahl {e['frage']}={e['antwort']}")
        if e['art'] == 'halt': g['zuege'].append('Halt ' + json.dumps({k: e[k] for k in ('zuzug', 'aufgenommen', 'weg') if k in e}, ensure_ascii=False))
        if e['art'] == 'abend': g.update(feuer=e.get('feuer', ''), wunden=e.get('wunden', 0), rest=e.get('rest'), gesund=e.get('gesund'), essen_abend=e.get('essen'))
        if e['art'] == 'ende': print(f"ENDE: {'geschafft' if e['geschafft'] else 'verloren'} an Tag {t}, {e['dauer_min']} Minuten, Dinge {e.get('dinge')}, Häuser {e.get('haeuser')}")
    for t in sorted(k for k in tag if k):
        g = tag[t]
        print(f"Tag {t} {g['name']:<28} Hand {g.get('hand','')}  {', '.join(g['zuege']) or 'kein Zug'}  | Feuer {g['feuer'] or '-'}  Rest {g.get('rest')}  Wunden {g['wunden']}  gesund {g.get('gesund')}  Essen {g.get('essen_abend')}  | {g['sek']:.0f} s{', neu begonnen ' + str(g['neu']) + 'x' if g['neu'] else ''}")
