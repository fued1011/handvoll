extends RefCounted
## Der Teil des Ablaufs, der weh tut: Schläge, Schaden, Schild, Fall, Verwundung, Tod, Zähler und Handeln der Angreifer.

const Stil := preload("res://ui/stil.gd")
const Ton := preload("res://ui/ton.gd")
const Daten := preload("res://ui/daten.gd")

var s: Control
var ab: Node

func _init(schirm: Control, ablauf: Node) -> void:
	s = schirm
	ab = ablauf

func _spaeter(sek: float, ruf: Callable) -> void:
	ab.get_tree().create_timer(ab.d(sek)).timeout.connect(ruf)

func eines(e: Dictionary) -> float:
	var f: Control = s.feld
	var w: Control = s.wirkung
	match e.get("art", ""):
		"angriff":
			return _angriff(e)
		"schaden":
			_treffer(int(e.auf), int(e.get("verlust", 0)), int(e.get("geblockt", 0)), e, {"brand": Stil.GLUT, "gift": Stil.GIFT}.get(e.get("quelle", ""), Stil.ROT), 0.0)
			Ton.spiel("treffer", 1.25, -9.0)
			return 0.2
		"dorfschaden":
			f.dorf.treffer(int(e.dorf_leben))
			f.dorf.blitz = 1.0
			f.dorf.create_tween().tween_property(f.dorf, "blitz", 0.0, ab.d(0.4))
			w.zahl(f.dorf.position + Vector2(f.dorf.size.x / 2.0, 200), "−%d" % int(e.wert), Stil.ROT.lightened(0.15), 96)
			w.beben(s, 14.0 + 2.5 * int(e.wert))
			w.blende(Color(Stil.ROT, 0.3), 0.3)
			w.splitter(f.mitte_dorf(-1), Stil.BEIN_MATT, 10)
			s.melde_dorf(int(e.dorf_leben))
			Ton.spiel("wunde", 0.8, -3.0)
			return 0.3
		"dorfheilung":
			f.dorf.heile(int(e.dorf_leben))
			w.zahl(f.dorf.position + Vector2(f.dorf.size.x / 2.0, 200), "+%d" % int(e.wert), Stil.GRUEN, 72)
			s.melde_dorf(int(e.dorf_leben))
			Ton.spiel("essen", 1.2)
			return 0.2
		"schild":
			var n: Control = f.einheit(int(e.auf))
			if n != null:
				n.aendere({"schild": int(e.schild)})
				w.zahl(f.mitte(int(e.auf)) + Vector2(0, -40), "+%d" % int(e.wert), Stil.STAHL, 46, "schild")
				_ring(n)
			Ton.spiel("pip", 0.8)
			return 0.14
		"schild_weg":
			var n: Control = f.einheit(int(e.auf))
			if n != null:
				n.aendere({"schild": 0})
			return 0.05
		"heilung":
			var n: Control = f.einheit(int(e.auf))
			if n != null:
				n.aendere({"leben": int(e.leben)})
				w.zahl(f.mitte(int(e.auf)) + Vector2(0, -30), "+%d" % int(e.wert), Stil.GRUEN, 50, "herz")
			Ton.spiel("essen", 1.3, -9.0)
			return 0.16
		"staerkung":
			var n: Control = f.einheit(int(e.auf))
			if n != null:
				n.aendere({"angriff": int(e.angriff_neu), "leben": int(e.leben_neu), "leben_max": int(e.leben_max_neu)})
				var p: Vector2 = f.mitte(int(e.auf)) + Vector2(0, -30)
				if int(e.get("angriff", 0)) != 0:
					w.zahl(p + Vector2(-30, 0), "%+d" % int(e.angriff), Stil.GOLD, 46, "schwert")
				if int(e.get("leben", 0)) != 0:
					w.zahl(p + Vector2(40, 10), "%+d" % int(e.leben), Stil.GRUEN, 46, "herz")
				_ring(n)
			Ton.spiel("pip", 1.3)
			return 0.16
		"zustand":
			var n: Control = f.einheit(int(e.auf))
			if n != null and str(e.zustand) in n.EIGENSCHAFT:          # dauerhafte Eigenschaft mit Wert (Dornen +2 durch Hilfe)
				var worte: Array = n.e.get("schlagworte", []).duplicate()
				if not worte.has(str(e.zustand)):
					worte.append(str(e.zustand))
				n.aendere({str(e.zustand): int(e.wert), "schlagworte": worte})
				w.zahl(f.mitte(int(e.auf)) + Vector2(-50, -50), str(int(e.wert)), n.EIGENSCHAFT[str(e.zustand)], 40, str(e.zustand))
				_ring(n)
			elif n != null:
				var zs: Dictionary = n.e.get("zustaende", {}).duplicate()
				if int(e.wert) > 0:
					zs[str(e.zustand)] = int(e.wert)
				else:
					zs.erase(str(e.zustand))
				n.aendere({"zustaende": zs})
				if int(e.wert) > 0:
					w.zahl(f.mitte(int(e.auf)) + Vector2(50, -50), str(int(e.wert)), n.ZUSTAND_FARBE.get(str(e.zustand), Stil.BEIN), 40, str(e.zustand))
			return 0.1
		"faehigkeit":
			var n: Control = f.einheit(int(e.uid))
			if n != null:
				_ring(n)
				var wort: String = Daten.schlagwort(str(e.get("schlagwort", ""))).get("name", "")
				if wort != "":
					w.zahl(f.mitte(int(e.uid)) + Vector2(0, -104), wort, Stil.GOLD, 30)
			return 0.12
		"fall":
			var n: Control = f.einheit(int(e.uid))
			if n != null:
				var tw := n.create_tween().set_parallel()
				tw.tween_property(n, "rotation", -1.25, ab.d(0.2)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
				tw.tween_property(n, "position", n.position + Vector2(-30, 46), ab.d(0.2))
				tw.tween_property(n, "modulate", Color(0.55, 0.3, 0.3), ab.d(0.2))
			return 0.2
		"verwundet":
			var p: Vector2 = f.mitte(int(e.uid))
			w.zahl(p + Vector2(0, -20), "VERWUNDET", Stil.ROT.lightened(0.2), 38)
			w.splitter(p, Stil.ROT, 14, 300.0)
			_verschwinde(int(e.uid), 0.3)
			Ton.spiel("wunde")
			return 0.28
		"tod":
			var p: Vector2 = f.mitte(int(e.uid))
			var n: Control = f.einheit(int(e.uid))
			if n != null:
				n.modulate = Color(0.12, 0.12, 0.14)
			w.blende(Color(0, 0, 0, 0.6), 0.9)
			w.splitter(p, Stil.TINTE.lightened(0.3), 20, 260.0)
			w.moment(str(e.get("name", "")).to_upper(), Stil.BEIN, "tot", 0.55)
			_verschwinde(int(e.uid), 0.6)
			Ton.spiel("tod")
			return 0.7
		"besiegt":
			var p: Vector2 = f.mitte(int(e.uid))
			s.warteliste.erase(int(e.uid))
			w.splitter(p, Stil.ROT.lerp(Stil.BEIN, 0.3), 18, 520.0)
			var n: Control = f.einheit(int(e.uid))
			if n != null:
				n.blitz = 1.0
				var tw := n.create_tween().set_parallel()
				tw.tween_property(n, "scale", n.scale * 1.25, ab.d(0.16))
				tw.tween_property(n, "modulate:a", 0.0, ab.d(0.16))
				tw.tween_property(n, "position", n.position + Vector2(70, -10), ab.d(0.16))
			_spaeter(0.17, f.entferne.bind(int(e.uid)))
			Ton.spiel("erledigt", 0.9)
			return 0.18
		"zaehler":
			var n: Control = f.einheit(int(e.uid))
			if n != null:
				n.aendere({"zaehler": int(e.zaehler)})
				var gr: Vector2 = n.scale
				var tw := n.create_tween()
				tw.tween_property(n, "scale", gr * 1.08, ab.d(0.07))
				tw.tween_property(n, "scale", gr, ab.d(0.1))
			Ton.spiel("pip", 1.5 if int(e.zaehler) <= 1 else 1.0, -12.0)
			return 0.18
		"absicht":
			var n: Control = f.einheit(int(e.uid))
			if n != null:
				n.aendere({"absicht": e.absicht})
			return 0.0
		"handelt":
			var n: Control = f.einheit(int(e.uid))
			if n != null:
				_ring(n)
				var art: String = e.get("absicht", {}).get("art", "")
				if not art in ["angriff", "dorf", "flaeche", "brand"]:
					var wort: String = Daten.schlagwort("absicht_" + art).get("name", "")
					w.zahl(f.mitte(int(e.uid)) + Vector2(0, -104), wort, Stil.ROT.lightened(0.3), 32)
					Ton.spiel("gegner", 0.85)
					return 0.26
			return 0.08
		"phase":
			var n: Control = f.einheit(int(e.uid))
			if n != null:
				n.setze(e.einheit)
				_ring(n)
			w.beben(s, 26.0)
			w.blende(Color(Stil.ROT, 0.4), 0.5)
			w.moment(str(e.get("name", "")).to_upper(), Stil.ROT, "", 0.6)
			Ton.spiel("meister")
			return 0.85
	return 0.0

func _ring(n: Control) -> void:
	n.ruf = 1.0
	n.create_tween().tween_property(n, "ruf", 0.0, ab.d(0.35))

func _verschwinde(uid: int, dauer: float) -> void:
	var n: Control = s.feld.einheit(uid)
	if n != null:
		n.create_tween().tween_property(n, "modulate:a", 0.0, ab.d(dauer))
	_spaeter(dauer, s.feld.entferne.bind(uid))

## Ein Schlag: Der Angreifende springt zum Ziel, beim Aufprall fliegt die Zahl und der Getroffene wackelt.
func _angriff(e: Dictionary) -> float:
	var f: Control = s.feld
	var n: Control = f.einheit(int(e.von))
	var feind: bool = e.get("seite", "feind") == "feind"
	var aufs_dorf := int(e.auf) == 0
	var ziel: Vector2 = f.mitte_dorf(int(e.get("von_bahn", 1))) if aufs_dorf else f.mitte(int(e.auf))
	var hin := 0.13
	if n != null:
		var heim: Vector2 = n.heim
		var weg: Vector2 = ziel - (heim + n.size / 2.0)
		var sprung: Vector2 = weg * (0.82 if aufs_dorf else 0.62)
		if not aufs_dorf and weg.length() > 150.0:
			sprung = weg.normalized() * (weg.length() - 150.0)
		n.z_index = 5
		var tw := n.create_tween()
		tw.tween_property(n, "position", heim - sprung.normalized() * 22.0, ab.d(0.06))
		tw.tween_property(n, "position", heim + sprung, ab.d(hin - 0.02)).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_IN)
		tw.tween_property(n, "position", heim, ab.d(0.2)).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_callback(func() -> void: n.z_index = 0)
		hin += 0.04
	_spaeter(hin, _aufprall.bind(e, feind, aufs_dorf, ziel))
	return hin + (0.04 if aufs_dorf else 0.17)

func _aufprall(e: Dictionary, feind: bool, aufs_dorf: bool, ziel: Vector2) -> void:
	s.wirkung.hieb(ziel, Stil.ROT if feind else Stil.GOLD, feind)
	Ton.spiel("treffer", 0.85 if feind else 1.1, -3.0 if feind else -6.0)
	if aufs_dorf:
		return
	_treffer(int(e.auf), int(e.get("verlust", 0)), int(e.get("geblockt", 0)), e, Stil.ROT if feind else Stil.GOLD, -1.0 if feind else 1.0)

## Zahl, Wackeln, Schild und neuer Stand am Getroffenen.
func _treffer(uid: int, verlust: int, geblockt: int, e: Dictionary, farbe: Color, richtung: float) -> void:
	var f: Control = s.feld
	var n: Control = f.einheit(uid)
	if n == null:
		return
	var p: Vector2 = f.mitte(uid)
	var schild_vorher := int(n.e.get("schild", 0))
	n.aendere({"leben": int(e.get("leben", n.e.get("leben", 0))), "schild": int(e.get("schild", 0))})
	if geblockt > 0:
		s.wirkung.zahl(p + Vector2(40, -70), str(geblockt), Stil.STAHL, 40, "schild")
		if schild_vorher > 0 and int(e.get("schild", 0)) == 0:
			s.wirkung.splitter(p + Vector2(60, -60), Stil.STAHL, 14, 480.0)
			Ton.spiel("pip", 0.6, -4.0)
	if verlust > 0:
		s.wirkung.zahl(p + Vector2(0, -24), "−%d" % verlust, farbe.lightened(0.2), 50 + mini(30, verlust * 5))
	elif geblockt == 0:
		s.wirkung.zahl(p + Vector2(0, -24), "0", Stil.BEIN_MATT, 44)
	s.wirkung.wackel(n, n.heim, 8.0 + minf(16.0, verlust * 3.0), richtung if richtung != 0.0 else 1.0)
