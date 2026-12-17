#!/usr/bin/env python3
"""Wertet die Proben zu den fünf offenen Punkten aus (ENTWURF_FUENF_PUNKTE.md).
Aufruf: python3 fuenf.py ordner    Liest die CSV-Dateien der Reihen aus fuenf.sh und vergleicht jede gepaart mit ihrer Grundreihe."""
import sys, os, math, csv
def lies(p):
    d = {}
    for z in csv.reader(open(p)):
        if len(z) > 40 and z[0] == 'J': d[(int(z[1]), z[2])] = z
    return d
def ok(z): return z[14] == '4'
def quote(d, f=lambda z: True):
    v = [ok(z) for z in d.values() if f(z)]
    return (100 * sum(v) / len(v), len(v)) if v else (float('nan'), 0)
def paar(a, b):
    k = [x for x in a if x in b]
    dif = [ok(a[x]) - ok(b[x]) for x in k]
    m = sum(dif) / len(dif); s = math.sqrt(sum((x - m) ** 2 for x in dif) / (len(dif) - 1) / len(dif))
    return 100 * m, 100 * s, len(k)
def tote(d): return sum(int(z[19]) for z in d.values()) / len(d)
def bauten(d): return sum(bin(int(z[22])).count('1') + bin(int(z[-1])).count('1') for z in d.values()) / len(d)
O = sys.argv[1]
def zeile(name, text, basis, extra=lambda d: ''):
    p = os.path.join(O, name + '.csv')
    if not os.path.exists(p): return
    d = lies(p); q, n = quote(d)
    if basis is None: print(f"| {text} | {q:.0f} % | | {tote(d):.2f} | {n} |{extra(d)}")
    else:
        m, s, k = paar(d, basis); print(f"| {text} | {q:.0f} % | {m:+.1f} ± {s:.1f} | {tote(d):.2f} | {n} |{extra(d)}")
def block(titel, basisname, reihen, kopf='', extra=lambda d: ''):
    p = os.path.join(O, basisname + '.csv')
    if not os.path.exists(p): return
    b = lies(p)
    print(f"\n## {titel}\n\n| Probe | Jahr geschafft | Unterschied zur Grundreihe (Punkte) | Tote | Jahre |{kopf}\n|---|---:|---:|---:|---:|" + ('---:|' * kopf.count('|')))
    zeile(basisname, 'Grundreihe (heutiger Stand)', None, extra)
    for n, t in reihen: zeile(n, t, b, extra)
def wege(d):
    a, _ = quote(d, lambda z: z[10] == '0'); b, _ = quote(d, lambda z: z[10] == '1'); return f" {a:.0f} / {b:.0f} |"
def plaene(d):
    return ' ' + ' / '.join(f"{quote(d, lambda z, p=p: z[2] == p)[0]:.0f}" for p in ('Versorgung', 'Baugewinn', 'Schonung')) + ' |'
print("# Proben zu den fünf offenen Punkten\n\nGanze Jahre im Modell, je Reihe 300 Dörfer mal drei Pläne, gepaart über Dorf und Plan. Erzeugt von `fuenf.sh` und `fuenf.py`.")
block('Waldweg im Winter', 'basis', [('wald10', 'Waldweg Gefahr 10'), ('wald11', 'Waldweg Gefahr 11'), ('wald13', 'Waldweg Gefahr 13'), ('vor15', 'Vorhut 15 statt 17'), ('vor15_wald10', 'Vorhut 15, Waldweg 10'), ('vor14_wald11', 'Vorhut 14, Waldweg 11')], ' steile Vorhut / Waldweg |', wege)
block('Senta (alle Dörfer mit Senta als zweiter Startwahl)', 's_basis', [('s_leer1', 'ein Punkt muss stehen bleiben'), ('s_leer2', 'leergeschobenes Ziel gibt keinen Lohn'), ('s_gef', 'Gefahr vom Schieben ausgenommen'), ('s_eigen', 'nur vom eigenen Ziel weg'), ('s_eigen_leer1', 'nur vom eigenen Ziel weg, ein Punkt bleibt'), ('s_eigen_leer2', 'nur vom eigenen Ziel weg, leergeschoben ohne Lohn'), ('s_schieb2', 'schiebt zwei statt drei Punkte')], ' V / B / S |', plaene)
block('Ottilie (alle Dörfer mit Ottilie als erster Startwahl)', 'o_basis', [('o_vor', 'auch der nächste Abschluss nach ihr erstattet'), ('o_hilf', 'kostenlos, wo heute schon jemand war, statt der Erstattung'), ('o_arbeit', 'kostenlos auf Arbeit, keine Erstattung'), ('o_33', 'Werte 3/3, Fähigkeit wie heute'), ('o_23', 'Werte 2/3, Fähigkeit wie heute'), ('o_hilf_23', 'Werte 2/3 und kostenlos, wo heute schon jemand war')], ' V / B / S |', plaene)
block('Scheune (alle Dörfer mit Scheune als Hof)', 'sch_basis', [('sch_2', 'zweimal je Kapitel'), ('sch_immer', 'jeden Abend')], ' V / B / S |', plaene)
block('Bauten (ab dem Sommer geschenkt, gegen das Jahr ohne Geschenk)', 'basis', [('g_web', 'Webstube'), ('g_webk', 'Webstube nur für Knechte'), ('g_schm', 'Schmiede'), ('g_schmt', 'Schmiede nur für Tagelöhnerinnen'), ('g_schmk', 'Schmiede nur für Knechte'), ('g_schm3', 'Schmiede: erster Einsatz auf eine Gefahr zählt zwei mehr'), ('g_schm4', 'Schmiede: erster Einsatz auf eine Gefahr zählt eins mehr'), ('g_back', 'Backhaus'), ('g_backex', 'Backhaus nur bei genauem Abschluss'), ('g_back2', 'Backhaus nur, wenn die Gefahr schon geschlossen ist'), ('g_back3', 'Backhaus nur beim ersten Einsatz des Tages'), ('g_wacht', 'Wachturm'), ('g_wacht6', 'Wachturm erst ab Gefahr 6'), ('g_wacht8', 'Wachturm erst ab Gefahr 8'), ('g_kap', 'Kapelle'), ('g_kap1', 'Kapelle nur, solange niemand gestorben ist'), ('g_saege', 'Sägewerk'), ('g_gerb', 'Gerberei'), ('g_kueche', 'Küche')])

def gruppe(d, sp, werte): return ' / '.join(f"{quote(d, lambda z, w=w: z[sp] == w)[0]:.0f}" for w in werte)
p = os.path.join(O, 'komb.csv')
if os.path.exists(p):
    b = lies(os.path.join(O, 'basis.csv')); k = lies(p)
    print("\n## Alle Vorschläge zusammen (Winterwege, Senta, Ottilie, Scheune; ohne die Bauten)\n\n| Stand | Jahr geschafft (gepaart zum heutigen Stand) | V / B / S | Hof: Speicher / Brunnen / Scheune | erste Wahl: Hedda / Ottilie / Falk | zweite Wahl: Ilse / Kuno / Senta | Winter: Vorhut / Waldweg | Tote |\n|---|---:|---:|---:|---:|---:|---:|---:|")
    reihen = [('heutiger Stand (Gefahren ab Sommer ×1,3)', b), ('alle Vorschläge, ×1,3', k)]
    for n, t in (('komb135', 'alle Vorschläge, ×1,35'), ('komb140', 'alle Vorschläge, ×1,4')):
        q = os.path.join(O, n + '.csv')
        if os.path.exists(q): reihen.append((t, lies(q)))
    for t, d in reihen:
        m, s_, n = paar(d, b)
        print(f"| {t} | {quote(d)[0]:.0f} % ({m:+.1f} ± {s_:.1f}) | {plaene(d).strip(' |')} | {gruppe(d, 3, '012')} | {gruppe(d, 4, 'HOF')} | {gruppe(d, 5, 'IUS')} | {wege(d).strip(' |')} | {tote(d):.2f} |")
