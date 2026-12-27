class_name Ablage extends RefCounted
## Schreibt und liest Spielstaende so, dass ein Absturz den letzten guten Stand nicht zerstoert.
## Neben der Datei liegt die Sicherung (.alt); geschrieben wird erst in eine Zwischendatei (.neu).
const VERSION:=2   # hochzaehlen, wenn sich der Aufbau aendert, und in _heben einen Schritt ergaenzen
static func da(pfad:String)->bool:return FileAccess.file_exists(pfad) or FileAccess.file_exists(pfad+".alt")
static func schreibe(pfad:String,stand:Dictionary)->Error:
	var d:=stand.duplicate();d["version"]=VERSION;var f:=FileAccess.open(pfad+".neu",FileAccess.WRITE)
	if f==null:return FileAccess.get_open_error()
	var ganz:=f.store_string(JSON.stringify(d));f.close()
	if not ganz or _roh(pfad+".neu").is_empty():return ERR_FILE_CANT_WRITE   # auf voller Platte faellt der Fehler erst beim Schliessen an
	# Nur ein lesbarer Stand darf die Sicherung ersetzen
	if not _roh(pfad).is_empty():
		var e:=DirAccess.rename_absolute(pfad,pfad+".alt");if e!=OK:return e
	return DirAccess.rename_absolute(pfad+".neu",pfad)
## Ergebnis: {stand, sicherung, fehler}. fehler ist "" (gelesen), "leer", "kaputt" oder "neuer" (Stand aus einer neueren Spielversion)
static func lies(pfad:String)->Dictionary:
	if not da(pfad):return {"stand":{},"sicherung":false,"fehler":"leer"}
	for p:String in [pfad,pfad+".alt"]:
		var d:=_roh(p);if d.is_empty():continue
		if int(d.get("version",1))>VERSION:return {"stand":{},"sicherung":false,"fehler":"neuer"}
		return {"stand":_heben(d),"sicherung":p!=pfad,"fehler":""}
	return {"stand":{},"sicherung":false,"fehler":"kaputt"}
static func _roh(pfad:String)->Dictionary:
	if not FileAccess.file_exists(pfad):return {}
	var j:=JSON.new();if j.parse(FileAccess.get_file_as_string(pfad))!=OK or not j.data is Dictionary:return {}
	return j.data
## Hebt alte Staende Schritt fuer Schritt auf den heutigen Aufbau. Staende bis 0.2 tragen keine Version und gelten als 1.
static func _heben(d:Dictionary)->Dictionary:
	if int(d.get("version",1))<2:   # Kaffee wandert in den Rucksack
		if not d.has("rucksack"):d["rucksack"]={"kaffee":int(d.get("kaffee",1))}
		d.erase("kaffee")
	d["version"]=VERSION;return d
