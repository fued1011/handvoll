# Kapitelsimulation · Frühling und Winter

Eigenständiges Modell der Papierregeln aus [KAPITEL.md](../KAPITEL.md). Kein Godot-Code, keine Abnahme. Bericht: [VERSUCH_KAPITEL.md](../VERSUCH_KAPITEL.md).

| Datei | Zweck |
|---|---|
| `sim.c` | Regeln, Tagessuche, drei Pläne, Regeltests. `gcc -O3 -march=native -o sim sim.c` |
| `auswertung.py` | Tabellen aus den CSV-Zeilen |
| `gegenprobe.py` | Tabellen der Gegenproben |
| `lauf.sh` | baut, prüft und rechnet den Versuchsbericht neu (rund eine Stunde auf zwei Kernen) |
| `gruendung.py`, `gruendung.sh` | Gründungsrunde aus [ENTWURF_GRUENDUNG.md](../ENTWURF_GRUENDUNG.md) (rund 50 Minuten). Das ist der heutige Stand |
| `haeuser.sh` | Runde Häuser aus [ENTWURF_HAEUSER.md](../ENTWURF_HAEUSER.md) (rund 75 Minuten) |
| `bauten.sh` | Entwurfsrunde Bauten aus [ENTWURF_BAUTEN.md](../ENTWURF_BAUTEN.md) (rund 45 Minuten) |
| `zuzug.py`, `zuzug.sh` | Entwurfsrunde Zuzug aus [ENTWURF_ZUZUG.md](../ENTWURF_ZUZUG.md) (rund 100 Minuten) |
| `jahr.py`, `jahr.sh` | das verbundene Jahr aus [VERSUCH_JAHR.md](../VERSUCH_JAHR.md) (rund 35 Minuten) |
| `sommerherbst.py`, `sommerherbst.sh` | Sommer, Herbst und Zahlenproben aus [VERSUCH_SOMMER_HERBST.md](../VERSUCH_SOMMER_HERBST.md) (rund 30 Minuten) |
| `strecke.py`, `strecke.sh` | neue Teststrecke und Entwurfsvarianten aus [ENTWURF_DRUCK.md](../ENTWURF_DRUCK.md) (rund 40 Minuten) |

```bash
./sim test                 # erwartet: TESTS OK 229/229 (Referenzwege 82, Regeln 107)
./sim test v               # zeigt zusätzlich die beiden Referenzwege Tag für Tag
./sim show 1 0 H S - 0 0 0 0 1 2 1023 3   # ein Winter zum Nachlesen
./sim winter 60 0 1 > w.csv               # alle Winterreihen, 60 Startwerte
./sim fruehling 40 0 1 > f.csv
./sim jahr 6000 0 1 > j.csv                # 6000 gezogene Dörfer, je drei Pläne, vier Kapitel hintereinander
./sim jahrzeig 3 1                         # Dorf Nummer 3 mit Plan 1 Tag für Tag durch das Jahr
```

`show ch hof p1 p2 zu zumode way kt markt plan ziehen haeuser startwert`

- `ch` 0 Frühling, 1 Winter, 2 Sommer, 3 Herbst. In Sommer und Herbst bedeuten die Felder: `hof` dritte Person als Nummer (2 H, 3 I, 4 O, 5 U, 6 F, 7 S, -1 niemand), `kt` Bit 1 Saat und Bit 2 Sägewerk, `markt` vierte Person im Herbst. Beispiel: `./sim show 2 6 H I S 0 0 0 0 1 2 72 3`.
- Für Frühling und Winter: `hof` 0 Speicher, 1 Brunnen, 2 Scheune (nur Frühling).
- `p1 p2` Startwahlen im Frühling (H O F und I U S). Im Winter ersetzt `p2` Senta (S ist der Entwurf, T die Gegenprobe).
- `zu` Zuzug O F U oder `-`, `zumode` 0 dazunehmen, 1 ersetzt Knecht, 2 ersetzt Tagelöhnerin.
- `way` Frühling 0 Waldrand, 1 Fischwehr. Winter 0 steile Vorhut, 1 Waldweg.
- `kt` 1 tauscht im Winterlager einen Knecht. `markt` 0 nichts, 1 Knecht tauschen, 2 Brunnen füllen.
- `plan` 0 Versorgung, 1 Baugewinn, 2 Schonung.
- `ziehen` 0 offene Folge aus dem Spielblatt, 1 Start fest und Ablage gemischt, 2 Start gemischt.
- `haeuser` Bitmaske: 1 Küche, 2 Topf, 4 Gerberei, 8 Fährhaus, 16 Mühle, 32 Lehrfeuer, 64 Speicher, 128 Brunnen, 256 Fährschuppen, 512 Tanzboden. 1023 sind alle.

Zugschreibweise wie in der Auflösung: `KG` Knecht auf Gefahr, `!` Küche, `*` Topf, `^` Gerberei, `~` Fährhaus, `@` Glocke, `<GA>` Sentas Tausch, `$` ein Essen an den Hauptmann.

**Achtung bei einzelnen Kapiteln:** Die Regeln der Grundstellung sind der zugesagte Stand, aber die Modi `fruehling`, `winter`, `sommer`, `herbst` und `show` spielen ohne weitere Schalter mit vier Handlungen im Frühling, neun Menschen im Winter und den Gefahren vor der Anhebung. Das Spielblatt entspricht `HV_ACT=3` (Frühling), `HV_MEHR=3` (Winter) und `HV_GMUL=130` (Sommer, Herbst, Winter). Nur der Modus `jahr` setzt das alles selbst.

**Grundstellung des Modells ist seit dem 16.12.2026 der zugesagte Regelstand** aus [ENTWURF_DRUCK.md](../ENTWURF_DRUCK.md): Niederlage unter der Hälfte, wachsende Wunden, Senta schiebt drei Punkte, Ilse 2 Essen, Ottilie Arbeit 2, Lager 2 Essen, Küche nur Rückkehr, Gerberei als Felle, kein Ersetzen beim Zuzug, Unterhalt ab dem vierten Besonderen (`HV_BESESSEN=2 HV_BESAB=3`), Deichmühle eine Portion, Lehrfeuer und Heilhaus neu. Ilse 2/1, Kuno 2/1, Ottilie 2/2, Scheune als zweiter Feuerplatz. Im Jahr zusätzlich: Markt an jedem Kapitelwechsel (nur Häuser), sechzehn Häuser im Marktangebot, Gefahren ab dem Sommer ×1,3. Die Skripte älterer Berichte nennen den Commit, mit dessen Modell sie genau nachrechenbar sind, weil seither Fehler behoben wurden. `./sim zeilen` druckt die Tischzeilen des Jahres. Das erste Spielblatt erhält man mit `export HV_MIN=4 HV_SKAL=0 HV_SENTA=0 HV_ILSE=3 HV_OTTI=1 HV_LAGER=0 HV_KUECHE=0 HV_GERB=0`. `lauf.sh` und `strecke.sh` setzen das selbst. Die neue Teststrecke ist `HV_ACT=3` im Frühling und `HV_MEHR=3` im Winter. Ergebnisse dazu in `ergebnisse/neue_strecke.md`.

Gegenproben über Umgebungsvariablen: `HV_ACT=3` (Handlungen je Tag), `HV_GMUL=150` (Gefahrenwerte in Prozent), `HV_OHNEFEUER=1` (niemand darf ans Feuer), `HV_MEHR=3` (drei zusätzliche Einfache im Winter).

Entwurfsvarianten: `HV_MIN=6` (Niederlage unter sechs Gesunden, `0` heißt unter der Hälfte aller Dorfbewohner), `HV_SKAL=4` (je vier Restpunkte einer offenen Gefahr eine Wunde mehr), `HV_FAUL=1` (alte Wunden töten am Mahlzeitabend), `HV_SENTA=1|2|3` (Gefahr ausgenommen, zwei Punkte schieben, nur Reste mit höchstens drei Unterschied), `HV_ILSE=2` (Ilses Essen), `HV_FALK=2` (Falks Kampf), `HV_OTTI=2` (Ottilies Arbeit), `HV_LAGER=3` (Essen für das gesicherte Lager), `HV_SCHIEB=3` (Sentas Punkte), `HV_KUECHE=1|2` (nur Handlung, nur Rückkehr), `HV_GERB=1|2` (Überschuss wird Essen, wird Felle für morgen), `HV_ERSATZ=2` (Essen, das ein ersetzter Einfacher mitnimmt).

Nur im Jahr: `HV_POL=0..5` legt die Zuzugsregel für alle Dörfer fest (niemand, immer dazu, immer ersetzen, einmal dazu, einmal ersetzen, zweimal dazu), `HV_AUSB=1` macht nach dem Hauptmann einen Knecht zum Besonderen statt ein Haus zu geben, `HV_BESESSEN=2` mit `HV_BESAB=3` lässt Besondere ab dem vierten doppelt essen, `HV_ZAEH=1` lässt verwundete Einfache arbeiten, `HV_HAUSKNECHT=1` verlangt je Haus einen Einfachen, `HV_GABE=1..13` schenkt nach dem Frühling ein Haus (Nummer wie in der Bitmaske, 11 Sägewerk, 12 Heilhaus, 13 Deichmühle), `HV_MARKT=2` gibt an jedem Kapitelwechsel zwei zufällige Häuser, `HV_POLSATZ=3|5` stellt die früheren Zuzugsregeln mit Ersetzen wieder her (nur für `jahr.sh` und `zuzug.sh`), `HV_OHNEMARKT=1` schaltet den Markt ab, `HV_ZIEL=3..5` und `HV_MWAHL=0|1` legen Zielgröße und Marktwahl fest, `HV_NEU=0` nimmt die neuen Häuser aus dem Angebot, `HV_GABE2=1..10` schenkt ein neues Haus (Wachturm, Backhaus, Schmiede, Webstube, Glockenturm, Badehaus, Räucherkammer, Herberge, Kapelle, Stall), `HV_LEHR=0|1`, `HV_HEIL=0..3`, `HV_MUEHLE=1|2`, `HV_GFRUEH=0` nimmt den Frühling von `HV_GMUL` aus.

## Die vier Verläufe aus dem Bericht

```bash
export HV_MIN=4 HV_SKAL=0 HV_SENTA=0 HV_ILSE=3 HV_OTTI=1 HV_LAGER=0 HV_KUECHE=0 HV_GERB=0   # erstes Spielblatt
./sim show 1 0 H S - 0 0 0 0 1 2 1023 3    # A mit Küche, Tag 1   ·   B Baugewinn, Tag 4
./sim show 1 0 H S - 0 0 0 0 1 2 1022 3    # A ohne Küche, Tag 1
./sim show 1 0 H S - 0 0 0 0 0 2 1023 3    # B Versorgung, Tag 4
./sim show 1 0 H S - 0 0 0 0 2 2 1023 3    # B Schonung, Tag 4
./sim show 1 0 H S - 0 0 0 0 1 2 1023 4    # C mit Tanzboden, Tag 8
./sim show 1 0 H S - 0 0 0 0 1 2 511 4     # C ohne Tanzboden, Tag 8
./sim show 0 2 H S - 0 0 0 0 1 2 0 5       # D Senta und der Hauptmann, Tag 8
```

## Proben zu den fünf offenen Punkten (17.12.2026)

`sh fuenf.sh [ordner]` rechnet [ENTWURF_FUENF_PUNKTE.md](../ENTWURF_FUENF_PUNKTE.md) nach, `fuenf.py` wertet aus. Alle Schalter stehen ohne Angabe auf dem zugesagten Stand.

| Schalter | Bedeutung |
|---|---|
| `HV_P1`, `HV_P2`, `HV_HOF` | legen im Modus `jahr` die erste und zweite Startwahl (Buchstabe aus `KTHIOUFS`) und den Hof (0 Speicher, 1 Brunnen, 2 Scheune) fest |
| `HV_WALD`, `HV_VORHUT` | Gefahr auf dem Waldweg (Grundwert 8) und fester Wert für die steile Vorhut (0 = wächst mit den Gefahren) |
| `HV_SLEER` | Senta: 1 ein Punkt bleibt stehen, 2 leergeschobenes Ziel gibt keinen Lohn |
| `HV_SGEF`, `HV_SEIGEN` | Senta: Gefahr ausgenommen; nur von dem Ziel weg, an dem sie gerade war |
| `HV_OTTIF` | Ottilie: 1 auch der nächste Abschluss nach ihr erstattet, 2 kostenlos an einem besuchten Ziel (ohne Erstattung), 3 kostenlos auf Arbeit |
| `HV_SCHN` | so oft je Kapitel hält die Scheune eine Karte (99 = jeden Abend) |
| `HV_WEBK` | Webstube nur für Knechte |
| `HV_SCHMT` | Schmiede: 1 nur Tagelöhnerinnen, 2 nur Knechte, 3 erster Einsatz auf eine Gefahr +2, 4 dasselbe mit +1 |
| `HV_BACKEX` | Backhaus: 1 nur bei genauem Abschluss, 2 nur bei geschlossener Gefahr, 3 nur beim ersten Einsatz des Tages |
| `HV_WACHTAB` | Wachturm wirkt erst ab dieser Gefahr |
| `HV_KAP` | Kapelle wirkt nur, solange niemand gestorben ist |

**Seit der Zusage vom 17.12.2026** sind die Vorschläge der Runde Grundstellung. `HV_STAND=1612` stellt für jeden Modus den Stand davor wieder her (so rechnet auch `fuenf.sh`). Ältere Skripte nennen weiter den Commit, dessen Modell ihre Zahlen genau liefert.

## Vergleichsläufe für den Godot-Kern

`./sim gold N` schreibt N Frühlingskapitel des Jahres als JSON-Zeilen: eine Kopfzeile je Lauf (Gründung, Startstapel), dann je Tag Hand, Tisch, die Züge des Bots, Feuer, Scheune und den Zustand nach dem Abend. Züge: `p<Handplatz><Ziel>` (mit `~` für das Fährhaus), `s<von><nach>` für Sentas Schieben, `rad`, `saat`, `zahl`. `misch` ist die Reihenfolge, in der die Ablage an diesem Morgen unter den Stapel kam.
