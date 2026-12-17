# Versuch · Sommer, Herbst und fünf Zahlenproben

16.12.2026 · [Spielblatt Sommer und Herbst](KAPITEL_SOMMER_HERBST.md) · Regelstand aus [ENTWURF_DRUCK.md](ENTWURF_DRUCK.md) · Tabellen in [kapitelsim/ergebnisse/](kapitelsim/ergebnisse/sommer_herbst.md)

Nur Rechenmodell, derselbe Sucher mit drei Plänen. `./sim test` meldet `TESTS OK 166/166`, davon 16 neue Prüfungen für die Regeln aus Sommer und Herbst. Kein Godot-Code, keine menschliche Probe, keine Abnahme.

## 1 · Urteil

**Sommer und Herbst stehen als Spielblätter und sind gerechnet. Einzeln kann man sie nicht verlieren, und das lässt sich an einzelnen Kapiteln auch nicht mehr beheben.** Jedes Kapitel beginnt gesund und dauert acht Tage. Was ein Jahr gefährlich macht, sind die Schäden, die man mitnimmt: Wunden, Tote, fehlender Vorrat, verpasste Häuser. Das messen vier getrennte Kapitel nicht. **Der nächste Schritt muss das zusammenhängende Jahr im Modell sein.**

Was die Kapitel einzeln zeigen:

- **Der Sommer hat jetzt eine echte Wegwahl.** In 148 von 252 Dörfern ist die Schlucht besser, in 104 der Talweg. In der ersten Fassung war die Schlucht in 234 von 252 Dörfern schlechter.
- **Der Herbst hat noch keine.** Der Deich ist in 143 von 144 Dörfern die schlechtere Wahl. Sein Lohn, die Deichmühle, zählt erst im Winter, und den sieht das Modell in einem einzelnen Kapitel nicht.
- **Die Pläne trennen sich deutlich.** "Baugewinn zuerst" holt im Sommer 3,8 von 5 dauerhaften Gewinnen, "Versorgung zuerst" 2,8. Im Herbst 4,1 gegen 3,2 von 6. Dafür nimmt Baugewinn im Herbst doppelt so viele Wunden mit (2,0 gegen 1,0).
- **Das Feuer ist in beiden Kapiteln fast wertlos** (9 bis 12 Menschen, 100 % überlebt mit und ohne). Sein Wert zeigt sich erst, wo Niederlage möglich ist.

## 2 · Die Kapitel in Zahlen (zweite Fassung, Start gemischt)

| | Sommer | Herbst |
|---|---:|---:|
| Läufe | 6 768 | 4 992 |
| überlebt, alle Pläne | 100 % | 100 % |
| dauerhafte Gewinne (Versorgung / Baugewinn / Schonung) | 2,84 / 3,76 / 3,07 von 5 | 3,18 / 4,12 / 3,56 von 6 |
| Wunden aus Gefahren je Kapitel | 0,35 / 0,45 / 0,34 | 0,99 / 1,98 / 1,60 |
| Hungerwunden | 0,00 bis 0,06 | 0,00 |
| Tote | 0,00 | 0,00 |
| Essen am Ende | 7,5 / 5,9 / 5,1 | 4,7 / 3,4 / 2,6 |
| Prüfung bestanden | Ritter am Weg 82 bis 90 %, am Speicher 26 bis 33 % | Belagerung 42 bis 50 %, Tor 28 bis 47 % |

**Sommer, einzelne Gewinne:** Sägewerk 51 bis 79 %, Karawane mit Tanzboden 35 bis 46 %, Brücke 41 bis 79 %, Treck 66 bis 95 %. Die zweite Rittergruppe bleibt meist stehen. Das Modell gewichtet Essen am Kapitelende schwach, ein Mensch würde seinen Wintervorrat eher verteidigen.

**Herbst, einzelne Gewinne:** Heilhaus und Kräuterfrau immer (100 %), Gestrandete je nach Plan 5 bis 71 %, Deichmühle 34 bis 49 %. Dass das Heilhaus immer gelingt, heißt: Das kranke Dorf ist zu leicht oder sein Lohn zu selbstverständlich.

**Mit drei Handlungen** (erste Fassung): Sommer 1,1 bis 2,1 Gewinne, Herbst 2,8 bis 3,7, überlebt weiter 99 bis 100 %. Vier Handlungen sind für beide Kapitel die bessere Grundstellung, sonst bleibt vom Sommer wenig übrig.

## 3 · Was die erste Fassung falsch gemacht hat

| Befund | Ursache | Änderung |
|---|---|---|
| Schlucht in 234 von 252 Dörfern schlechter | Gefahr 9 und Karawane 5 an einem Tag waren zusammen nicht zu schaffen (Karawane 7 bis 31 %) | Schlucht 7 und 4. Karawane jetzt 35 bis 46 % |
| Herbst ohne Druck: 0,6 bis 1,4 Wunden, Essen im Überfluss | vier Versorgungsarbeiten für elf Esser | Ernte 6 auf 4, Frost 5/4 auf 6/3, Erntedank 5 auf 4, Start mit zwei Essen, Belagerung 12 auf 14, offenes Tor kostet sechs statt vier Essen |
| Deich in 144 von 144 Dörfern schlechter | sein Lohn wirkt erst im Winter | Deich 6 auf 5. Hilft nicht, siehe Urteil |

## 4 · Fünf Zahlenproben

### Lager im Frühling (drei Handlungen, je 9 072 Läufe)

| Variante | überlebt % (V / B / S) | Ortsgewinne | Hungerwunden |
|---|---:|---:|---:|
| Lager ohne Lohn | 100 / 86 / 93 | 3,7 / 3,6 / 3,3 | 0,98 |
| **Lager gibt 2 Essen** | 100 / 98 / 99 | 3,8 / 3,8 / 3,5 | 0,39 |
| Lager gibt 3 Essen | 100 / 99 / 100 | 3,8 / 3,9 / 3,5 | 0,21 |

**Empfehlung: 2 Essen.** Der Frühling ist das erste Kapitel. Er soll Verzicht lehren, nicht zwei von drei Spielweisen bestrafen. Mit zwei Essen bleibt Hunger spürbar, ohne dass jemand daran scheitert.

### Senta schiebt drei statt zwei Punkte

Frühling: Dörfer mit Senta überleben zu 92 statt 87 %, 3,25 statt 3,11 Ortsgewinne. Winter mit zwölf Menschen ohne Häuser: 76 statt 72 % überlebt, 1,02 statt 0,86 Erfolge, Heer vertrieben 41 statt 32 %. Mit allen Häusern kaum Unterschied (2,58 gegen 2,48). **Empfehlung: 3 Punkte.** Sie bleibt die schwächste zweite Startwahl im Frühling, aber nicht mehr mit Abstand.

### Küche: drei Fassungen (Winter, zwölf Menschen, 240 Paare)

| Fassung | Tage genutzt | Erfolge verloren ohne die Küche | Wunden mehr ohne |
|---|---:|---:|---:|
| Heute: Person zurück und Handlung zurück | 4,8 | +0,87 ± 0,09 | +1,2 |
| Nur die Handlung zurück | 1,1 | +0,12 ± 0,05 | +0,4 |
| **Nur die Person zurück** | 3,0 | +0,70 ± 0,09 | +1,2 |

Die Stärke der Küche steckt in der Rückkehr, nicht in der Handlung. **Empfehlung: nur die Person zurück.** Das ist ein Satz weniger auf der Karte, kostet wenig Kraft und macht die Rückkehr zu einer Entscheidung, weil der zweite Einsatz eine Handlung braucht. Sie bleibt das stärkste Haus.

### Gerberei: drei Fassungen (Winter, zwölf Menschen, 240 Paare)

| Fassung | Tage genutzt | Erfolge verloren ohne die Gerberei | Wunden mehr ohne | Für | Wider |
|---|---:|---:|---:|---|---|
| Heute: Überschuss geht auf die Gelegenheit | 3,2 | +0,01 ± 0,04 | +0,1 | passt zum Namen | ohne messbares Ergebnis |
| Überschuss wird Essen, höchstens 2 | 5,2 | −0,06 ± 0,09 | +1,4 | einfach | noch eine Essensquelle, verdrängt Ilse |
| **Überschuss wird Felle: die Gefahr von morgen beginnt um so viel kleiner, höchstens 3** | 6,0 | **+0,34 ± 0,09** | **+1,5** | verbindet zwei Tage. Heute zu viel Kampf zu schicken ist plötzlich ein Plan | man muss sich eine Zahl bis morgen merken |

**Empfehlung: Felle.** Das ist die erste Hauswirkung, die den morgigen Tisch verändert, und damit genau die Art Entscheidung, die das Gesamtkonzept sucht. Regeländerung, braucht Zusage.

## 5 · Einordnung und Grenzen

- **Einzelne Kapitel können das Jahr nicht mehr prüfen.** Ob der Deich sich lohnt, ob die Schlucht ihre Wunden wert ist, ob das Feuer im Herbst zählt, entscheidet sich im Winter. Dafür braucht das Modell die Übergabe von Menschen, Wunden, Vorrat und Häusern von Kapitel zu Kapitel.
- Der Sommer läuft im Modell mit 9 oder 10 Menschen, der Herbst mit 11 oder 12. Das sind gesetzte Stände.
- Die zweite Fassung ist mit 6 Startwerten (Sommer) und 8 (Herbst) je Zelle gerechnet, die erste mit 15. Die Kapitelmittel sind belastbar, einzelne Dorfvergleiche nicht.
- Vier neue Wirkungen sind als Regel formuliert und im Modell geprüft, aber nicht einzeln auf ihren Wert untersucht: Sägewerk, Heilhaus, Deichmühle, Leihgabe der Zollfrau.
- Derselbe Bot. Er schaut einen Tag voraus und bewertet Vorrat am Kapitelende schwach.

## 6 · Zur Entscheidung

| | Vorschlag | Art |
|---|---|---|
| Lager an Tag 7 im Frühling | gibt 2 Essen | Zahl |
| Senta | schiebt 3 Punkte | Zahl |
| Küche | nur die Person kommt zurück | Regel |
| Gerberei | Überschuss wird Felle für morgen, höchstens 3 | Regel |
| Sommer und Herbst | Spielblatt in der zweiten Fassung als Grundlage | Inhalt |

## 7 · Nächster Schritt

Das Jahr im Modell verbinden: Frühling, Sommer, Herbst und Winter hintereinander mit einem Dorf, das seine Menschen, Wunden, Vorräte und Häuser mitnimmt. Dann messen, wie oft ein Jahr gelingt, wo es scheitert, welche Häuser und Wege sich über das Jahr lohnen und ob verschiedene Gründungen zu verschiedenen Jahren führen. Erst mit diesem Ergebnis lohnt die Planung der Godot-Fassung.
