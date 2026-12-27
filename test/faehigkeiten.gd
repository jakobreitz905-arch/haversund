extends RefCounted
var gut:=0;var schlecht:=0
func ok(b:bool,t:String)->void:
	if b:gut+=1;print("  ok     ",t)
	else:schlecht+=1;print("  FEHLER ",t)
func lauf(_n:Node)->void:
	var f:=Faehigkeiten.new();ok(f.stufe("kraft")==0 and f.schlag()==1.0,"Am Anfang Stufe 0 ohne Bonus")
	ok(not f.gib("kraft",40.0) and f.gib("kraft",10.0) and f.stufe("kraft")==1,"49 Erfahrung fuer Stufe 1");ok(not f.gib("quatsch",5.0),"Unbekannte Faehigkeit abgelehnt")
	f.gib("kraft",1e9);ok(f.stufe("kraft")==10 and is_equal_approx(f.anteil("kraft"),1.0) and is_equal_approx(f.schlag(),1.4),"Hoechststufe 10, Schlag +40 Prozent")
	ok(f.punkte(0)==3 and f.punkte(2)==5,"Punkte aus Stufen und Auftraegen");ok(not f.lerne("baer",5),"Seebaer erst nach Dickes Fell");ok(f.lerne("zaeh",5) and f.lerne("baer",5) and f.leben_max()==150.0,"Leben 150")
	ok(not f.lerne("zaeh",5) and f.punkte(2)==3,"Nichts doppelt, Punkte verbraucht");f.lerne("koffein",0);ok(f.punkte(0)==0 and not f.lerne("netz",0),"Ohne Punkte kein Talent")
	var g:=Faehigkeiten.new();g.lies(JSON.parse_string(JSON.stringify(f.daten())));ok(g.stufe("kraft")==10 and g.talente==f.talente,"Gespeichert und gelesen");g.lies("kaputt");ok(g.summe()==0,"Kaputte Daten: von vorn");g.lies({"xp":{"kraft":"x"},"talente":["erfunden","zaeh","zaeh"]});ok(g.summe()==0 and g.talente.size()==1,"Unsinn wird uebergangen")
	print("ERGEBNIS: %d gut, %d schlecht"%[gut,schlecht])
