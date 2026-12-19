# Unabhängige Prüfung Runde 3 (19.12.2026 nachts, Commit 4d71c0d)

Urteil: "Runden zu flach" und "Aussehen" klar besser, "Karten zu ähnlich" teilweise, "zu leicht" für einen guten Spieler nicht. Der Prüfer hat alle drei Handläufe im ersten Versuch gewonnen (Berta/Bauern, Hedda/Schmiede, Ilse/Jäger; Dorf nie unter 10) und würde die Fassung so nicht zeigen. Protokolle grün (`TESTS OK 1298/1298`, `SIM OK laeufe=100 bots=4`), Zufallslauf 178 Kämpfe ohne Kartenfehler, Durchlauf `fehler=0`.

## Regeln und Balance (MUSS)

1. **Zu leicht.** Ein aufmerksamer Mensch gewinnt die Grundstufe geschätzt in drei von vier Läufen. Die 35 % des starken Bots sagen darüber nichts.
2. **Phasenwechsel im eigenen Zug** streicht die angesagte Handlung des Hauptgegners. Gezielt nutzbar, Hauptgegner dadurch geschenkt (0 bis 8 Dorfschaden).
3. **Hauptmann geschenkt** (0 bis 2 Dorfschaden), Raubritter dagegen eine faire Wand (20 Dorf, 2 Wunden).
4. **Berta dominant:** Ablösen-Ketten, 1 Kraft gleich 4 bis 7 Schaden plus neuer Körper. Endlosschleife Oswin, zwei Rückzug, Berta bei dünnem Stapel (200 Zyklen). Rückzug+ bringt netto 1 Kraft je Zyklus.
5. **Abtritts-Ziehen am Rundenende verpufft:** gezogene Karte wird im selben Rundenende abgeworfen (`core/kampf_runde.gd`, `beenden()` ruft `Schicht.rundenende` vor dem Abwerfen). Betrifft Lene, Oswin, Ottilie, Gesindehaus.
6. **Abschnitt 2 schwächer als Abschnitt 1:** Stellrad nur für Abschnitt 1 (`content/zahlen.json`, `abschnitt_staerke`); Wölfe 5/6 in Reihe 2 bis 4, 2/4 in Reihe 5 bis 8.
7. **Derselbe harte Gegner zweimal im Lauf** (`core/weg.gd` 104 bis 127). Fünf Begegnungen je Abschnitt wiederholen sich schnell.

Sollte: Wachturm zu stark (freie Runden, auch gegen harte Gegner). Markierung ohne Deckel und Verfall. Ilse markiert gegenüber, schießt aber auf den Schwächsten. Erdwall überschreibt Esse (`core/kampf.gd`, `_setze_mensch`: Zuweisung statt Addition). Stufe 3: Handkarte zeigt Ausdauer 2, Feld 1. Verwundete als Opferblocker: Wunde kostet fast nichts, Tod spart Essen und dünnt aus. Aufwertungen auf Kosten 0 (Sturmglocke+, Durchhalten+, Zeichen geben+). Übungsplatz. Oswin bei 0 Kraft unspielbar, obwohl er sich bezahlt. Trommler lässt Frostriesen mit sichtbarem Zähler 2 noch in derselben Runde zuschlagen. Feierabend hängt an der Bahnreihenfolge (Berta in Bahn 0 löst 0-mal aus, in Bahn 2 zweimal). Beute nicht zur Familie gewichtet: Jäger kamen in einem ganzen Lauf nie, Familie war nie ein Grund abzulehnen (Oswin, Yrsa, Bolko, Kuno, Berta in jedem Stapel gut). Kriegsrat bei voller Hand, Jagdhütte und Schänke außerhalb der Familie nutzlos. Ereignis "Die kalte Nacht" nur Kosten. Mahlzeit: Deckel, keine Gefahr; "jeden Menschen nehmen" 50 % gegen 45 % normale Wahl.

## Bildschirm (MUSS)

8. **Erbe in der Bahn unsichtbar** (`bahnen[i].erbe` wird in `spiel/ui` nirgends gelesen).
9. **Häuserzeichen überlappen den Kampftitel** ab drei Häusern.
10. **Wappen statt Figuren stören deutlich** (Eiswolf, Winterkrieger, Söldner, Wilderer zuerst).

Sollte: Hand mit acht Karten schneidet Texte und Werte ab. Stufe im Lauf nicht sichtbar. Familie nur als Farbband ohne Namen, Familienzähler in der Kopfleiste winzig. Haus-Tafeln schlicht. Anheben beim Darüberfahren nicht belegt (Bild 03 gleich 02). Zähler beim Getrommelten sofort richtig zeigen.
