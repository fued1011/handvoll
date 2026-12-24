extends "res://tools/durchlauf.gd"
## Klickprobe des Gießens mit echten Mausereignissen. Aufruf: godot --path spiel res://ui/guss.tscn -- --guss <ordner>
func b_() -> Gussbild:
	return haupt.bild
func ort(x: float, y: float) -> Vector2:
	return Gussbild.O + Vector2(x + 0.5, y + 0.5) * Gussbild.Z
func halte(p: Vector2, n: int) -> void:
	await maus(p)
	await taste(p, true)
	await bis(func() -> bool: return b_().g.guss.size() >= n, 6.0)
	await taste(p, false)
	await warte(0.1)
func das(a: String) -> Dictionary:
	for t: Dictionary in b_().g.dinge.values():
		if t.art == a:
			return t
	return {}
func gleite(von: Vector2, nach: Vector2, dreh := false) -> void:
	await maus(von)
	await warte(0.2)
	await taste(von, true)
	if dreh:
		await warte(0.15)
		await taste(von, true, MOUSE_BUTTON_RIGHT)
		await taste(von, false, MOUSE_BUTTON_RIGHT)
	for i in 14:
		await maus(von.lerp(nach, smoothstep(0.0, 1.0, (i + 1) / 14.0)))
		await warte(0.03)
	await warte(0.2)
	await taste(nach, false)
	await warte(0.25)

## Ein giftiger Ring um einen Edelstein, dann verkaufen.
func _vorfuehren() -> void:
	b_().neu(7)
	var g := b_().g
	g.lege("stein", 5, 2)
	g.kunden[0].merge({"wer": "runa", "form": "ring", "eig": "giftig", "gefasst": true, "faktor": 1.3}, true)
	await warte(2.2)
	await gleite(ort(5, 2), ort(5, 6))
	var h := das("holz")
	await gleite(ort(h.x + 1.5, h.y), ort(3, 5.5), true)
	await gleite(ort(9, 3), ort(7, 5))
	await warte(0.4)
	await maus(ort(4, 5))
	await warte(0.7)
	await foto("ring_vorschau")
	await taste(ort(4, 5), true)
	await bis(func() -> bool: return g.guss.size() >= 8, 8.0)
	await foto("ring_guss")
	await taste(ort(4, 5), false)
	await warte(1.6)
	await foto("ring")
	pruefe(das("ring").get("stein", "") == "stein" and das("ring").get("eig", []) == ["giftig"], "Giftiger Ring mit Edelstein")
	await gleite(ort(4, 6), Vector2(312, 110))
	await warte(1.6)
	await foto("ring_verkauft")
	pruefe(g.gold > 150, "Ring verkauft: %d" % g.gold)

func _lauf() -> void:
	if OS.get_cmdline_user_args().has("--clip"):
		await _vorfuehren()
		print("CLIP fehler=%d" % fehler)
		get_tree().quit()
		return
	b_().neu(7)
	var g := b_().g
	g.kunden[0].merge({"form": "schwert", "eig": ""}, true)
	g.kunden[1].merge({"form": "axt", "eig": ""}, true)
	await warte(2.5)
	await maus(ort(4, 5))
	await warte(0.4)
	await foto("anfang")
	await halte(ort(3, 7), 4)
	await foto("schwert")
	pruefe(not das("schwert").is_empty(), "Schwert auf dem Boden gegossen")
	await warte(1.4)
	await foto("schwert_kalt")
	await ziehe(ort(3, 7), Vector2(310, 110))
	await warte(0.4)
	await foto("verkauft")
	pruefe(g.gold > 0 and g.kunden[0].weg, "Schwert verkauft")
	var h := das("holz")
	await maus(ort(h.x, h.y))
	await taste(ort(h.x, h.y), true)
	await maus(ort(4, 2))
	await taste(ort(4, 2), true, MOUSE_BUTTON_RIGHT)
	await taste(ort(4, 2), false, MOUSE_BUTTON_RIGHT)
	await maus(ort(6, 5.0))
	await warte(0.3)
	await foto("in_der_hand")
	await taste(ort(6, 5.0), false)
	await warte(0.3)
	pruefe(das("holz").d % 2 == 1 and das("holz").y > 0, "Balken gedreht und gestellt")
	await maus(ort(3, 7))
	await taste(ort(3, 7), true)
	await bis(func() -> bool: return b_().g.guss.size() >= 4, 6.0)
	await foto("im_guss")
	await taste(ort(3, 7), false)
	await warte(0.5)
	await foto("form_am_holz")
	pruefe(das("holz").is_empty() and not das("kohle").is_empty(), "Holz verbrannt")
	var k: Dictionary = {}
	for t: Dictionary in g.dinge.values():
		if g.ist_guss(t.id):
			k = t
	var m := g.metall
	var n: int = k.z.size()
	await ziehe(ort(k.x + k.z[0].x, k.y + k.z[0].y), Vector2(110, 40))
	await warte(0.3)
	pruefe(g.metall == m + n, "Eingeschmolzen")
	for i in 4:
		await knopf("Weiterziehen")
		await warte(0.4)
		if i == 0:
			await maus(b_().karte(1).get_center())
			await warte(0.2)
			await foto("wahl")
		await klick(b_().karte(1).get_center())
		await warte(0.5)
		pruefe(g.halt == i + 2, "Halt %d" % (i + 2))
	await warte(2.0)
	await maus(Vector2(330, 205))
	await warte(0.3)
	await foto("letzter_halt")
	await knopf("Abrechnen")
	await warte(0.5)
	await foto("ende")
	await knopf("Noch mal")
	await warte(0.4)
	pruefe(b_().g.halt == 1 and b_().g.gold == 0, "Noch mal")
	print("GUSSLAUF fehler=%d" % fehler)
	get_tree().quit()
