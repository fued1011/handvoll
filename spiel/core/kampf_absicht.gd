extends RefCounted
## Absichten der Angreifer: was sie vorhaben und wen es trifft. `k` ist der Kampf.

const Inhalt := preload("res://core/inhalt.gd")
const Regeln := preload("res://core/kampf_regeln.gd")


## Die Absicht, wie sie jetzt gilt (Stärke eingerechnet). `ziel` ergänzt die Ansicht.
static func absicht(a: Dictionary) -> Dictionary:
	var m: Dictionary = a["muster"][int(a["muster_i"])]
	var wert: int = int(m["wert"])
	if m["art"] == "angriff" or m["art"] == "jagd":
		wert += int(a["staerke"])
	var aus: Dictionary = {"art": m["art"], "wert": wert, "ziel": -1}
	if m.has("wen"):
		aus["wen"] = m["wen"]
	return aus


## Wen ein Angriff aus dieser Bahn trifft: Wächter zuerst. null = Dorf.
static func angriffsziel(k: Variant, bahn: int) -> Variant:
	var eigen: Variant = k.bahnen[bahn]["mensch"]
	if eigen != null and Regeln.hat(eigen, "wacht"):
		return eigen
	var bester: Variant = null
	for nb: int in [bahn - 1, bahn + 1]:
		if nb < 0 or nb > 2:
			continue
		var m: Variant = k.bahnen[nb]["mensch"]
		if m != null and Regeln.hat(m, "wacht") and (bester == null or int(m["leben"]) > int(bester["leben"])):
			bester = m
	return bester if bester != null else eigen


## Jagd trifft den eigenen Menschen mit dem höchsten Angriff, egal wo. null = Dorf.
static func jagdziel(k: Variant) -> Variant:
	var bester: Variant = null
	for m: Dictionary in Regeln.menschen(k):
		if bester == null or int(m["angriff"]) > int(bester["angriff"]):
			bester = m
	return bester


static func ziel_uid(k: Variant, a: Dictionary) -> int:
	var bahn: int = int(a["bahn"])
	if bahn < 0:
		return -1
	var art: String = a["muster"][int(a["muster_i"])]["art"]
	match art:
		"angriff":
			var t: Variant = angriffsziel(k, bahn)
			return 0 if t == null else int(t["uid"])
		"jagd":
			var j: Variant = jagdziel(k)
			return 0 if j == null else int(j["uid"])
		"dorf":
			return 0
		"brand":
			var m: Variant = k.bahnen[bahn]["mensch"]
			return 0 if m == null else int(m["uid"])
		"flaeche":
			return 0 if Regeln.menschen(k).is_empty() else -1
	return -1


## Alle, die die Absicht nach jetzigem Stand trifft (0 = Dorf), für Pfeile am Bildschirm.
static func ziele_uids(k: Variant, a: Dictionary) -> Array:
	var bahn: int = int(a["bahn"])
	if bahn < 0:
		return []
	var ab: Dictionary = absicht(a)
	var aus: Array = []
	match str(ab["art"]):
		"angriff":
			var t: Variant = angriffsziel(k, bahn)
			if t == null:
				return [0]
			aus.append(int(t["uid"]))
			var haelt: int = int(t["leben"]) + int(t["schild"]) + mini(int(t["panzer"]), maxi(0, int(ab["wert"]) - 1))
			if Regeln.hat(a, "wucht") and int(ab["wert"]) > haelt:
				aus.append(0)
		"jagd":
			var j: Variant = jagdziel(k)
			aus.append(0 if j == null else int(j["uid"]))
		"dorf", "stehlen":
			aus.append(0)
		"brand":
			var m: Variant = k.bahnen[bahn]["mensch"]
			aus.append(0 if m == null else int(m["uid"]))
		"flaeche":
			for o: Dictionary in Regeln.menschen(k):
				aus.append(int(o["uid"]))
			if aus.is_empty():
				aus.append(0)
		"trommeln":
			for o: Dictionary in Regeln.angreifer_im_feld(k):
				if o != a:
					aus.append(int(o["uid"]))
		"heilen":
			for o: Dictionary in Regeln.angreifer_im_feld(k):
				if int(o["leben"]) < int(o["leben_max"]):
					aus.append(int(o["uid"]))
	return aus


static func absicht_mit_zielen(k: Variant, a: Dictionary) -> Dictionary:
	var ab: Dictionary = absicht(a)
	ab["ziel"] = ziel_uid(k, a)
	ab["ziele"] = ziele_uids(k, a)
	# Brecher: Steht niemand im Weg, trifft der Angriff das Dorf doppelt.
	if ab["art"] == "angriff" and int(a["bahn"]) >= 0 and Regeln.hat(a, "brecher") and angriffsziel(k, int(a["bahn"])) == null:
		ab["wert"] = int(ab["wert"]) * 2
	return ab
