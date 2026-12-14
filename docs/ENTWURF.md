# Entwurf: der Frühling

Stand: 14.12.2026, Stufe 1, dritte Fassung. Die erste Fassung ist in der unabhängigen Prüfung durchgefallen (Bauer deckelte jede Arbeit allein, keine echte Niederlage, Wunden kostenlos abladbar, unklare Regeln, mehrere reine Zahlenboni). Die zweite hat mit Mängeln bestanden; die blockierenden Lücken und die Niederlage sind hier eingearbeitet. Dieser Entwurf beschreibt genau das, was Stufe 2 baut: sechs Tage, etwa zehn Minuten. Alle Zahlen sind Startwerte ohne Beleg und werden mit Bot-Läufen nachgestellt.

## Kernhandlung

Spiel einen Menschen auf eine Lage. Er senkt die Lage um seine Stärke, und seine Handlung löst aus. Du hast drei Handlungen am Tag und fünf Leute auf der Hand.

## Ein Tag

1. **Morgen.** Auf fünf Leute nachziehen. Drei neue Lagen kommen auf den Tisch: eine Arbeit, eine Gefahr, eine dritte (Bau oder Gelegenheit). Die Gefahren der nächsten zwei Tage liegen sichtbar in der Reihe "Kommt".
2. **Tag.** Bis zu drei Handlungen: nacheinander je einen Menschen auf eine Lage spielen. Vor dem Loslassen zeigt die Lage, auf welchen Wert sie fällt. Arbeit zahlt ihr Essen sofort je gesenktem Punkt. Fällt eine Lage auf null, ist sie erledigt; Gefahren und Gelegenheiten geben dann ihren Lohn.
3. **Feuer.** Ein nicht gespielter Mensch darf ans Feuer. Er bekommt heute keine Wunde, auch nicht durch Hunger, heilt am Abend vor der Zählung und bleibt für morgen auf der Hand.
4. **Abend.** Jede offene Gefahr führt ihre Ansage aus. Wunden verteilt der Spieler selbst unter den Leuten dieses Tages, außer dem am Feuer. Offene Arbeit und Gelegenheiten verfallen. Ein offener Bau und offene Gefahren bleiben mit ihrem gesenkten Wert liegen; eine Gefahr schlägt jeden Abend wieder zu, bis sie erledigt ist.
5. Alle gehen auf die Ablage, außer dem am Feuer. Fehlt beim Ziehen eine Karte, wird sofort die Ablage gemischt, auch mitten am Tag. Reicht auch das nicht, bleibt die Hand kleiner.

Auf dem Tisch liegen höchstens fünf Lagen. Ist kein Platz, entfällt zuerst die dritte Lage des Tages, dann die Arbeit. Die neue Gefahr kommt immer.

## Wunden, Hunger, Niederlage

- **Verwundet:** Der Mensch kann nicht gespielt werden, bis er geheilt ist. Er liegt trotzdem auf der Hand und nimmt dort einen Platz weg.
- **Zweite Wunde:** tot, die Karte ist weg.
- **Hunger:** Nach dem Abend von Tag 3 und Tag 6 isst jeder lebende Mensch ein Essen, egal wo er liegt. Jedes fehlende Essen ist eine Wunde, die der Spieler unter allen lebenden Leuten außer dem am Feuer verteilt.
- **Niederlage:** Nach einem Abend (an Tag 3 und 6 nach dem Essen) sind weniger als sechs Leute spielbar (nach den Messläufen von fünf angehoben, siehe `MESSUNG.md`). Verwundete zählen nicht, außer Yrsa. Der Meister zählt nicht. Der Frühling ist geschafft, wenn die Siedlung Tag 6 so übersteht.
- **Wunden treffen nur Lebende.** Gibt es mehr Wunden als Leute, die eine nehmen können, verfällt der Rest.
- **Wertung für Vergleiche:** 3 Punkte je lebendem Menschen, plus Vorrat, minus 2 je Wunde.

## Die acht Leute am Start

| Name | Stärke | Handlung |
|---|---|---|
| Oswin, Bauer | 3 | Auf einer Arbeit gespielt: zieh einen Menschen nach. (Bis 15.12.2026: nur wenn er sie erledigt. In der Spielprobe nicht als Wirkung erkannt.) |
| Hedda, Schmiedin | 2 | Der Nächste, den du heute spielst, senkt doppelt. |
| Rik, Dieb | 1 | Auf eine Gefahr: senkt sie um 4 statt um 1. Kostet 1 Essen. |
| Yrsa, Berserkerin | 2 | Auf eine Gefahr gespielt, nimmt sie eine Wunde. Verwundet bleibt sie spielbar mit Stärke 5, aber die erste Wunde des Abends trifft dann sie. |
| Tam, Bruder | 2 | Kostet keine Handlung, wenn Jorn heute schon gespielt wurde. |
| Jorn, Bruder | 2 | Kostet keine Handlung, wenn Tam heute schon gespielt wurde. |
| Mila, Kind | 1 | Wiederholt die Handlung des Menschen, der direkt vor ihr gespielt wurde. |
| Gret, Heilerin | 1 | Heilt einen Menschen auf der Hand. Er ist sofort spielbar. |

## Vier Neuankömmlinge (Auswahl eins aus drei)

| Name | Stärke | Handlung |
|---|---|---|
| Bolko, Säufer | 5 | Nach ihm spielst du heute niemanden mehr. |
| Ilse, Jägerin | 2 | Erledigt sie eine Gefahr: plus 3 Essen. |
| Wenzel, Späher | 1 | Zieh zwei Leute nach. |
| Kuno, Wächter | 2 | Kostet keine Handlung. Auf eine Gefahr gespielt, senkt er sie nicht, fängt aber abends eine ihrer Wunden ab. |

## Die Lagen des Frühlings

| Lage | Art | Stärke | Lohn oder Ansage |
|---|---|---|---|
| Acker | Arbeit | 6 | 1 Essen je gesenktem Punkt, höchstens 6 |
| Fischgrund | Arbeit | 4 | 1 Essen je gesenktem Punkt, höchstens 4 |
| Schmiede bauen | Bau | 8 | Fertig: Gebäude Schmiede. Bleibt liegen. Kommt nur einmal |
| Fremder am Waldrand | Gelegenheit | 3 | Erledigt: Neuankömmling, eins aus drei |
| Verlassener Hof | Gelegenheit | 4 | Erledigt: 2 Essen und heute eine Handlung mehr |
| Wölfe | Gefahr | 5 | Abends 1 Wunde. Erledigt: 2 Essen |
| Plünderer | Gefahr | 7 | Abends 2 Wunden. Erledigt: 3 Essen |
| Brand im Lager | Gefahr | 4 | Abends minus 3 Essen; ist der Vorrat kleiner, stattdessen 1 Wunde. Bleibt liegen wie jede Gefahr |
| Räuberhauptmann | Gefahr | 12 | Die Gefahr von Tag 6, sichtbar ab Tag 4. Abends 3 Wunden |

Die Lagen eines Tages haben zusammen 11 bis 21 Punkte, an Tag 6 mit dem Hauptmann 19 bis 26, dazu liegengebliebene Gefahren. Drei Handlungen ohne Kombination schaffen etwa 5 bis 6 Punkte. Der Vorrat startet bei 3. Bei acht Essern braucht der Frühling 16 Essen.

Schmiede: Ist sie fertig, zieht ein unverwundeter Mensch nach Wahl als Meister ein. Er verlässt den Stapel für immer, isst aber weiter mit. Dafür darf der Spieler einmal am Tag einen ausgespielten Menschen doppelt senken lassen.

Ausbildungen gibt es im Frühling nicht. Sie stehen im Leitblatt und kommen frühestens in Stufe 3.

## Regeln für Sonderfälle

| Fall | Regel |
|---|---|
| Reihenfolge beim Ausspielen | Erst steht der Betrag fest (Stärke, bei Rik auf einer Gefahr 4), dann wird verdoppelt, dann wird gesenkt, dann lösen Folgen aus (Lohn, Nachziehen, Wunde) |
| Verdoppeln | Gilt für jeden Betrag, auch für Riks 4. Ein Mensch wird höchstens einmal verdoppelt, auch wenn Hedda und Schmiede zusammenkommen |
| "Der Nächste" | Der nächste ausgespielte Mensch, auch wenn er keine Handlung kostet |
| Mila | Wiederholt die Handlung des direkt zuvor Gespielten mit ihrer eigenen Stärke. Nach Hedda: Mila selbst senkt doppelt, und der Nächste nach ihr auch. Nach Rik auf einer Gefahr: senkt um 4, kostet 1 Essen. Nach Tam oder Jorn: kostet keine Handlung, wenn der andere Bruder schon gespielt wurde. Nach Oswin, Ilse, Wenzel, Gret: deren Handlung. Nach Kuno: kostet keine Handlung, senkt nicht, fängt eine weitere Wunde ab. Nach Yrsa oder als Erste des Tages: keine Wirkung. Nach Bolko kann sie nicht gespielt werden |
| Rik bei leerem Vorrat | Senkt nur um seine Stärke |
| Arbeit und Bau | Ein Bau ist keine Arbeit. Oswins Handlung gilt nur für Arbeit |
| Überschuss | Was über null hinaus gesenkt wird, verfällt |
| Teilweise gesenkte Gefahr | Wirkt abends voll und bleibt mit dem gesenkten Wert liegen |
| Verwundete auf der Hand | Können abends eine zweite Wunde bekommen und sterben daran. Der Spieler entscheidet |
| Zu wenige Leute für die Wunden | Jede Wunde muss verteilt werden, solange jemand außer dem am Feuer da ist |
| Yrsa | Die Wunde aus ihrer Handlung nimmt sie nur, wenn sie unverwundet ist. Wurde sie verwundet gespielt und fällt abends mindestens eine Wunde an, bekommt sie die erste und stirbt. Bleiben alle Gefahren erledigt, passiert ihr nichts |
| Kuno | Fängt eine Wunde der Gefahr ab, auf der er liegt, ohne selbst verwundet zu werden. Das geht auch bei einer liegengebliebenen Gefahr und bei der Wunde des Brands, wenn der Vorrat nicht reicht. Verbranntes Essen fängt er nicht ab |
| Neuankömmling | Kommt auf die Ablage |
| Verlassener Hof und Bolko | Die Zusatzhandlung nützt nichts mehr, wenn Bolko schon gespielt wurde |
| Meister | Zählt beim Essen als lebender Mensch, kann aber nicht verwundet werden. Bekommt er kein Essen, trifft die Wunde einen anderen |

## Warum das Entscheidungen ergibt

- **Etwas bleibt immer liegen.** Drei Handlungen reichen für etwa die Hälfte der Lagen. Liegengelassene Gefahren kommen wieder.
- **Wunden kosten Karten.** Ein Verwundeter blockiert einen Handplatz, bis ein Abend am Feuer oder Gret ihn heilt. Eine Wunde auf Rik oder Mila abzuladen kostet deren Handlung.
- **Reihenfolge baut Tage:** Hedda vor Rik (8 auf eine Gefahr für zwei Handlungen und 1 Essen), ein Mensch auf den Acker und Oswin erledigt ihn (Nachziehen), Jorn dann Tam (zwei Leute für eine Handlung), Mila nach Gret (zwei Heilungen), Bolko nur als Letzter, Ilse braucht den letzten Schlag.
- **Jede starke Handlung kostet:** Rik kostet Essen, Yrsa blutet und stirbt an der nächsten Wunde, Bolko beendet den Tag, Hedda selbst schafft wenig, der Meister isst weiter und fehlt auf der Hand.
- **Zufall kommt vor der Entscheidung:** Hand und Lagen liegen offen, Gefahren sind zwei Tage vorher sichtbar, und das Feuer hält eine Karte für morgen.

## Bekannte Schwächen

- "Hedda vor dem Stärksten" bleibt eine naheliegende Faustregel. Ob Ziele, letzter Schlag und Kosten genug dagegenhalten, müssen die Bots zeigen.
- Kuno kostet nichts und könnte unter den Neuankömmlingen immer die beste Wahl sein.
- Essen ist nach der Papierrechnung des Prüfers eher zu locker: eine Handlung am Tag auf Arbeit reicht. Dann kostet auch ein größerer Stapel kaum etwas. Stellschrauben: Vorrat, Ackerwert, Essen je Mensch.
- Nachziehen (Oswin, Wenzel) ist wenig wert, solange Handlungen knapper sind als Karten. Es hilft vor allem, wenn Verwundete Handplätze blockieren.
- Ilse und Yrsa verändern nicht, was der Nächste kann. Sie hängen an Reihenfolge nur über den letzten Schlag und das Risiko am Abend.
- Faustregel in Sicht: Gefahr ganz oder gar nicht, Rest auf Arbeit, Verwundeten ans Feuer.
- Zwölf Handlungen sind zwölf Zeilen, die ein Neuling lesen muss. Yrsa und Kuno haben die längsten.

## Was bewusst fehlt

Drei Werte je Mensch, feste Orte, Sommer bis Winter, Ausbildungen, weitere Gebäude, Beziehungen außer den Brüdern, Fortschritt zwischen Läufen, Ton über einfache Geräusche hinaus.

## Der kleinste Versuch, der den Entwurf widerlegt

Bot-Läufe über die Regelschicht, je 200 mit festem Startwert, drei Bots: zufällig, gierig (stärkster Mensch auf die größte Gefahr, ohne Reihenfolge zu beachten) und rechnend (probiert alle Reihenfolgen und Ziele des Tages und wählt nach der Wertung).

| Messung | Widerlegt, wenn |
|---|---|
| Anteil geschaffter Frühlinge und mittlere Wertung je Bot | Der gierige Bot liegt nah am rechnenden: Reihenfolge ist egal. Oder alle schaffen es fast immer: keine Gefahr |
| Anteil der Tage, an denen beste und zweitbeste Wahl nah beieinander liegen | Kleine Minderheit: der Tag ist offensichtlich |
| Häufigste Eröffnung des rechnenden Bots an Tag 1 | Fast immer dieselbe |
| Tag, an dem Läufe scheitern | Häufung an einem einzigen Tag |
| Tote je Lauf und wie oft der Räuberhauptmann erledigt wird | Fast nie Tote, oder der Hauptmann fällt fast immer oder fast nie |
| Wie oft jede Handlung gespielt und jeder Neuankömmling gewählt wird | Einer fast nie oder fast immer |

Danach spielt der Auftraggeber zehn Minuten. Die Zahlen zeigen nur, ob das Spiel kaputt oder einseitig ist. Ob es trägt, entscheidet er.
