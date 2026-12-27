class_name Geheimnisse extends Node3D
## Flaschenpost, Aussichtspunkte, Dinge zum Ansehen, Laeden, Bett, Bahnfahrt und Botengaenge
const FLASCHEN:=[
	[-300.0,226.0,"Flaschenpost 1","Liebes Meer,\nich bin neun und heiße Levke. Mein Vater ist der Leuchtturmwärter. Er sagt, du antwortest nie. Ich glaube, du bist nur schüchtern."],
	[-331.0,341.0,"Flaschenpost 2","Liebes Meer,\nheute habe ich 214 Stufen gezählt. Vater sagt, es sind 212. Einer von uns lügt, und es ist nicht die Treppe."],
	[-38.0,-140.0,"Flaschenpost 3","Liebes Meer,\nin der Kirche hängt ein Schiff von der Decke. Ich habe den Küster gefragt, ob es dort oben nass ist. Er musste sich setzen."],
	[175.4,-297.0,"Flaschenpost 4","Liebes Meer,\nvom Wasserturm aus bist du nur ein grauer Strich. Ich habe dir trotzdem gewinkt."],
	[-148.0,-392.0,"Flaschenpost 5","Liebes Meer,\nim Tannenwald hört man dich noch, wenn man die Luft anhält. Ich habe es bis 41 geschafft."],
	[-178.0,6.5,"Flaschenpost 6","Liebes Meer,\nin den Gängen zwischen den Häusern pfeift dein Wind. Großmutter nennt ihn Emil. Emil hat mir die Mütze gestohlen."],
	[176.5,140.0,"Flaschenpost 7","Liebes Meer,\nheute kam ein Schiff aus Lissabon. Der Koch hat mir eine Apfelsine geschenkt. Sie schmeckte nach dir, nur süß."],
	[312.0,238.0,"Flaschenpost 8","Liebes Meer,\nim Hafen ist es laut. Ich will später Funkerin werden. Dann kann ich leise sein und trotzdem alle hören."],
	[-392.0,-60.0,"Flaschenpost 9","Liebes Meer,\nwir ziehen in den Möwenweg. Vater sagt, für die Knie. Ich habe mein Zimmer so gestellt, dass das Bett nach dir zeigt."],
	[21.5,-66.0,"Flaschenpost 10","Liebes Meer,\nauf dem Markt gibt es einen Mann aus Stein, der auf dich schaut. Ich habe ihm gesagt, dass er sich nicht beeilen muss."],
	[-110.0,336.0,"Flaschenpost 11","Liebes Meer,\nVater ist heute nicht mehr die Treppe hinaufgegangen. Ich habe das Licht angemacht. 212 Stufen. Er hatte recht."],
	[-12.0,-418.0,"Flaschenpost 12","Liebes Meer,\nich bin jetzt achtundsiebzig und wohne noch immer mit Blick auf dich. Falls du inzwischen geantwortet hast: Ich höre nicht mehr so gut. Komm einfach vorbei.\nDeine Levke"]]
const AUSSICHT:=[["leuchtturm","Leuchtturm",-28.6,392.0,6.0,18.0],["wasserturm","Am Wasserturm",170.0,-293.0,12.0,0.0],["pier","Ende der Seebrücke",-331.0,341.0,7.0,0.0],["huette","Funkhütte im Tannenwald",-20.0,-428.0,12.0,0.0],["mole","Molenkopf",-34.0,386.0,9.0,0.0],["waldblick","Waldblick",40.0,-380.0,14.0,0.0],["frachter","Frachter Aldebaran",335.5,257.0,8.0,0.0],["kirchhof","Kirchhof von St. Nikolai",-37.0,-146.0,12.0,0.0]]
const SCHILDER:=[
	[0.0,-22.0,3.2,"Denkmal","„Den Heimgekehrten.“ Darunter, kleiner: „Den anderen halten wir ein Licht an.“"],
	[-49.8,-16.1,2.0,"Schaukasten","Seekarte der Haversunder Bucht, 1874. Jemand hat südlich der Mole mit Bleistift ein kleines Kreuz gemacht. Es sieht neu aus."],
	[-13.0,108.6,1.6,"Tresen","Ein heller Fleck im Staub, rund wie ein Kompass."],
	[78.1,170.1,1.7,"Tresor","Der Tresor des Kontors. Auf dem Zahlenschloss klebt ein Zettel: „Dierk, NICHT wieder den Geburtstag vom Chef.“"],
	[-30.5,-116.0,3.0,"Votivschiff","Von der Decke hängt ein Schiffsmodell. „Merle Reents, 1911“ steht am Heck. Eine Vorfahrin?"],
	[-26.0,386.4,2.2,"Tafel am Leuchtturm","„Leuchtfeuer Haversund. 212 Stufen. In Betrieb seit 1868.“ Darüber ein amtlicher Aufkleber: „Außer Betrieb. F. Janssen, Stadtwache.“"],
	[-331.0,345.5,2.4,"Fernrohr","Du siehst die Mole, den dunklen Turm und dahinter nur noch Wasser."],
	[30.5,-79.5,3.0,"Aushang am Rathaus","„Die Reparatur des Leuchtfeuers verzögert sich bis auf Weiteres. Kostenträger: Reederei Rolvering.“"],
	[-107.0,189.5,2.0,"Anlegestelle","Hier lag der Knurrhahn. An der Klampe hängt noch ein Rest Tau, sauber durchgeschnitten."],
	[171.0,210.0,3.0,"Fischhalle","An der Tafel steht der Tagespreis für Dorsch. Darunter hat jemand geschrieben: „Bernstein: fragt nicht.“"]]
var fl:Array=[];var _t:=0.0;var laeufer:Dictionary={};var _fest:Array=[];var _dinge:Array=[]
func aufbauen()->void:
	for x in _fest:Spiel.punkt_weg(x)
	for x in _dinge:if is_instance_valid(x):x.queue_free()
	_fest.clear();_dinge.clear();fl.clear();var w:=Spiel.welt
	for i in FLASCHEN.size():
		if _hat("flaschen",i):continue
		var f:Array=FLASCHEN[i];var p:=Spiel.boden(f[0],f[1]);if i==1:p.y=3.1
		elif i==10:p.y=2.62
		var m:=MeshInstance3D.new();m.mesh=load("res://stadt/vorlagen/flaschenpost.res");add_child(m);m.global_position=p+Vector3.UP*.07;m.rotation=Vector3(1.35,randf()*TAU,0);m.visibility_range_end=60.0;_dinge.append(m);var d:=Spiel.punkt(m,"Flaschenpost öffnen",_flasche.bind(i),1.8);d["i"]=i;_fest.append(d);fl.append([i,m])
	for s in SCHILDER:
		var p:=Vector3(s[0],0,s[1]);p.y=_hoehe(p);_fest.append(Spiel.punkt(p,"Ansehen: "+s[3],_ansehen.bind(s),s[2],Callable(),-1.2))
	# Bett im Bootshaus
	_fest.append(Spiel.punkt(Spiel.ort("boot","bett"),"Schlafen und speichern",_schlafen,2.0,func():return not Spiel.auftraege.aktiv and int(Spiel.stand.auftrag)>0))
	# Bahnhalte
	var b:=Spiel.verkehr.bahn
	for i in b.stopps.size():
		var q:=Verkehr.punkt(b.p,b.stopps[i]);var r:=(Verkehr.punkt(b.p,b.stopps[i]+1.0)-q).normalized();var o:=q+r.cross(Vector3.UP)*4.6;o.y=Spiel.welt.boden_y(o.x,o.z);_fest.append(Spiel.punkt(o,"Mit der Hafenbahn fahren",_bahn.bind(i),3.0,func():return not Spiel.auftraege.bahn_zu and Spiel.fahndung==0,-1.5))
	# Leuchtturm: hinauf und hinunter
	_fest.append(Spiel.punkt(Vector3(-25.6,2.7,387.9),"Auf den Leuchtturm steigen",_turm.bind(true),2.0,func():return int(Spiel.stand.auftrag)>=7))
	_fest.append(Spiel.punkt(Spiel.ort("leuchtturm","oben"),"Hinuntersteigen",_turm.bind(false),2.2))
	for t in Spiel.tueren:
		t.zu_bis=_tuer_offen.bind(t.d.name);var g:=t;_fest.append(Spiel.punkt(t.mitte(),"Tür probieren",func():Ton.spiele3d("tuer_zu",g.mitte()+Vector3.UP,-6.0,1.3);Spiel.hud.hinweis(_tuer_grund(g.d.name),3.0),1.5,func():return g.gesperrt() and not (g.d.name=="leuchtturm" and int(Spiel.stand.auftrag)>=6),-.3))
	if int(Spiel.stand.auftrag)>=7:Leuchtfeuer.an(w)
func _hoehe(p:Vector3)->float:
	for r in Spiel.welt.daten.raeume:if p.x>r.lo[0] and p.x<r.hi[0] and p.z>r.lo[2] and p.z<r.hi[2]:return float(r.lo[1])
	if p.z>200 and p.x<-320 and p.x>-345:return 3.1
	return Spiel.welt.boden_y(p.x,p.z)
func _hat(k:String,i:Variant)->bool:
	for x in Spiel.stand[k]:
		if i is int and int(x)==i:return true
		if i is String and String(x)==i:return true
	return false
func _tuer_offen(n:String)->bool:
	var a:=Spiel.auftraege;if n in a.offen:return true
	if n in a.zu:return false
	var s:=Spiel.spieler;var r:=Spiel.welt.raum_bei(s.global_position)
	match n:
		"boot":return int(Spiel.stand.auftrag)>0
		"leuchtturm":return false
		"huette":return int(Spiel.stand.auftrag)>=8 or r.get("n","")=="huette"
		"halle7h":return true
	if r.get("n","")==n:return true
	if Passanten.RAEUME.has(n):return Spiel.leute._offen(Passanten.RAEUME[n])
	return true
func _tuer_grund(n:String)->String:
	match n:
		"boot":return "Abgeschlossen. Birte Lönn im Café hat den Schlüssel."
		"leuchtturm":return "Abgeschlossen. An der Tür klebt ein Siegel der Stadtwache."
		"huette":return "Abgeschlossen. Drinnen rauscht ein Funkgerät, und jemand summt."
	if Passanten.RAEUME.has(n):var r:Array=Passanten.RAEUME[n];return "Geschlossen. Geöffnet von %d bis %d Uhr."%[int(r[2]),int(fposmod(r[3],24.0)) if r[3]!=24.0 else 24]
	return "Abgeschlossen."
func _flasche(i:int)->void:
	for x in fl:if x[0]==i and is_instance_valid(x[1]):x[1].queue_free()
	fl=fl.filter(func(x):return x[0]!=i);for d in _fest:if d.get("i",-1)==i:Spiel.punkt_weg(d)
	Spiel.stand.flaschen.append(i);var n:int=Spiel.stand.flaschen.size();Ton.spiele("fund",-4.0);Spiel.spieler.fig.tu("aufheben",1.3);await Spiel.auftraege.zettel(FLASCHEN[i][2],FLASCHEN[i][3]);Spiel.spieler.geld+=15;Spiel.hud.hinweis("Flaschenpost %d von 12   +15 Taler"%n,3.5)
	if n==12:Spiel.spieler.geld+=250;Spiel.hud.titel("Alle Flaschen gefunden","Levke sagt danke. +250 Taler",5.0);Ton.spiele("erfolg",-3.0)
	if not Spiel.auftraege.aktiv:Spiel.speichern(false)
func _ansehen(s:Array)->void:Spiel.hud.sage(s[3],s[4],3.0+(s[4] as String).length()*.055)
func _schlafen()->void:
	var i:=await Spiel.auftraege.wahl("Wie lange schlafen?",["Bis zum Morgen (8:00)","Bis zum Mittag (12:30)","Bis zum Abend (18:00)","Bis in die Nacht (23:30)","Doch nicht"]);if i==4 or i<0:return
	Spiel.spieler.fest(true);await Spiel.hud.blende(1.0,.9);var h:float=[8.0,12.5,18.0,23.5][i];if h<=Zeit.stunde:Zeit.tag+=1
	Zeit.setze(h);Spiel.spieler.leben=Spiel.spieler.leben_max;Spiel.leute.alle_weg();Spiel.verkehr.neu_ordnen();Spiel.spieler.fest(false);Spiel.speichern();await Spiel.hud.blende(0.0,1.0)
const HALTE:=["Westwall","Bootshaus","Ankergasse","Seilergasse","Frachthafen"]
func _bahn(i:int)->void:
	var l:=[];var idx:=[]
	for k in HALTE.size():if k!=i:l.append("Nach: "+HALTE[k]);idx.append(k)
	l.append("Doch nicht");var a:=await Spiel.auftraege.wahl("Hafenbahn, Halt %s. Fahrt: 2 Taler."%HALTE[i],l);if a<0 or a>=idx.size():return
	if Spiel.spieler.geld<2:Spiel.hud.hinweis("Du hast nicht genug Geld.",2.5);return
	Spiel.spieler.geld-=2;Spiel.spieler.fest(true);Ton.spiele("bahnglocke",-6.0);await Spiel.hud.blende(1.0,.7);var b:=Spiel.verkehr.bahn;var k:int=idx[a];var q:=Verkehr.punkt(b.p,b.stopps[k]);var r:=(Verkehr.punkt(b.p,b.stopps[k]+1.0)-q).normalized();var o:=q+r.cross(Vector3.UP)*4.4;o.y=Spiel.welt.boden_y(o.x,o.z)+.05;b.s=b.stopps[k];b.halt=9.0;b.v=0.0;b._setze();b.reset_physics_interpolation();Spiel.spieler.fest(false);Spiel.spieler.versetze(o,atan2(r.cross(Vector3.UP).x,r.cross(Vector3.UP).z)+PI);Zeit.vorstellen(.12);Spiel.leute.alle_weg();Spiel.verkehr.neu_ordnen();await Spiel.hud.blende(0.0,.8)
func _turm(hoch:bool)->void:
	var s:=Spiel.spieler;s.fest(true);await Spiel.hud.blende(1.0,.6);s.fest(false)
	if hoch:s.versetze(Spiel.ort("leuchtturm","oben")+Vector3.UP*.05,PI)
	else:s.versetze(Vector3(-25.8,2.7,386.4),0.0)
	await Spiel.hud.blende(0.0,.8);if hoch:Spiel.hud.hinweis("212 Stufen. Levkes Vater hatte recht.",3.5)
func kartenpunkte()->Array:
	var o:=[];var p:=Spiel.spieler.global_position
	for x in fl:if is_instance_valid(x[1]) and x[1].global_position.distance_to(p)<38.0:o.append([x[1].global_position,Color(.45,.85,.75)])
	if not laeufer.is_empty():o.append([laeufer.ort,Hud.GOLD])
	return o
func _physics_process(dt:float)->void:
	if not Spiel.laeuft or Spiel.spieler==null:return
	if not laeufer.is_empty():_laeufer_takt(dt)
	_t-=dt;if _t>0.0:return
	_t=.5;var p:=Spiel.spieler.global_position
	if Spiel.auftraege.aktiv or Spiel.in_gespraech or Spiel.kamera.modus==Kamera.M.REGIE:return # keine Fundmeldung mitten in der Geschichte
	for a in AUSSICHT:
		if a[0] in Spiel.stand.orte or p.y<a[5]:continue
		if Vector2(p.x-a[2],p.z-a[3]).length()<a[4]:Spiel.stand.orte.append(a[0]);Spiel.spieler.geld+=10;Spiel.hud.titel(a[1],"Aussichtspunkt entdeckt   +10 Taler",3.2);Ton.spiele("fund",-5.0)
# ---- Laeden --------------------------------------------------------------
func laden(l:Passant,raum:String)->void:
	var s:=Spiel.spieler;var a:=Spiel.auftraege
	match raum:
		"cafe":
			var i:=await a.wahl(l.name_anzeige+": „Moin. Wie immer?“",["Kaffee zum Mitnehmen (%s)"%("geht aufs Haus" if Folgen.hat("cafe_gerettet") else "%d Taler"%Folgen.preis(4)),"Gibt es was Neues?","Bis später"]);var pk:=0 if Folgen.hat("cafe_gerettet") else Folgen.preis(4)
			if i==0:
				if s.kaffee>=5:Spiel.ruf(l,"Fünf Becher trägst du schon. Mehr Hände hast du nicht.",3.0)
				elif s.geld<pk:Spiel.ruf(l,"Anschreiben? Nur bei deinem Onkel. Und der schuldet mir noch elf Taler.",3.5)
				else:s.geld-=pk;s.kaffee+=1;Ton.spiele("kasse",-6.0);Spiel.ruf(l,"Heiß! Nicht gleich trinken.",2.2);Spiel.hud.hinweis("Kaffee ×%d. {kaffee} trinkt einen und heilt dich."%s.kaffee,3.5)
			elif i==1:Spiel.ruf(l,_geruecht(),6.0)
		"anker":
			var i:=await a.wahl(l.name_anzeige+": „Was darf's sein?“",["Labskaus (6 Taler, macht satt und gesund)","Was erzählt man sich so?","Nichts, danke"])
			if i==0:
				if s.geld<6:Spiel.ruf(l,"Erst Taler, dann Teller.",2.4)
				else:s.geld-=6;s.leben=s.leben_max;Ton.spiele("kasse",-6.0);Spiel.ruf(l,"Mit Spiegelei. Frag nicht, was drin ist.",3.0)
			elif i==1:Spiel.ruf(l,_geruecht(),6.0)
		"fisch":
			var i:=await a.wahl(l.name_anzeige+": „Frisch von heute früh!“",["Fischbrötchen auf die Hand (%d Taler, heilt etwas)"%Folgen.preis(3),"Eins zum Mitnehmen (%d Taler)"%Folgen.preis(3),"Nur schauen"]);var pf:=Folgen.preis(3)
			if i==0:
				if s.geld<pf:Spiel.ruf(l,"Schauen kostet nichts. Essen schon.",2.4)
				else:s.geld-=pf;s.leben=minf(s.leben_max,s.leben+40.0);Ton.spiele("kasse",-6.0);Spiel.ruf(l,"Vorsicht vor den Möwen. Die kennen meine Tüten.",3.0)
			elif i==1:
				if s.rucksack.voll("broetchen"):Spiel.ruf(l,"Drei Stück im Rucksack? Das riecht man bis Dänemark.",3.0)
				elif s.geld<pf:Spiel.ruf(l,"Schauen kostet nichts. Essen schon.",2.4)
				else:s.geld-=pf;s.rucksack.nimm("broetchen");Ton.spiele("kasse",-6.0);Spiel.ruf(l,"Eingepackt. Heute noch essen, nicht morgen.",3.0);Spiel.hud.hinweis("Fischbrötchen ×%d im Rucksack."%s.rucksack.zahl("broetchen"),3.0)
		"schiff":
			var o:=[];var c:=[]
			if not s.hat_waffe("brecheisen"):o.append("Brecheisen (%d Taler)"%Folgen.preis(35));c.append("eisen")
			if s.hat_waffe("pistole"):o.append("12 Schuss Munition (%d Taler)"%Folgen.preis(15));c.append("mun")
			if not s.rucksack.voll("verband"):o.append("Verbandszeug (%d Taler, heilt vollständig)"%Folgen.preis(12));c.append("verband")
			o.append("Taschenlampe? Hast du. Was noch?" if o.is_empty() else "Nichts, danke");var i:=await a.wahl("Herr Quast: „Alles, was schwimmt oder schwimmen soll.“",o)
			if i<c.size() and i>=0:
				var preis:int=Folgen.preis({"eisen":35,"mun":15,"verband":12}[c[i]])
				if s.geld<preis:Spiel.ruf(l,"Das reicht nicht. Anfassen ist auch schon halb gekauft.",3.0)
				else:
					s.geld-=preis;Ton.spiele("kasse",-6.0)
					if c[i]=="eisen":s.gib("brecheisen");Spiel.hud.hinweis("Brecheisen erhalten. {waffe} wechselt die Waffe.",3.5)
					elif c[i]=="verband":s.rucksack.nimm("verband");Spiel.hud.hinweis("Verbandszeug ×%d im Rucksack."%s.rucksack.zahl("verband"),3.0)
					else:s.gib("pistole",12);Spiel.hud.hinweis("+12 Schuss",2.0)
		"bote":
			if not laeufer.is_empty():Spiel.ruf(l,"Du bist ja noch da! Die Zeitung wird nicht frischer.",3.0);return
			var i:=await a.wahl("Redaktion: „Jemand muss die Abendausgabe austragen.“",["Botengang annehmen (gegen die Uhr)","Heute nicht"]);if i==0:_laeufer_los(l)
		"museum":Spiel.ruf(l,["Bitte nicht die Vitrinen anlehnen. Also sich. An die Vitrinen.","Die Seekarte im Kasten ist von 1874. Das Bleistiftkreuz nicht.","Führungen sind mittwochs. Es kommt nie jemand."].pick_random(),4.0)
		"wache":Spiel.ruf(l,["Name? Anliegen? Kaffee?","Anzeige gegen unbekannt? Da hinten, dritter Stapel.","Der Chef ist nicht da. Der Chef ist nie da."].pick_random(),4.0)
		"kontor":Spiel.ruf(l,["Herr Rolvering empfängt nicht.","Bitte nicht die Bücher anfassen. Die sind, nun ja, frisch.","Fragen bitte schriftlich. Antworten bitte gar nicht."].pick_random(),4.0)
		_:Spiel.ruf(l,"Moin.",2.0)
func _geruecht()->String:
	var l:=["Die alte Levke hat als Kind Flaschenpost verteilt. Zwölf Stück. Die meisten hat nie jemand gefunden.","Wer in der Nähe einer Flasche ist, sieht sie als hellen Punkt auf der Minikarte. Sagt man.","Die Hafenbahn hält an fünf Stellen. Zwei Taler, und du sparst dir die Sohlen.","Im Tannenwald brennt nachts Licht in der alten Funkhütte."]
	if fl.size()>0:
		var i:int=fl[randi()%fl.size()][0];var o:=Vector3(FLASCHEN[i][0],0,FLASCHEN[i][1]);l.append("Eine von Levkes Flaschen soll hier liegen: "+Spiel.ort_name(Vector3(o.x,3.0,o.z))+".");l.append(l[l.size()-1])
	return l[randi()%l.size()]
# ---- Botengaenge ---------------------------------------------------------
func _laeufer_los(l:Passant)->void:
	var p:=Spiel.spieler.global_position;var n:=Spiel.netz;var best:=-1
	for v in 60:
		var i:=randi()%n.gehn.size();var d:=n.gehn[i].distance_to(p);if d>170.0 and d<420.0 and n.gehn[i].z<200.0 and not n.gehk[i].is_empty():best=i;break
	if best<0:return
	var o:=n.gehn[best];var d2:=o.distance_to(p);laeufer={"ort":o,"zeit":d2/3.4+14.0,"lohn":int(8+d2*.06)};Spiel.ruf(l,"Nach: %s. Lauf!"%Spiel.ort_name(o),3.0);Spiel.hud.ziele=[{"ort":o,"farbe":Hud.GOLD,"text":"Zeitung abliefern"}];Spiel.hud.auftrag("Botengang","Bring die Zeitung an die markierte Stelle")
func _laeufer_takt(dt:float)->void:
	if Spiel.auftraege.aktiv:laeufer={};Spiel.hud.zeit_bis=-1.0;return
	laeufer.zeit-=dt;Spiel.hud.zeit_bis=laeufer.zeit;var gut:bool=Spiel.spieler.global_position.distance_to(laeufer.ort)<3.2
	if not gut and laeufer.zeit>0.0:return
	if gut:Spiel.spieler.geld+=int(laeufer.lohn);Spiel.hud.hinweis("Zeitung abgeliefert   +%d Taler"%int(laeufer.lohn),3.5);Ton.spiele("fund",-5.0)
	else:Spiel.hud.hinweis("Zu spät. Die Zeitung ist jetzt von gestern.",3.5)
	laeufer={};Spiel.hud.zeit_bis=-1.0;Spiel.hud.ziele=[];Spiel.hud.auftrag("","");Spiel.auftraege.vorbereiten()
