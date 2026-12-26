extends RefCounted
# Prueft das sichere Schreiben und Lesen von Spielstaenden, ohne die Stadt zu laden:
# godot --headless --path . res://test/skript.tscn -- test/ablage.gd
const PFAD:="user://test_ablage.json"
var gut:=0;var schlecht:=0
func ok(ja:bool,was:String)->void:
	if ja:gut+=1
	else:schlecht+=1
	print("  ","ok     " if ja else "FEHLER ",was)
func weg()->void:
	for e in ["",".alt",".neu",".kaputt"]:
		if FileAccess.file_exists(PFAD+e):DirAccess.remove_absolute(PFAD+e)
func roh(pfad:String,t:String)->void:var f:=FileAccess.open(pfad,FileAccess.WRITE);f.store_string(t);f.close()
func lauf(_n:Node)->void:
	weg();ok(not Ablage.da(PFAD) and Ablage.lies(PFAD).fehler=="leer","Ohne Datei: nichts da")
	ok(Ablage.schreibe(PFAD,{"geld":7,"besitz":["faust"]})==OK and Ablage.da(PFAD),"Erster Stand geschrieben")
	var a:=Ablage.lies(PFAD);ok(a.fehler=="" and int(a.stand.geld)==7 and a.stand.besitz==["faust"],"Gelesen: %s"%str(a.stand))
	ok(int(a.stand.version)==Ablage.VERSION and not FileAccess.file_exists(PFAD+".neu"),"Version %s vermerkt, keine Zwischendatei uebrig"%str(a.stand.get("version")))
	Ablage.schreibe(PFAD,{"geld":9});ok(int(Ablage.lies(PFAD).stand.geld)==9 and FileAccess.file_exists(PFAD+".alt"),"Zweiter Stand gelesen, Sicherung liegt daneben")
	roh(PFAD,"{\"geld\": 9, \"bes");a=Ablage.lies(PFAD);ok(a.fehler=="" and a.sicherung and int(a.stand.get("geld",0))==7,"Abgeschnittene Datei: Sicherung mit Geld %s"%str(a.stand.get("geld")))
	Ablage.schreibe(PFAD,{"geld":11});roh(PFAD,"kaputt");a=Ablage.lies(PFAD);ok(a.fehler=="" and int(a.stand.get("geld",0))==7,"Kaputte Datei hat die gute Sicherung nicht verdraengt: Geld %s"%str(a.stand.get("geld")))
	DirAccess.remove_absolute(PFAD);ok(Ablage.da(PFAD) and int(Ablage.lies(PFAD).stand.geld)==7,"Absturz zwischen den Schritten: Sicherung allein genuegt")
	roh(PFAD,"kaputt");roh(PFAD+".alt","[]");ok(Ablage.lies(PFAD).fehler=="kaputt","Beide unlesbar: wird gemeldet")
	roh(PFAD,JSON.stringify({"version":Ablage.VERSION+1,"geld":5}));ok(Ablage.lies(PFAD).fehler=="neuer","Stand aus neuerer Version: wird abgelehnt")
	weg();roh(PFAD,JSON.stringify({"geld":3}));a=Ablage.lies(PFAD);ok(a.fehler=="" and int(a.stand.geld)==3 and int(a.stand.version)==Ablage.VERSION,"Stand ohne Version (0.2) wird uebernommen")
	roh(PFAD,JSON.stringify({"version":1,"kaffee":4,"geld":3}));a=Ablage.lies(PFAD);ok(a.stand.get("rucksack",{})=={"kaffee":4} and not a.stand.has("kaffee"),"Kaffee aus Version 1 liegt im Rucksack: %s"%str(a.stand))
	weg();print("ERGEBNIS: ",gut," gut, ",schlecht," schlecht")
