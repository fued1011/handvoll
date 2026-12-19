#!/usr/bin/env python3
"""Erzeugt alle Geräusche und Klangflächen des Spiels aus Sinus und Rauschen (keine fremden Quellen).
Aufruf: python3 erzeuge.py   (schreibt *.wav in diesen Ordner)"""
import os, wave
import numpy as np
from scipy.signal import butter, lfilter

R = 44100
ORT = os.path.dirname(os.path.abspath(__file__))
rng = np.random.default_rng(7)

def t(sek): return np.arange(int(R * sek)) / R
def rausch(sek): return rng.uniform(-1, 1, int(R * sek))
def tief(x, f): b, a = butter(2, f / (R / 2), "low"); return lfilter(b, a, x)
def hoch(x, f): b, a = butter(2, f / (R / 2), "high"); return lfilter(b, a, x)
def band(x, f1, f2): b, a = butter(2, [f1 / (R / 2), f2 / (R / 2)], "band"); return lfilter(b, a, x)
def ab(sek, k): return np.exp(-t(sek) * k)
def gleit(sek, f1, f2, k=6.0):
    f = f2 + (f1 - f2) * np.exp(-t(sek) * k)
    return np.sin(2 * np.pi * np.cumsum(f) / R)
def ton(sek, f, obertoene=(1.0,)):
    x = np.zeros(int(R * sek))
    for i, g in enumerate(obertoene):
        x += g * np.sin(2 * np.pi * f * (i + 1) * t(sek))
    return x
def lang(x, sek):
    n = int(R * sek)
    return np.pad(x, (0, max(0, n - len(x))))[:n]
def misch(*teile):
    n = max(len(p) for p in teile)
    return sum(np.pad(p, (0, n - len(p))) for p in teile)
def spaeter(x, sek): return np.pad(x, (int(R * sek), 0))
def schreib(name, x, laut=0.8, rand=True):
    x = np.asarray(x, dtype=float)
    if rand:
        n = min(200, len(x) // 4)
        x[:n] *= np.linspace(0, 1, n); x[-n:] *= np.linspace(1, 0, n)
    x = x / (np.max(np.abs(x)) + 1e-9) * laut
    with wave.open(os.path.join(ORT, name + ".wav"), "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(R)
        w.writeframes((x * 32767).astype(np.int16).tobytes())

def schlag(tiefe, dauer, knack):
    """Dumpfer Treffer: fallender Sinus, Rauschstoß, je schwerer desto tiefer und länger."""
    koerper = gleit(dauer, tiefe * 3.2, tiefe, 22) * ab(dauer, 9 / dauer * 0.35 + 6)
    stoss = tief(rausch(dauer), 1800) * ab(dauer, 38)
    biss = hoch(rausch(0.03), 2500) * ab(0.03, 120) * knack
    return misch(koerper * 1.0, stoss * 0.8, biss)

schreib("treffer1", schlag(95, 0.16, 0.5), 0.7)
schreib("treffer2", schlag(70, 0.24, 0.8), 0.85)
schreib("treffer3", misch(schlag(48, 0.42, 1.0), spaeter(tief(rausch(0.3), 500) * ab(0.3, 9) * 0.5, 0.02)), 0.95)
schreib("hieb", band(rausch(0.16), 700, 5200) * np.sin(np.pi * t(0.16) / 0.16) ** 2, 0.4)
glocke = lambda sek, f, k: sum(g * np.sin(2 * np.pi * f * m * t(sek)) * ab(sek, k * (1 + i * 0.6)) for i, (m, g) in enumerate([(1, 1), (1.59, .7), (2.54, .5), (3.41, .3), (4.9, .2)]))
schreib("schild", misch(glocke(0.35, 620, 11), hoch(rausch(0.02), 3000) * ab(0.02, 150) * 0.6), 0.6)
schreib("schildbruch", misch(glocke(0.3, 480, 14), hoch(rausch(0.4), 3500) * ab(0.4, 12) * 0.9, spaeter(glocke(0.2, 1400, 25) * 0.5, 0.05)), 0.75)
schreib("dorf", misch(schlag(40, 0.6, 1.0), spaeter(band(rausch(0.25), 300, 2200) * ab(0.25, 16), 0.03), gleit(0.7, 70, 34, 4) * ab(0.7, 5) * 0.9), 1.0)
schreib("besiegt", misch(schlag(60, 0.3, 1.0), band(rausch(0.3), 900, 4000) * ab(0.3, 13) * 0.7, gleit(0.3, 420, 90, 9) * ab(0.3, 10) * 0.4), 0.8)
schreib("wunde", misch(gleit(0.4, 330, 150, 5) * ab(0.4, 7), gleit(0.4, 349, 160, 5) * ab(0.4, 7) * 0.8, schlag(80, 0.2, 0.6) * 0.8), 0.8)
schreib("tod", misch(gleit(1.1, 196, 49, 2.2) * ab(1.1, 2.6), ton(1.1, 98, (1, .4)) * ab(1.1, 3) * 0.5, schlag(42, 0.5, 0.4) * 0.9, tief(rausch(1.1), 300) * ab(1.1, 3) * 0.4), 0.9)
swish = lambda sek, f1, f2: band(rausch(sek), f1, f2) * np.sin(np.pi * t(sek) / sek) ** 1.5
schreib("karte", misch(swish(0.11, 1800, 7000), spaeter(schlag(160, 0.05, 0.3) * 0.25, 0.08)), 0.42)
schreib("kartezieh", swish(0.09, 2500, 8000), 0.3)
schreib("kartespiel", misch(swish(0.1, 1200, 6000) * 0.8, spaeter(schlag(120, 0.1, 0.9), 0.06)), 0.6)
schreib("karteab", swish(0.14, 900, 4000), 0.25)
holz = lambda f, sek=0.07: misch(ton(sek, f, (1, .5, .25)) * ab(sek, 55), hoch(rausch(0.008), 2000) * 0.5)
schreib("pip", holz(880), 0.4)
schreib("zaehler", holz(520, 0.09), 0.5)
schreib("zaehlerernst", misch(holz(330, 0.14), spaeter(holz(330, 0.14), 0.09)), 0.6)
schreib("kraft", misch(ton(0.12, 1320, (1, .3)) * ab(0.12, 30), ton(0.12, 1980) * ab(0.12, 40) * 0.4), 0.35)
schreib("klick", misch(holz(660, 0.05), schlag(200, 0.04, 0.5) * 0.4), 0.45)
schreib("nein", misch(ton(0.1, 150, (1, .6, .3)) * ab(0.1, 25), spaeter(ton(0.12, 120, (1, .6, .3)) * ab(0.12, 22), 0.1)), 0.5)
zupf = lambda f, sek=0.5: ton(sek, f, (1, .5, .33, .2)) * ab(sek, 6) * (1 - np.exp(-t(sek) * 400))
schreib("heil", misch(zupf(523), spaeter(zupf(784), 0.09)), 0.5)
schreib("stark", misch(zupf(392, 0.3), spaeter(zupf(587, 0.3), 0.06), spaeter(zupf(784, 0.4), 0.12)), 0.5)
schreib("brand", misch(hoch(rausch(0.45), 3000) * ab(0.45, 7) * (0.6 + 0.4 * np.sin(2 * np.pi * 31 * t(0.45))), gleit(0.3, 300, 120, 8) * ab(0.3, 10) * 0.3), 0.5)
muenze = lambda f: sum(np.sin(2 * np.pi * f * m * t(0.25)) * ab(0.25, 16 + i * 6) for i, m in enumerate([1, 2.76, 5.4]))
schreib("kauf", misch(muenze(2100), spaeter(muenze(2500), 0.07), spaeter(muenze(1900) * 0.7, 0.15)), 0.45)
schreib("essen", misch(*[spaeter(band(rausch(0.06), 500, 2500) * ab(0.06, 50), 0.07 * i) for i in range(3)]), 0.4)
horn = lambda f, sek: ton(sek, f, (1, .7, .5, .35, .2, .1)) * (1 - np.exp(-t(sek) * 30)) * np.minimum(1, (sek - t(sek)) * 12)
schreib("sieg", misch(horn(196, 0.22), spaeter(horn(262, 0.22), 0.2), spaeter(horn(330, 0.22), 0.4), spaeter(misch(horn(392, 0.9), horn(294, 0.9) * 0.6, horn(196, 0.9) * 0.6), 0.6), spaeter(schlag(55, 0.5, 0.6), 0.6)), 0.8)
schreib("niederlage", misch(horn(147, 0.5), spaeter(horn(139, 0.5), 0.45), spaeter(misch(horn(98, 1.4), horn(117, 1.4) * 0.5), 0.9), spaeter(schlag(40, 0.8, 0.5), 0.9)), 0.85)
schreib("horn", misch(horn(147, 0.7), horn(220, 0.7) * 0.5), 0.6)
pauke = lambda f=62: misch(gleit(0.4, f * 2.2, f, 30) * ab(0.4, 9), tief(rausch(0.1), 900) * ab(0.1, 40) * 0.6)
schreib("trommel", misch(pauke(), spaeter(pauke(70), 0.16), spaeter(pauke(), 0.32)), 0.8)
schreib("phase", misch(pauke(46), horn(73, 1.2) * 0.8, horn(110, 1.2) * 0.4, spaeter(tief(rausch(0.9), 400) * ab(0.9, 4) * 0.5, 0.05)), 0.9)
schreib("gegner", misch(horn(110, 0.35), pauke(55) * 0.8), 0.6)
schreib("runde", pauke(75), 0.5)
# alte Namen, die noch geladen werden
schreib("treffer", schlag(70, 0.24, 0.8), 0.85)
schreib("erledigt", misch(schlag(60, 0.3, 1.0), band(rausch(0.3), 900, 4000) * ab(0.3, 13) * 0.7), 0.8)
schreib("meister", misch(zupf(392, 0.3), spaeter(zupf(587, 0.3), 0.06), spaeter(zupf(784, 0.6), 0.12)), 0.6)
for alt in ["abend", "jahreszeit", "morgen"]:
    schreib(alt, pauke(75), 0.5)

def flaeche(name, toene, puls_bpm, puls_laut, wind, sek=24.0):
    """Ruhige Klangfläche, nahtlos wiederholbar: alle Schwebungen und Pulse gehen in der Länge auf."""
    z = t(sek)
    x = np.zeros(len(z))
    for i, (f, g) in enumerate(toene):
        f = round(f * sek) / sek                              # ganze Schwingungen in der Schleife
        schweb = 0.6 + 0.4 * np.sin(2 * np.pi * (i + 1) / sek * z + i)
        x += g * schweb * (np.sin(2 * np.pi * f * z) + 0.3 * np.sin(2 * np.pi * 2 * f * z + i) + 0.12 * np.sin(2 * np.pi * 3 * f * z))
    w = tief(rausch(sek), 500) * (0.5 + 0.5 * np.sin(2 * np.pi * 2 / sek * z)) * wind
    n = int(R * 0.5)                                          # Rauschen an der Naht überblenden
    w[:n] = w[:n] * np.linspace(0, 1, n) + w[-n:] * np.linspace(1, 0, n)
    w[-n:] = w[-n:] * np.linspace(1, 0, n)
    x += w
    if puls_bpm > 0:
        schritt = sek / round(sek * puls_bpm / 60.0)
        p = pauke(50)
        k = 0
        while k * schritt < sek - 0.5:
            a = int(k * schritt * R)
            staerke = puls_laut * (1.0 if k % 4 == 0 else (0.55 if k % 2 == 0 else 0.3))
            x[a:a + len(p)] += p[:len(x) - a] * staerke
            k += 1
    schreib(name, x, 0.5, rand=False)

flaeche("klang_weg", [(73.4, 1.0), (110, 0.6), (146.8, 0.4), (174.6, 0.25)], 0, 0, 0.5)
flaeche("klang_kampf", [(55, 1.0), (82.4, 0.6), (110, 0.35), (130.8, 0.25)], 70, 0.9, 0.35)
flaeche("klang_hart", [(49, 1.0), (51.9, 0.5), (73.4, 0.5), (98, 0.3)], 100, 1.1, 0.4)
print("fertig")
