extends RefCounted
# Prueft die Regeln des Rucksacks, ohne die Stadt zu laden:
# godot --headless --path . res://test/skript.tscn -- test/rucksack.gd
var gut:=0;var schlecht:=0
func ok(ja:bool,was:String)->void:
	if ja:gut+=1
	else:schlecht+=1
	print("  ","ok     " if ja else "FEHLER ",was)
func lauf(_n:Node)->void:
	var r:=Rucksack.new();ok(r.zahl("kaffee")==0 and r.schnell()=="","Leer")
	for i in 7:r.nimm("kaffee")
	ok(r.zahl("kaffee")==5 and not r.nimm("kaffee") and r.voll("kaffee"),"Hoechstens fuenf Kaffee: %d"%r.zahl("kaffee"))
	r.nimm("verband");ok(r.schnell()=="kaffee","Schnellknopf nimmt das Billigste zuerst")
	for i in 5:r.verbrauche("kaffee")
	ok(r.schnell()=="verband" and not r.verbrauche("kaffee"),"Danach Verbandszeug, leere Dinge lassen sich nicht verbrauchen")
	ok(not r.nimm("goldbarren") and r.zahl("goldbarren")==0,"Unbekanntes wird abgelehnt")
	var d:=r.daten();r.nimm("broetchen");ok(not d.has("broetchen"),"Gespeicherte Daten sind eine Kopie")
	r.lies(JSON.parse_string('{"kaffee":3,"broetchen":-4,"verband":99,"quatsch":2,"text":"x"}'));ok(r.zahl("kaffee")==3 and r.zahl("broetchen")==0 and r.zahl("verband")==2 and r.daten().size()==2,"Aus JSON gelesen und bereinigt: %s"%str(r.daten()))
	r.lies("kaputt");ok(r.daten().is_empty(),"Falscher Datentyp ergibt einen leeren Rucksack")
	print("ERGEBNIS: ",gut," gut, ",schlecht," schlecht")
