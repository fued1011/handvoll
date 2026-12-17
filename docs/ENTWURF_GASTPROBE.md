# Wen lässt du weiterziehen?

Entwurfsrunde 10 · 16.12.2026 · [Seltenheiten](ENTWURF_SELTENHEITEN.md) · [Jahreslauf](ENTWURF_JAHRESLAUF.md)

**Marit kann Ilse holen und dabei selbst mitarbeiten.** Gerade wenn Essen fehlt, kann die Wirtin deshalb die bessere Jägerin sein. Die spannendste Entscheidung entsteht erst, wenn ich weiß, wofür ich den Gast morgen noch brauchen könnte.

## Papierprobe am Sommerdeich

Drei Einsätze. Die vier genannten Menschen liegen offen. Nimm eine fünfte Person dazu. Schließe Gefahr und Arbeit heute ab. Vor jeder neuen Zeile alle Karten zurücklegen. Die offene Hand beim Zuzug ist eine Versuchsanordnung. Im Jahreslauf kennt man gewöhnlich nur die Aussichten auf den nächsten Ort.

| Zur Wahl | Kampf / Arbeit | Fähigkeit |
|---|---|---|
| Ilse | 3 / 1 | Schließt sie die Gefahr, erhältst du drei Essen. |
| Berta | 0 / 2 | Nimm die zuletzt gespielte Person zurück. Ein erneuter Einsatz kostet wie üblich. |
| Marit | 1 / 2 | Beim Ausspielen darfst du einmal pro Begegnung eine der beiden abgelehnten Frauen auf die Hand holen. Sie geht am Abend. |

Knecht 2 / 1. Hedda 2 / 2 verdoppelt den nächsten Einsatz. Falk 3 / 0 zählt auf einer bereits bespielten Gefahr doppelt. Kuno 1 / 1 kostet auf Gefahr keinen Einsatz, auch bei null übrigen Einsätzen. Alle beginnen gesund. Keine Gebäude oder Ausbildungen.

| Runde | Neben zwei Knechten liegen aus | Gefahr | Arbeit |
|---|---|---:|---:|
| A | Hedda und Falk | 15 | 2 |
| B | Kuno und Falk | 13 | 2 |
| C | ein dritter Knecht und Hedda | 6 | 4 |
| D | Kuno und Falk | 6 | 4 |

Erst selbst legen. Bei C und D vor dem ersten Zug den gewünschten Gast benennen. Danach dieselben beiden Aufgaben mit sichtbaren Seltenheiten in umgekehrter Reihenfolge einer zweiten Gruppe geben. Festhalten, welche Person jemand zuerst nimmt, ob der Plan gelingt und wann die Gastwahl klar wird.

## Die eigentliche Begegnung · zwei Tage, ein Besuch

Für diese separate Probe liegt Marit bereits im Dorf. Ilse und Berta sind die Gäste. An beiden Tagen dieselbe vorbereitete Hand aus zwei Knechten, Kuno, Falk und Marit. Die Wiederholung isoliert den Wert des Besuchs. Im Spiel müsste die Vorschau zeigen, welche Menschen morgen tatsächlich erreichbar sind.

**Heute** drückt die Herde gegen den Damm. Gefahr 9, Arbeit 2. Schaffst du beides, steht der Damm. Schließt Ilse die Gefahr, nimm drei Essen extra. **Morgen** kommt die Flut. Gefahr 6, Arbeit 4. Schaffst du beides, erhältst du die Mühle. Die morgigen Zahlen und der Gewinn liegen schon heute offen aus.

Spiele zweimal. Beim ersten Mal fehlt für das Abendessen heute genau der Bonus von Ilse, sonst bekommt ein Bewohner eine Wunde. Beim zweiten Mal reicht der Vorrat. Die Mahlzeit ist eine gesetzte Konsequenz dieser Papierprobe. Die Wunde trifft hier eine Person außerhalb der vorbereiteten Hand. Beobachte, ob der Spieler vor dem Ruf nach Ilse auf morgen schaut und ob sich sein Entschluss ändert. Eine bewusst in Kauf genommene Wunde für die Mühle ist ein gültiger Plan.

---

## Auflösung für die Spielleitung

- **A · Ilse** eröffnet mit 3 auf der Gefahr. Hedda erledigt die Arbeit. Falk trifft auf eine bespielte Gefahr und bekommt Heddas Verdopplung dazu. 3 + 12 ergeben 15. Ilse bringt hier kein Extraessen.
- **B · Berta** lässt Kuno und Falk vorlegen. Sie erledigt die Arbeit und holt Falk zurück. 1 + 6 + 6 ergeben 13. Marit würde den Einsatz verbrauchen, den Falk für seine Rückkehr braucht.
- **C · Marit ruft Ilse.** Marit und Hedda leisten je 2 Arbeit. Ilse schließt mit 6 ab und bringt Essen.
- **D · Marit ruft Berta.** Beide leisten je 2 Arbeit. Kuno eröffnet kostenlos und Falk schließt ab. Bertas Rückruf ist hier entbehrlich. Der Gast überzeugt allein durch seinen Arbeitswert. Das ist ein Warnzeichen, falls wir eigentlich besondere Fähigkeiten entdecken wollen.

**Zwei Tage** · Heute kann Marit die Arbeit erledigen. Kuno, Falk und die gerufene Ilse schaffen 1 + 6 + 3 und holen den Essensbonus. Morgen fehlt dann Berta für D. Wer spart, spielt heute Knecht, Falk und Kuno auf die Gefahr (2 + 6 + 1) und Marit ohne Besuch auf die Arbeit. Morgen ist die Mühle erreichbar. Ein automatischer Aufruf beim Ausspielen würde genau diesen Plan zerstören.

## Gegenrechnung

[Papiermodell ausführen](gastprobe.py) mit `python3 docs/gastprobe.py`. Alle 28 Viererhände aus Knecht, Tagelöhnerin, Hedda, Falk und Kuno, nur Grundkarten mehrfach. Jeweils Gefahr 1–16 und Arbeit 1–6. Suche nach einer legalen Zugfolge pro Kandidatin, Ende beim ersten Treffer. Gleiche Gewichtung aller Aufgaben, keine Aussage über ihre Häufigkeit im Spiel. Grundlage sind [Menschen](../game/content/menschen.json) und [Einsätze](../game/core/play.gd). Marit ist eine Versuchskarte. Ein leerer Gastvorrat simuliert den bereits verbrauchten Besuch.

| Wer kann beide Lagen schließen? | Ohne Zusatzbedingung | Zusätzlich muss Ilse die Gefahr schließen |
|---|---:|---:|
| Niemand | 1.725 | 1.918 |
| Alle drei | 712 | 0 |
| Ilse und Berta | 4 | 0 |
| Ilse und Marit | 81 | 659 |
| Berta und Marit | 109 | 0 |
| Nur Ilse | 6 | 30 |
| Nur Berta | 22 | 0 |
| Nur Marit | 29 | 81 |

Von 963 lösbaren Aufgaben erlauben 712 jede Wahl. Nur 57 erzwingen eine einzelne Person. Bei den 29 exklusiven Lösungen mit Marit braucht sie 21-mal Berta und achtmal Ilse. Keine feste Kombination aus Gefahr und Arbeit ergab durch Handwechsel alle drei Alleinlösungen. A bis D zeigen bewusst ausgewählte Grenzfälle. Die zweite Spalte mit Zusatzbedingung isoliert Ilses Bonus, ignoriert andere Nahrungsquellen und schließt Berta von vornherein aus. Sie misst keine allgemeine Überlegenheit.

## Welche Fassung spielen wir zuerst?

| Fassung | Gewinn | Verlust |
|---|---|---|
| Gast bei jedem Ausspielen | Sofort verständlich, auch bei Rückruf | Beide Tage lassen sich vollständig abräumen. Der Blick auf morgen entfällt. |
| Freiwilliger Gast einmal je Begegnung | Heute Essen oder morgen die Mühle. Marit bleibt ohne Ruf einsetzbar. | Braucht eine brauchbare Vorschau und einen sichtbaren verbleibenden Besuch. |
| Gäste erst nach dem nächsten Zuzug | Die ersten Alternativen bleiben exklusiv. | Der seltene Fund kommt ohne seine wichtigste Fähigkeit ins Dorf. |

**Empfehlung für die erste Spielprobe** · Die mittlere Fassung beibehalten. Beim Legen von Marit direkt auf dem Tisch „Ilse“, „Berta“ und „Für morgen aufheben“ anbieten, am letzten Tag „Ohne Gast“. Nach dem Besuch bis zum Ortswechsel sichtbar „Gast war da“. Kein zusätzlicher Bestätigungsdialog.

Die nächste Gegenprobe zieht am zweiten Tag regulär aus dem Reststapel. Vorher nur die morgigen Lagen und die verbleibenden Menschen zeigen. Falls niemand mehr sinnvoll sparen kann, zuerst die Planung am Feuer untersuchen. Falls jede Wahl trotz verschiedener Vorräte gleich bleibt, den Wert von Wunde und Mühle getrennt erfragen. Erst danach über eine schwächere Marit entscheiden. Bisher liegen Rechenergebnisse vor, keine menschliche Spielprobe.
