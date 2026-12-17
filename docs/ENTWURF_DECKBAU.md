# Deckbau · Warum sollte ich dieselbe Person noch einmal entdecken?

Entwurfsrunde 6 · Stufe 3 · [Stand 546417e](https://github.com/fued1011/handvoll/tree/546417e02b5bee946a85e087328a37f51a03f6bf) · Keine Änderung am Spiel

**Empfehlung:** Die erste dauerhafte Entwicklung eines Menschen soll seine Aufgabe im Stapel verändern können. Die freie Ausbildung bleibt zum Kombinieren. Ein weiteres Berufssystem würde ich vorerst weglassen. Die erste Probe braucht nur Ilse, einen Knecht und bekannte Lagen.

## 1. Was in den drei Partien passiert ist

| Lauf | Angebote zum Zuzug | Angenommen | Unterschiedliche Besondere im Angebot | Erstmals alle 16 gesehen | Angebote mit ausschließlich bekannten Gesichtern im selben Lauf |
|---|---:|---:|---:|---|---:|
| [15:38](../proben/lauf_2026-12-15T15-38-15.jsonl) | 7 | 7 | 14 | Niederlage an Tag 12 | 1 |
| [16:25](../proben/lauf_2026-12-15T16-25-44.jsonl) | 11 | 11 | 16 | Tag 16 | 3 |
| [19:43](../proben/lauf_2026-12-15T19-43-54.jsonl) | 12 | 12 | 16 | Tag 15 | 4 |

Angebote enthalten auch die beiden Startwahlen. Ein gesehenes Porträt beweist keine verstandene Fähigkeit. Drei verschiedene Versionen, ein Spieler. In den ersten beiden Aufzeichnungen fehlen die später eingeführten Kerben und der Platztausch.

### Was im jüngsten aufgezeichneten Jahr funktioniert hat

Nach den beiden Startwahlen kamen zehn weitere Menschen. Fünf ersetzten Einfache, fünf vergrößerten die Siedlung. Am Ende lebten 13 Personen, davon drei Meister. Der aktive Stapel bestand somit aus zehn Menschen, darunter nur noch ein Einfacher. Zu Beginn waren sechs von acht einfach. **Der Stapel hat sich personell stark verändert.** Der Tausch ist ein funktionierender Hebel für Größe und Zusammensetzung. Beibehalten.

Yrsa und Ilse waren die beiden ersten Entscheidungen. Sie wurden 19 und 18 Mal selbst ausgespielt. Hedda und Berta wurden jeweils am Tag ihres Zuzugs Meisterinnen, ohne vorher einen eigenen Zug zu machen. Das ist eine eigene sinnvolle Verwendung eines Neuzugangs. Eine Statistik, die nur direkte Einsätze zählt, übersieht sie.

### Wo Entscheidungen wenig zurückgaben

- 14 Kerbenwahlen. Fünfmal Kampf für Yrsa, viermal Kampf für Ilse, zweimal Arbeit für Oswin, einmal Arbeit für eine Tagelöhnerin, je einmal Kampf und Arbeit für Bolko. Neun Entscheidungen verstärkten dieselbe Eigenschaft der beiden Startkarten. Der große Treffer gegen das Winterheer ist ein guter Grund, solche Spezialisierung weiter zu ermöglichen.
- Die alte Ausbildung Kräftig stand elfmal zur Wahl und wurde neunmal gewählt. Das korrigiert die Angabe „zehnmal“ in der historischen Zusammenfassung. Kräftig ist auf dem untersuchten Hauptstand bereits durch Zäh ersetzt. Die alten Zahlen begründen keine weitere Abschwächung.
- Berta erhielt Kräftig und wurde vor ihrem ersten eigenen Einsatz Meisterin. Wenzel erhielt Fleißig, wurde danach nur beim Bau der Werkstatt eingesetzt und wurde anschließend selbst Meister. Fleißig verstärkt Arbeit, keinen Bau. Ein Meister gibt seine Handlung weiter, seine persönlichen Ausbildungen bleiben bei ihm. Seine Werkstatt kann trotzdem sehr gut gewesen sein.
- An Tag 23 kam Ottilie hinzu. Sie war am Morgen von Tag 24 auf der Hand, kam aber nicht zum Einsatz. Nach Oswins letzter Kerbe an Tag 23, Runas letzter Ausbildung und Ilses letzter Kerbe an Tag 24 folgte jeweils kein eigener Einsatz mehr. Eine Auszeichnung darf noch schön sein. Eine taktische Wahl unmittelbar vor Schluss braucht einen erkennbaren Nutzen.
- Es gab 69 protokollierte Auswahlereignisse im letzten Lauf, davon 14 für die Ausbildung und 14 für den Empfänger. Das sind keine 69 voneinander unabhängigen strategischen Entscheidungen. Eine weitere dauerhafte Auswahlebene müsste deshalb vorhandene Klicks ersetzen.

## 2. Wie weit helfen 31 statt 16 Menschen?

Die bisherige Rechnung über drei Mitglieder einer Lebensweise beantwortet eine andere Frage. Hier geht es um neue Gesichter über mehrere Jahre. Modell: Pro Angebot drei zufällige unterschiedliche Menschen aus dem verbliebenen Vorrat. Einer wird angenommen und aus dem Vorrat entfernt. Ungewählte bleiben verfügbar. Verschiedene Jahre sind unabhängig.

| Vorrat | Angebote pro Jahr | Neue Gesichter im ersten Jahr | Erstmals im zweiten | Erstmals im dritten | Bestimmte Person im ersten Jahr mindestens einmal angeboten |
|---|---:|---:|---:|---:|---:|
| 16 | 12 | 15,89 | 0,11 | <0,01 | 99,3 % |
| 31 | 12 | 24,32 | 5,24 | 1,13 | 78,4 % |
| 31 | 10 | 21,83 | 6,46 | 1,91 | 70,4 % |
| 31 | 8 | 18,79 | 7,40 | 2,92 | 60,6 % |

Für eine bisher nie angebotene Person ist die Wahrscheinlichkeit, auch in Angebot i leer auszugehen, gleich 1 − 3/(N−i), beginnend bei i = 0. Das Produkt über alle Angebote ist q. Im dritten Jahr erstmals sichtbar sind im Mittel N × q² × (1−q) Personen. Keine Prognose der gespielten Stunden. Wer häufig verzichtet oder Angebote gezielt beeinflusst, verändert die Rechnung.

**Konsequenz:** Die zusätzlichen Menschen sind sinnvoll. Selbst bei 31 sieht der Spieler unter denselben Bedingungen im dritten Lauf im Mittel nur ein neues Gesicht. Ich würde ihm deshalb keine beliebten Zuzüge wegnehmen, nur um Porträts länger zurückzuhalten. Die wichtigere zweite Entdeckung ist eine andere Verwendung derselben Person. Weitere Menschen danach priorisieren, ob sie mehrere solche Verbindungen eröffnen.

## 3. Drei Wege für die Entwicklung einer Karte

| Modell | Vorteil | Risiko |
|---|---|---|
| A · Kerben für +1, allgemeine Ausbildungen, mehr Menschen | Bestehende Regeln, starkes Wachstum, geringe Leselast | Dieselbe Startperson kann in mehreren Läufen immer dieselbe Aufwertung erhalten. |
| B · Jeder erreicht nach drei Abschlüssen eine persönliche Wahl zwischen zwei Fähigkeiten | Deutlich andere Varianten jedes vertrauten Gesichts | Belohnt vor allem Menschen, die ohnehin abschließen. Berta oder Wenzel können wichtige Vorarbeit leisten und trotzdem leer ausgehen. Viele Texte auf einmal. |
| C · Eine persönliche Entwicklung als Angebot bei der bestehenden Ausbildung, Kerben weiter für Zahlen | Der Spieler kann auch Helfer entwickeln. Rollen lassen sich ohne neuen Aufstiegsdialog ausprobieren. | Die vorhandenen Ausbildungsmöglichkeiten werden schwerer vergleichbar. Eine überlegene persönliche Wahl kann generische Ausbildungen verdrängen. |

**Empfehlung für die erste Probe: C.** Beim Wanderhändler oder nach der Saisonprüfung gibt es wie bisher eine Ausbildung. Zwei zufällige allgemeine Lehren und ein persönliches Angebot für ein konkret benanntes Mitglied. Ein allgemeines Angebot bleibt frei zuweisbar. Beim persönlichen Angebot ist der Empfänger fest. Es erscheint nur eine ausformulierte Variante, keine weitere Unterauswahl. Der Spieler bekommt genau eine Belohnung.

Im ersten Versuch das Angebot fest vorgeben. Im späteren Lauf kommen nur lebende Nichtmeister ohne persönliche Entwicklung infrage. Unter ihnen zuerst jene berücksichtigen, die in dieser Jahreszeit noch kein persönliches Angebot hatten. Sind keine geeignet, wieder drei allgemeine Ausbildungen. Dieselbe Person kann weiterhin unterschiedliche allgemeine Lehren erhalten. Die persönliche Variante wird auf der Karte in den vorhandenen Fähigkeitstext integriert. Zunächst kein zusätzlicher Berufsname und kein neuer Erfahrungsbalken.

**Fairer Vergleich:** Im Kontrollfall Flink, Vorarbeiter und Wehrhaft anbieten. In der Variante die ersten beiden beibehalten, den dritten Platz einmal mit Ilses erster und einmal mit ihrer zweiter Variante besetzen. Danach in einer zweiten Serie einen anderen Platz ersetzen. Sonst würde ein unbeliebtes verschwundenes Angebot als Erfolg der neuen Regel missverstanden.

## 4. Dieselbe Ilse kann zwei gegensätzliche Aufgaben bekommen

Heute hat Ilse 3 Kampf, 1 Arbeit und gibt drei Essen zusätzlich, wenn sie selbst eine Gefahr abschließt. Ihre beiden vorgeschlagenen Spezialisierungen **ersetzen** diesen Zusatzeffekt. Der Grundlohn der Gefahr bleibt bestehen. Wer die bisherige Rolle mag, darf eine der allgemeinen Lehren nehmen.

| Angebot | Kartentext | Was ich am Tisch suche |
|---|---|---|
| Ilse · Treiberin | „Eröffnet Ilse eine Gefahr und erledigt sie dabei nicht, erhält der nächste andere Mensch dort +3 Kampf.“ | Eine große unberührte Gefahr und einen guten zweiten Einsatz. |
| Ilse · Versorgerin | „Erledigt Ilse eine Gefahr, erhältst du 3 Essen und zusätzlich 2 Essen je anderem Menschen, der heute dort geholfen hat.“ | Mehrere kleine Helfer und einen Rest, den Ilse noch selbst schafft. |

**Fester Tisch.** Drei Handlungen übrig. Wölfe 6, Fischgrund 4, Fremder 3. Ilse 3/1, Knecht 2/1, Tagelöhnerin 1/2, Runa 2/1. Keine weiteren Effekte auf heutige Werte. Die Wölfe geben ein Essen. Für den Fremden zählt der höhere Wert. Runas Einfluss auf morgen bleibt in der heutigen Rechnung unbewertet.

- **Treiberin:** Ilse eröffnet mit drei. Die Tagelöhnerin zählt mit dem Bonus vier und erledigt die Wölfe. Die Rettung des Fremden ist mit den beiden übrigen Personen in nur einer Handlung nicht mehr möglich. Dieses Beispiel zeigt die Grenze eines scheinbar guten Bonus.
- **Versorgerin:** Knecht und Tagelöhnerin bringen die Wölfe auf drei. Ilse schließt ab. Ein Grundlohn plus drei plus zweimal zwei ergibt acht Essen. Alle Handlungen sind verbraucht.
- **Kontrollfall Wehrhaft auf Ilse:** Tagelöhnerin bereitet mit einem Punkt vor, Ilse schließt mit fünf ab. Vier Essen, eine Handlung übrig. Mit dem Knecht lässt sich noch ein Essen holen.

**Gegenprobe mit einem anderen vierten Menschen.** Runa durch Oswin 1/3 ersetzen. Nun kann die Treiberin in zwei Einsätzen die Wölfe beseitigen und Oswin rettet mit dem dritten den Fremden. Wehrhaft kann dasselbe und liefert hier mehr Essen. Das ist ein Einwand gegen die Treiberin. Allein eine anders aussehende Zugfolge reicht nicht.

**Wo die Treiberin tatsächlich etwas eröffnet.** Wölfe mit acht statt sechs Restpunkten, zwei Handlungen, Ilse und Knecht. Ilse eröffnet mit drei, der Knecht zählt fünf. Wehrhaft auf Ilse und der Knecht kommen zusammen nur auf sieben. Bei acht Punkten ist die neue Rolle entscheidend. Bei sechs ist die gewöhnliche Lehre häufig besser. Bei Hunger wird Versorgerin attraktiv. Kein Anspruch auf allgemeine Balance.

**Der Partner macht den Unterschied.** Sieben Restpunkte, eine Gefahr, noch zwei Handlungen, Ilse und Ottilie. Treiberin bringt sie auf vier, Ottilie schafft mit 1 + 3 den Abschluss und erstattet die zweite Handlung. Wehrhaft auf Ilse bringt beide zusammen nur auf sechs. Steht ein dritter Mensch bereit, bleibt ihm jetzt eine Handlung. Damit hat sich auch der Wert einer zukünftigen Rekrutierung verändert.

**Sonderfälle für eine spätere Umsetzung:** Treiberin setzt einmal je Gefahr und Tag eine Marke. Andere Aufgaben dazwischen sind erlaubt. Dieselbe Person erneut zählt nicht als anderer Mensch. Am Abend verfällt die Marke. Versorgerin zählt unterschiedliche Personen einmal, auch wenn Berta sie zurückholt. Geliehene Meisterhandlungen, Kopien und Lehrfeuer geben zunächst nur die ursprüngliche Fähigkeit weiter. Die Karte muss das bei der Meisterwahl zeigen. Wenn Original und persönliche Rolle widersprüchlich würden, gilt die persönliche Rolle nur beim eigenen Einsatz.

## 5. Was wird aus den einfachen Menschen?

Eine persönliche Variante für den Knecht kann zuerst mit denselben Regeln getestet werden. Im Kontrollfall ist sein Austausch sinnvoll. In der Gegenprobe hat er eine Aufgabe, die der neue Mensch vielleicht nicht leisten kann.

| Angebot | Wirkung als Entwurf | Konflikt beim Zuzug |
|---|---|---|
| Knecht · Gehilfe | „Setzt du ihn als Zweiten an einer Lage ein, kostet er keine Handlung.“ | Falk möchte häufig selbst der zweite Mensch sein. Gegen große Lagen kann der Knecht Falk den Weg trotzdem bereiten, weil Falk auch als Dritter doppelt zählt. |
| Tagelöhnerin · Sammlerin | „Bleibt sie abends auf der Hand, erhältst du vor der Mahlzeit 2 Essen.“ | Heute zwei Arbeit einsetzen oder sie sicher zurückhalten und eine Handlung sparen? Wenn Liegenlassen immer besser ist, auf ein Essen senken oder nur bei unvollendeter Arbeit auslösen. |

Beide bleiben beim Tausch als Einfache erkennbar und ersetzbar. Vor dem Bestätigen steht die verlorene Fähigkeit neben der neuen Karte. Ein ausgebildeter Knecht bekommt kein kostenloses Upgrade beim Austausch. Ein persönliches Talent darf keinen Menschen unkündbar machen.

## 6. Was bleibt, was wird vereinfacht?

| System | Eindeutige Aufgabe | Nächster Schritt |
|---|---|---|
| Zuzug | Neue Handlung in den Stapel holen | Zwei Startwahlen und Tausch behalten. Eigenen Stapel und künftigen Platz des Neuen bei der Auswahl zeigen. |
| Kerben | Leistungswerte wachsen durch Abschlüsse | Im Vergleich unverändert lassen. Später freiwillig „weitere Kerben genauso“ mit umstellbarer Wahl testen. Niemals den zweiten Wert automatisch erzwingen. |
| Allgemeine Ausbildung | Eine Regel von außen mit einem beliebigen Menschen kombinieren | Erhalten. Bei Fleißig unmissverständlich „Arbeit, kein Bau“. |
| Persönliche Entwicklung | Eine bekannte Rolle verändern | Eine bestehende Auswahl ersetzen. Maximal eine persönliche Variante pro Mensch. |
| Beruf | Derzeit kein eigener Bedarf neben der persönlichen Entwicklung | Bereits entworfene Rollen als Karten oder Varianten nutzen. Kein vierter Fortschrittsweg. |
| Meister | Eine Handlung verlässlich machen und dafür die Person aus dem Stapel nehmen | Vor der Wahl den genauen übertragenen Effekt sowie ruhende persönliche Verbesserungen zeigen. |
| Lehrfeuer | Vorübergehende Flexibilität über Nacht | Eigener späterer Versuch. Im ersten Vergleich ausgeschaltet. |

**Beispiel für die Meisterwahl:** „Wenzel verlässt den Stapel. Die Werkstatt lässt dich zwei Menschen ziehen. Fleißig bleibt bei Wenzel und erhöht die Arbeit des eingesetzten Menschen nicht.“ Ziel ist ein informierter Verzicht. Eine automatische Erstattung würde erlauben, jede Lehre bis zum Meisterwechsel kostenlos zwischenzuparken.

**Letzter Tag:** Ein frisch angebotener Mensch kann beim Tausch in die Hand kommen. Eine neue Ausbildung kann bei einer Rückkehr durch Berta relevant werden. Also keine pauschale Sperre im Winter. Wenn die Tagesregel nach Bolko bereits geschlossen ist und kein eigener Einsatz mehr folgen kann, Änderungen als freiwillige Würdigung im Ergebnis bündeln. Nahrung, Zuzug, Verletzungen und Abendfolgen dabei weiterhin korrekt behandeln. Für den ersten Versuch bleibt das nur ein Hinweis.

## 7. Ab wann trägt der Ansatz?

1. Drei feste Ausbildungssituationen nach Abschnitt 4. Erst eine Wahl zeigen, dann zwei Tage mit derselben Karte. Eine davon bewusst mit anderem Nahrungsbedarf. Keine Vorgabe, welche Option besser sein soll.
2. Dieselbe Zuzugswahl einmal mit gewöhnlichem Knecht und einmal mit Gehilfe. Beobachten, ob der Spieler einen anderen Menschen tauscht, die Siedlung vergrößert oder das Angebot ausschlägt.
3. Danach sechs Tage mit identischen Angeboten und zwei unterschiedlichen Entwicklungen. Aufzeichnen, wer eröffnet, wer abschließt, wie häufig der Effekt ausgelöst wurde, ob sich ein Weg geändert hat und welche Ausbildung im Meister verschwindet. Neuzugang, Ziehung, Einsatz und tatsächliche Auslösung separat protokollieren.
4. Eine neue Variante streichen, wenn sie eine alte in allen getesteten Fällen schlägt oder praktisch nie bewusst gewählt wird. Erst weitere Menschen ausarbeiten, wenn dieselbe Person in zwei Läufen eine erkennbar andere Zugfolge oder Zuzugsentscheidung erzeugt. Ein Zahlenbonus darf trotzdem die richtige Wahl sein.

[Auswertung mit Python 3](stapelprobe.py) · Im Repository mit `python3 docs/stapelprobe.py` ausführen. Die Aufzeichnung identifiziert gleichnamige Einfache nicht zuverlässig. Einsatzfolgen werden daher nur für eindeutig benannte Besondere ausgewiesen. Ein späterer Einsatz belegt keine tatsächliche Aktivierung. Die festen Tische sind Handrechnungen, keine Godot-Läufe.
