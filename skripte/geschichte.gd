class_name Geschichte extends RefCounted
## Die acht Auftraege. Jede Funktion laeuft Schritt fuer Schritt durch; "ab" sagt, bei welchem Zwischenstand sie einsteigt.
var a:Auftraege
const ICH:=Auftraege.ICH
func b(x:float,z:float)->Vector3:return Spiel.boden(x,z)
func s()->Spieler:return Spiel.spieler
func lauf(i:int,ab:int)->bool:
	match i:
		0:return await _heimkehr(ab)
		1:return await _kompass(ab)
		2:return await _weste(ab)
		3:return await _nachtschicht(ab)
		4:return await _kaikampf(ab)
		5:return await _fracht(ab)
		6:return await _leuchtfeuer(ab)
		7:return await _sturmnacht(ab)
	return false
func _hauke(anim:="stehen1")->Passant:return a.person("Hauke Tamms",b(-116,187.4),0.0,anim)
func _inken()->Passant:return a.person("Inken Sörgel",Spiel.ort("bote","schreibtisch"),4.71,"stehen1",true)
## Wo der naechste Auftrag beginnt
func start(i:int)->Dictionary:
	match i:
		1:return {"node":_hauke(),"ort":b(-116,187.4),"text":"Sprich mit Hauke an der Kaimauer beim Bootshaus","knopf":"Ansprechen: Hauke Tamms"}
		2:a.offen.append("bote");return {"node":_inken(),"ort":Spiel.ort("bote","schreibtisch"),"text":"Besuche Inken Sörgel beim Haversunder Boten in der Ankergasse","knopf":"Ansprechen: Inken Sörgel"}
		3:a.offen.append("bote");return {"node":_inken(),"ort":Spiel.ort("bote","schreibtisch"),"text":"Sprich mit Inken über Halle 7","knopf":"Ansprechen: Inken Sörgel"}
		4:a.offen.append("cafe");Spiel.leute.immer.append("cafe");return {"raum":"cafe","ort":Spiel.ort("cafe","theke"),"text":"Trink einen Kaffee bei Birte Lönn","knopf":""}
		5:a.offen.append("bote");return {"node":_inken(),"ort":Spiel.ort("bote","schreibtisch"),"text":"Erzähl Inken von dem Schlüssel","knopf":"Ansprechen: Inken Sörgel"}
		6:var f:=a.person("Frauke",b(-143,200),PI*.5,"stehen1");return {"node":f,"ort":f.global_position,"text":"Triff Frauke am Anfang der Mole","knopf":"Ansprechen: Frauke"}
		7:return {"node":_hauke(),"ort":b(-116,187.4),"text":"Hauke wartet an der Kaimauer. Der Wind frischt auf","knopf":"Ansprechen: Hauke Tamms"}
	return {}
# ==== 1 Heimkehr ==============================================================
func _heimkehr(ab:int)->bool:
	var h:=Spiel.hud;var k:=Spiel.kamera;a.bahn_zu=true
	if ab<1:
		Zeit.setze(17.9,.9,.46,0.0);var t:=Spiel.verkehr.bahn;t.s=t.stopps[2];t.ri=1.0;t.halt=17.0;t.v=0.0;t._setze();t.reset_physics_interpolation();s().versetze(b(4.6,181.0)+Vector3.UP*.06,.12);s().fest(true);Spiel.leute.immer.append("cafe");a.offen.append("cafe");Ton.musik("titel");h.leiste=1.0;Spiel.in_gespraech=true
		k.fliege([[Vector3(-86,17,268),Vector3(-6,7,186)],[Vector3(-44,10,232),Vector3(0,5,172)],[Vector3(-13,4.6,202),Vector3(3,3.7,178)],[Vector3(3.4,3.75,185.4),Vector3(4.4,3.7,176)]],12.0);h.blende(0.0,2.2);a.spaeter(1.4,func():h.titel("Haversund","Drei Wochen nach dem Unglück",5.5))
		while not k.flug_fertig():
			if not await a.warte(.05):Spiel.in_gespraech=false;return false
			if Input.is_action_just_pressed("weiter") or Input.is_action_pressed("weiter") and k._flug_t>1.0:break
		Spiel.in_gespraech=false;h.leiste=0.0;k.setze(s(),.12);s().fest(false);a.sicher(0)
		a.spaeter(.8,func():h.hinweis("{bewegen} laufen     {blick} umsehen",7.0));a.spaeter(9.0,func():h.hinweis("{rennen} zum Rennen. Die goldene Raute zeigt dein Ziel.",7.0));a.spaeter(20.0,func():h.hinweis("{karte} öffnet den Stadtplan.",5.0));a.rede([[ICH,"Haversund. Riecht noch genauso: Teer, Salz und Fisch."]])
		var bi:=await a.tresen("Geh die Ankergasse hinauf zur Kaffeerösterei Lönn","cafe");if bi==null:return false
		if not await a.gespraech(bi,[["Birte Lönn","Mika? Mika Reents! Groß bist du geworden. Und blass."],[ICH,"Hallo, Birte. Ich bin mit der letzten Bahn gekommen."],["Birte Lönn","Es tut mir so leid wegen deines Onkels. Jonte saß jeden Morgen dort drüben. Schwarz, zwei Löffel Zucker, und dann hat er behauptet, er trinkt ohne."],[ICH,"In dem Brief stand nur: Unfall auf See."],["Birte Lönn","Das schreibt die Stadtwache immer, wenn sie nichts schreiben will."],["Birte Lönn","Hier, der Schlüssel zum Bootshaus. Und ein Kaffee für den Weg, geht aufs Haus."],["Birte Lönn","Hauke Tamms wartet an der Kaimauer auf dich. Er war der Letzte, der mit Jonte gesprochen hat."]]):return false
		s().kaffee+=1;Ton.spiele("nehmen",-5.0);h.hinweis("Schlüssel und Kaffee erhalten. {kaffee} trinkt einen Kaffee und heilt dich.",6.0);a.sicher(1)
	if ab<2:
		var hk:=_hauke("umsehen")
		if not await a.sprich("Geh am Kai entlang zu Hauke Tamms",hk,[["Hauke Tamms","Da bist du also. Hast seine Nase."],[ICH,"Hauke. Was ist in der Nacht passiert?"],["Hauke Tamms","Still war es. Kein Wind, kaum Nebel. Jonte war mit dem Knurrhahn draußen, wie seit dreißig Jahren. Und um zwanzig vor drei ging der Leuchtturm aus."],[ICH,"Einfach so?"],["Hauke Tamms","Leuchttürme gehen nicht einfach so aus."],["Hauke Tamms","Am Morgen lag der Knurrhahn auf den Steinen vor der Mole. Und von Jonte keine Spur."],["Hauke Tamms","Er hat mal gesagt: Wenn mir was passiert, soll Mika auf den Kartentisch schauen. Ich hab mich nicht getraut."]]):return false
		a.sicher(2)
	a.offen.append("boot")
	if not await a.nimm("Schau dir den Kartentisch im Bootshaus an",Spiel.ort("boot","karte"),"Logbuch lesen",1.9):return false
	s().fig.tu("aufheben",1.1)
	if not await a.zettel("Logbuch des Knurrhahns","2:40 Uhr. Das Leuchtfeuer ist aus.\nSüdlich der Mole liegt ein Schiff ohne Lichter. Sie laden um. Auf den Kisten steht: Rolvering.\nIch sehe mir das an.\nFalls ich nicht zurück bin: Der Kompass weiß mehr.   J."):return false
	if not await a.rede([[ICH,"Der Kompass weiß mehr. Welcher Kompass?"]]):return false
	if not await a.nimm("Ruh dich aus. Morgen ist auch noch ein Tag",Spiel.ort("boot","bett"),"Schlafen",2.0):return false
	return await a.zeitsprung(8.4,"Am nächsten Morgen",Spiel.ort("boot","start"),PI)
# ==== 2 Der Kompass ===========================================================
func _kompass(ab:int)->bool:
	var h:=Spiel.hud
	if ab<1:
		if not await a.gespraech(_hauke(),[[ICH,"Im Logbuch steht: Der Kompass weiß mehr."],["Hauke Tamms","Der alte Messingkompass vom Knurrhahn? Den hat die Wache nicht mitgenommen."],["Hauke Tamms","Den hat sich Quast geholt, für seinen Schiffsbedarf. Bergelohn, sagt er. Der birgt auch noch deine Schuhe, wenn du kurz im Wasser stehst."],[ICH,"Dann gehe ich mal bergen."]]):return false
		a.sicher(1)
	if ab<2:
		var d:=a.person("Dieb",Vector3(-8.3,Spiel.ort("schiff","theke").y,111.6),PI,"umsehen",true);var q:=await a.tresen("Hol den Kompass aus Quasts Schiffsbedarf","schiff");if q==null:return false
		if not await a.gespraech(q,[["Herr Quast","Moin. Tauwerk hinten, Ölzeug links, Mitleid ist aus."],[ICH,"Sie haben den Kompass vom Knurrhahn."],["Herr Quast","Schönes Stück. Schwer. Zeigt aber stur vier Strich daneben, immer auf denselben Fleck im Tannenwald. Dreißig Taler Bergelohn."],[ICH,"Er gehörte meinem Onkel."],["Herr Quast","Und jetzt gehört er … Moment. Der lag doch eben noch hier auf dem …"],["Herr Quast","He! Haltet den Dieb!"]]):return false
		a.sicher(2,Vector3(-7.6,Spiel.ort("schiff","theke").y,109.4),-1.57)
	var di:=a.person("Dieb",b(-4.3,113.0) if ab<2 else b(-4.3,114.0),PI,"stehen1");di.fest_y=-999.0;di.setze(b(-4.3,114.0),PI)
	Ton.musik("jagd");var w:PackedVector3Array=[]
	for p in [[-4.25,130],[-4.25,166],[-3,173.6],[2,186.4],[26,187.6],[54,187.4],[57.6,177],[58,150],[58,88],[53,82.4],[30,82.4],[5,82.4],[4.2,74],[4.2,40],[4.2,14],[0,4],[-14,-6],[-24,-22],[-25,-45],[-8,-56],[8,-56],[4.2,-80],[4.2,-120],[4.2,-168]]:w.append(b(p[0],p[1]))
	di.t=Passant.T.ROLLE;di.geh(w,5.6,"laufen");di.quer=0.0;h.hinweis("Der Dieb hat den Kompass! {rennen} rennen, dann zupacken.",5.0);var zeit:=[0.0];Ton.stimme(di,"schreck")
	var je:=func()->bool:
		zeit[0]+=a._dt;var e:=s().global_position.distance_to(di.global_position);var t:float=zeit[0];var v:=5.7-.045*maxf(0.0,t-10.0)
		if e<5.0 and t<14.0:v=6.1
		elif e>26.0:v=3.9
		elif e>15.0:v=4.9
		di.tempo=maxf(v,4.2);if di.pfad.is_empty():di.tempo=0.0
		if e>75.0:a.scheitere("Der Dieb ist entwischt.");return false
		return true
	if not await a.nimm("Fang den Dieb",di,"Festhalten!",2.0,{"farbe":Hud.SIGNAL,"je":je,"nah":2.0}):return false
	di.pfad=[];di.v=0.0;di.fig.spiele("treffer1",.1);Ton.stimme(di,"schmerz");Ton.musik("")
	if not await a.gespraech(di,[["Dieb","Schon gut, schon gut! Nimm das Ding! Das wiegt ja mehr als ich."],[ICH,"Wer hat dich geschickt?"],["Dieb","Der mit der gelben Weste. Stang. Arbeitet für Rolvering. Zwanzig Taler hat er geboten. Zwanzig!"],[ICH,"Und was will Rolvering mit einem Kompass?"],["Dieb","Das hat er nicht gesagt. Er hat nur gesagt: Bevor es das Reents-Kind tut."],["Dieb","Ich heiße Siggi. Falls das … hilft."]]):return false
	var w0:=await a.wahl("Was machst du mit Siggi?",["Lauf. Du schuldest mir was","Du erklärst das der Stadtwache"]);if w0<0:return false
	if w0==0:Folgen.merke("siggi_frei");Spiel.ruf(di,"Siggi vergisst nichts! Außer Geburtstage!",3.0)
	else:Folgen.merke("siggi_wache");Folgen.plus({"wache":1});Spiel.ruf(di,"Och nö.",2.0)
	var f:PackedVector3Array=[];var kn:=Spiel.netz.gehknoten(di.global_position);for e in Spiel.netz.gehk[kn]:f.append_array(e[1]);break
	di.t=Passant.T.ROLLE;di.geh(f,3.4,"laufen");Ton.spiele("nehmen",-4.0);h.hinweis("Der Kompass des Knurrhahns erhalten",4.0);a.sicher(3)
	var hk:=_hauke()
	if not await a.sprich("Bring den Kompass zu Hauke",hk,[["Hauke Tamms","Da ist er ja, der alte Sturkopf. Zeigt immer noch daneben."],[ICH,"Er ist schwerer, als er sein dürfte."],["Hauke Tamms","Gib mal her. Dein Onkel hat Dinge gern doppelt gebaut …"],["Hauke Tamms","Siehst du? Der Boden geht auf. Ein Zettel."]]):return false
	if not await a.zettel("Der Zettel aus dem Kompass","H 7 · Dienstag und Freitag · 3 Uhr\n40 Kisten «Fischmehl»\nJ. schaut weg."):return false
	return await a.gespraech(hk,[["Hauke Tamms","H sieben. Das ist Halle 7, drüben im Frachthafen."],[ICH,"Und wer ist J.?"],["Hauke Tamms","Frag jemanden, der Fragen sammelt. Inken Sörgel vom Haversunder Boten. Sie schreibt seit Monaten über Rolvering. Gedruckt wird davon nichts."]])
# ==== 3 Der Mann mit der Weste ================================================
func _weste(ab:int)->bool:
	var h:=Spiel.hud;a.bahn_zu=true;a.offen.append("bote")
	if ab<1:
		if not await a.gespraech(_inken(),[["Inken Sörgel","Haversunder Bote. Geburtstage und entlaufene Katzen bitte nebenan."],[ICH,"Mika Reents. Jonte war mein Onkel."],["Inken Sörgel","Oh. Mach die Tür zu."],["Inken Sörgel","Elf Artikel über Rolvering habe ich geschrieben. Keiner ist erschienen. Rate, wem seit dem Frühjahr dieses Haus gehört."],[ICH,"Wir haben das hier gefunden. H 7, drei Uhr, J. schaut weg."],["Inken Sörgel","Stang, der mit der gelben Weste, ist Rolverings rechte Hand. Er sitzt jeden Abend im Trockenen Anker, und danach geht er spazieren. Immer allein, immer im Bogen."],["Inken Sörgel","Häng dich an ihn. Unauffällig. Und wenn er jemanden trifft, mach ein Foto. Hier, meine Kamera."]]):return false
		if not await a.zeitsprung(20.7,"Am Abend, vor dem Trockenen Anker",b(31,187.2),.75):return false
		a.sicher(1)
	var st:=a.person("Dierk Stang",b(18.9,173.2),0.0,"stehen1");st.fest_y=-999.0;st.setze(b(18.9,173.2),0.0);h.hinweis("Bleib auf Abstand. Dreht er sich um, geh hinter Autos und Kisten in Deckung: {deckung} oder {ducken}.",9.0);Ton.musik("spannung")
	var ja:=a.person("Wachführer Janssen",b(58.5,131.5),0.0,"warten")
	var weg:=[[[6,173.6],[4.25,168],[4.25,130]],[[4.25,96],[4.25,84],[12,82.4],[26,82.4]],[[50,82.4],[57,85],[58,98]],[[58.2,129.2]]];var mi:=[0.0,0.0];var je:=_beobachtet.bind(st,mi)
	for i in weg.size():
		var w:PackedVector3Array=[];for p in weg[i]:w.append(b(p[0],p[1]))
		st.geh(w,1.55,"gehen2");a._ziel("Folge dem Mann mit der Weste, ohne dass er dich bemerkt",st,{"farbe":Hud.SIGNAL,"nah":0.0})
		while not st.pfad.is_empty() or st.v>0.0:
			if not await a.warte(.05) or not je.call(.05,false):return false
		if i==weg.size()-1:break
		var u:=0.0;var drehung:=[.9,3.3,4.6];st.fig.spiele("stehen1",.3);var blick:=st.rotation.y
		while u<drehung[2]:
			u+=.05;if u>drehung[0] and u<drehung[0]+.06:st.ziel_blick=blick+PI;st.dreht=true;st.fig.spiele("umsehen",.4)
			if u>drehung[1] and u<drehung[1]+.06:st.ziel_blick=blick;st.dreht=true
			if not await a.warte(.05) or not je.call(.05,u>drehung[0] and u<drehung[1]):return false
	h.messer=[];st.schau(ja.global_position);ja.schau(st.global_position);st.fig.spiele("reden1",.4);ja.fig.spiele("hoeren1",.4);var nah:=func()->bool:
		if s().global_position.distance_to(st.global_position)<6.5 and s().sicht(st):a.scheitere("Du warst zu nah. Sie haben dich gesehen.");return false
		return true
	if not await a.gehe("Schleich dich nah genug heran, um zu lauschen",b(58,112),12.0,{"je":nah,"farbe":Hud.GOLD}):return false
	a.rede([["Dierk Stang","Morgen kommt die Aldebaran. Diesmal das Doppelte."],["Wachführer Janssen","Das Doppelte heißt auch: doppelt für mich."],["Dierk Stang","Der Turm bleibt dunkel, Janssen. Dafür werden Sie bezahlt."],["Wachführer Janssen","Und der Reents-Nachwuchs? Im Bootshaus brennt wieder Licht."],["Dierk Stang","Um den kümmere ich mich."]])
	var foto:=[false];var p:=Spiel.punkt(s().global_position,"Foto machen",func():foto[0]=true,3.0,func():return s().sicht(st) and s().global_position.distance_to(st.global_position)<27.0 and Spiel.kamera.vorn().dot((st.brust()-Spiel.kamera.c.global_position).normalized())>.86,3.0);a.punkte.append(p);a._ziel("Fotografiere die beiden",st,{"nah":0.0,"farbe":Hud.SIGNAL})
	while not foto[0]:
		p.ort=s().global_position+s().vorn()*.4
		if not await a.warte(.05) or not nah.call():return false
	Spiel.punkt_weg(p);h.foto();Ton.spiele("foto",-3.0);h.still();h.ziele=[];Ton.musik("");a.sicher(2)
	if not await a.warte(1.2):return false
	var ik:=_inken();if not await a.sprich("Bring das Foto zu Inken",ik,[["Inken Sörgel","Lass sehen. … Das ist Janssen! Der Wachführer persönlich."],[ICH,"J. schaut weg."],["Inken Sörgel","Und lässt sich dafür bezahlen. Aber zwei Männer in einer Gasse druckt mir keiner. Wir brauchen etwas mit Stempel drauf."],["Inken Sörgel","Die Frachtpapiere liegen im Büro von Halle 7. Komm wieder, wenn du bereit bist. Und zieh leise Schuhe an."]]):return false
	return true
## Misstrauen des Beschatteten; false = aufgeflogen
func _beobachtet(dt:float,schaut:bool,st:Passant,mi:Array)->bool:
	var sp:=s();var d:=sp.global_position-st.global_position;var l:=d.length();d.y=0;var f:=Vector3(-sin(st.rotation.y),0,-cos(st.rotation.y));var sieht:=_sicht(st,sp);var vorn:=d.normalized().dot(f)
	if sieht and vorn>.30 and l<27.0:var w:=1.0-clampf((l-6.0)/21.0,0.0,1.0);mi[0]+=dt*(.15+1.8*w*w)*(1.0 if schaut else .7)*(.55 if sp.geduckt>.5 else 1.0)*Einstellungen.wachsam()
	elif l<4.6 and sieht:mi[0]+=dt*(.75 if sp.geduckt<.5 else .3)*Einstellungen.wachsam()
	else:mi[0]=maxf(0.0,mi[0]-dt*.22)
	mi[1]=mi[1]+dt if l>46.0 else maxf(0.0,mi[1]-dt*2.0);Spiel.hud.messer=[[st,mi[0]]]
	if mi[1]>2.0:Spiel.hud.hinweis("Du verlierst ihn!",.6)
	if mi[0]>=1.0:Spiel.ruf(st,"Verfolgst du mich etwa?",2.5);a.scheitere("Stang hat dich bemerkt.");return false
	if mi[1]>9.0:a.scheitere("Du hast Stang verloren.");return false
	return true
func _sicht(st:Passant,sp:Spieler)->bool:
	var w:=st.get_world_3d().direct_space_state
	for p in [sp.brust(),sp.kopf()]:if w.intersect_ray(PhysicsRayQueryParameters3D.create(st.kopf(),p,1|4)).is_empty():return true
	return false
# ==== 4 Nachtschicht ==========================================================
func _nachtschicht(ab:int)->bool:
	var h:=Spiel.hud;Spiel.fahndung_aus=true
	if ab<1:
		if not await a.gespraech(_inken(),[["Inken Sörgel","Also: Das Büro ist hinten in der Halle, auf der Seeseite … nein, auf der Straßenseite. Rechts, über den Hinterhof."],["Inken Sörgel","Fünf Wachleute. Rolverings eigene, keine Stadtwache. Zwei drehen draußen ihre Runden."],[ICH,"Und wenn sie mich sehen?"],["Inken Sörgel","Dann sei schnell. Oder sei stärker. Beides besser: Sei gar nicht erst da."]]):return false
		if not await a.zeitsprung(2.4,"2:24 Uhr nachts, Hafenstraße",b(236,190.5),-1.57):return false
		a.sicher(1)
	var wa:=[];var gz:=[0];remove_meta("treu")
	for x in [["Security_Male_01",262,197.5,0.0,[[262,197.5],[306,197.5]]],["Security_Female_01",306,237,PI,[[306,237],[262,237]]],["Security_Male_01",274,221,0.0,[[274,221],[274,206],[281,206],[281,221]]],["Security_Female_01",287,227,0.0,[[287,227],[287,212],[278,214],[287,214]]],["Security_Male_01",291,209,PI,[]]]:
		if wa.is_empty() and Folgen.hat("umschlag_treu") and not has_meta("treu"):set_meta("treu",true);h.hinweis("Der Wachmann am Tor hat dich erkannt und macht Pause.",5.0);continue   # Zwischenspiel z1
		var e:=a.gegner(x[0],x[1],x[2],x[3],"schlaeger",62.0,x[4]);e.folgt_nicht=true;e.entdeckt_neu.connect(func():gz[0]+=1);wa.append(e)
	Ton.musik("spannung")
	if ab<2:a.spaeter(1.5,func():h.hinweis("{ducken} zum Schleichen. Der Ring über einer Wache zeigt, wie aufmerksam sie ist.",7.0));a.spaeter(12.0,func():h.hinweis("Von hinten schaltest du ahnungslose Wachen mit {schlagen} lautlos aus.",7.0))
	if ab<2:
		if not await a.nimm("Hol die Frachtpapiere aus dem Büro in Halle 7",Spiel.ort("halle7","unterlagen"),"Papiere nehmen",2.0,{"hoch":.6}):return false
		s().fig.tu("aufheben",1.2)
		if not await a.zettel("Frachtpapiere der Aldebaran","40 Kisten Fischmehl, geprüft: F. Janssen\nDaneben, mit Bleistift:\n«davon 22 B.   Löschen nur bei dunklem Feuer.»"):return false
		a.sicher(2)
	if not await a.gehe("Verlass den Frachthafen, zurück zur Hafenstraße",b(233,190.5),7.0):return false
	Ton.musik("");for e in wa:if is_instance_valid(e) and not e.ko:e.a=Gegner.A.FEST
	var ik:=a.person("Inken Sörgel",b(229.5,190.8),-1.57,"stehen1");ik.fest_y=-999.0;ik.setze(b(229.5,190.8),-1.57)
	if not await a.gespraech(ik,[["Inken Sörgel","Du lebst. Zeig her … «Davon 22 B.»"],[ICH,"B wie …"],["Inken Sörgel","Bernstein. Ganze Strandabschnitte verschwinden seit Jahren über Nacht. Sie holen ihn vom Grund, unversteuert und ungemeldet, und verladen ihn, wenn der Turm dunkel ist."],[ICH,"Und Jonte hat es gesehen."],["Inken Sörgel","Ich fange heute noch an zu schreiben. Und du schlaf dich aus. Du siehst aus wie Fischmehl."]]):return false
	if gz[0]==0:s().geld+=60;h.hinweis("Niemand hat dich gesehen: +60 Taler",5.0);Ton.spiele("fund",-4.0)
	return await a.zeitsprung(17.3,"Am nächsten Nachmittag",Spiel.ort("boot","start"),PI)
# ==== 5 Kaikampf ==============================================================
func _kaikampf(ab:int)->bool:
	var h:=Spiel.hud;Spiel.fahndung_aus=true;a.bahn_zu=true
	if ab<1:
		var bi:Passant=a._wartet_l if is_instance_valid(a._wartet_l) else await a.tresen("Sprich mit Birte","cafe");if bi==null:return false
		if not await a.gespraech(bi,[["Birte Lönn","Mika! Endlich! Drei Kerle waren hier und haben nach dir gefragt. Die Sorte, die Stühle erst umwirft und sich dann setzt."],[ICH,"Wo sind sie hin?"],["Birte Lönn","Zum Kai. Zu Hauke!"]]):return false
		a.sicher(1)
	var hk:=a.person("Hauke Tamms",b(-108,187.2),PI*.5,"hocken");var l:=[]
	if ab<2:
		for x in [["Male_Adult_09",-110.6,186.2,-1.4],["Construction_Male_07",-109.8,188.9,-.9],["Delivery_Male_01",-112.4,187.6,-1.57]]:var e:=a.gegner(x[0],x[1],x[2],x[3],"schlaeger",70.0);e.a=Gegner.A.FEST;l.append(e)
		var z:=[85.0 if Einstellungen.schwer>0 else 120.0]
		if not await a.gehe("Lauf zu Hauke an die Kaimauer, schnell!",hk,11.0,{"farbe":Hud.SIGNAL,"zu_fuss":true,"je":func()->bool:
			z[0]-=a._dt;h.zeit_bis=z[0]
			if z[0]<=0.0:a.scheitere("Du kamst zu spät zu Hauke.");return false
			return true}):return false
		h.zeit_bis=-1.0;for e in l:e.schau(s().global_position)
		if not await a.rede([["Schläger","Da ist ja der Nachwuchs. Schönen Gruß von Herrn Rolvering."]]):return false
		Ton.musik("kampf");for e in l:e.a=Gegner.A.RUHE;e.letzte=s().global_position;e.alarm(false)
		h.hinweis("{schlagen} zuschlagen. Leuchtet ein rotes ! auf, schlag genau dann zu: Konter! {rolle} weicht aus.",9.0)
		if not await a.besiege("Wehr die Schläger ab",l):return false
		a.sicher(2)
	Ton.musik("kampf");var st:=a.gegner("Business_Male_04",-92,180.5,1.57,"schlaeger",210.0);st.waffe_nehmen("brecheisen");st.schad_nah=11.0;st.name_anzeige="Dierk Stang";st.a=Gegner.A.FEST;var l2:=[a.gegner("Male_Adult_11",-90,182,1.57,"schlaeger",60.0),a.gegner("Construction_Male_03",-88,180,1.57,"schlaeger",60.0)]
	for e in l2:e.a=Gegner.A.FEST
	st.gehe_zu(b(-98,184),1.6);for i in 2:l2[i].gehe_zu(b(-96+i*1.5,186-i*3.0),1.6)
	if not await a.rede([["Dierk Stang","Muss man denn alles selbst machen? Dein Onkel hat auch nicht gehört."]]):return false
	l=[st,l2[0],l2[1]];for e in l:e.a=Gegner.A.RUHE;e.letzte=s().global_position;e.alarm(false)
	h.fortschritt_name="Dierk Stang"
	if not await a.besiege("Besiege Stang und seine Leute",l,{"je":func()->bool:h.fortschritt_=st.leben/st.leben_max if not st.ko else -1.0;return true}):return false
	h.fortschritt_=-1.0;Ton.musik("");hk.ruhe="stehen1";hk.fig.spiele("stehen1",.8);a.sicher(3)
	if not await a.sprich("Sieh nach Hauke",hk,[["Hauke Tamms","Uff. Nicht schlecht für jemanden aus der Großstadt."],[ICH,"Bist du verletzt?"],["Hauke Tamms","Nur mein Stolz. Der ist aber auch schon alt."],["Hauke Tamms","Und was machen wir mit dem da? Stang wacht gleich wieder auf."]]):return false
	var w1:=await a.wahl("Dierk Stang liegt am Boden.",["Bindet ihn an den Poller. Die Wache soll ihn holen","Lass ihn laufen. Aber er verlässt die Stadt"]);if w1<0:return false
	if w1==0:Folgen.merke("stang_haft");Folgen.plus({"wache":1})
	else:Folgen.merke("stang_weg");Folgen.plus({"hafen":-1})
	if not await a.gespraech(hk,[["Hauke Tamms","An den Poller. Mit Schleife. Das macht man hier so mit Dingen, die abgeholt werden." if w1==0 else "Du lässt ihn gehen? Na. Manche kommen als Freund zurück. Manche als Stang."],["Hauke Tamms","Schau mal, was Stang verloren hat: sein Brecheisen. Und einen Schlüssel. Da steht «Leuchtturm» drauf."],[ICH,"Dann hat er ihn ausgemacht."],["Hauke Tamms","Und du machst ihn wieder an. Aber nicht heute. Erzähl es Inken."]]):return false
	s().gib("brecheisen");h.hinweis("Brecheisen und Leuchtturmschlüssel erhalten. {waffe} wechselt die Waffe.",6.0);Ton.spiele("nehmen",-4.0);return true
# ==== 6 Heisse Fracht =========================================================
func _fracht(ab:int)->bool:
	var h:=Spiel.hud
	if ab<1:
		if not await a.gespraech(_inken(),[[ICH,"Wir haben den Schlüssel zum Leuchtturm. Und Stang hat Kopfschmerzen."],["Inken Sörgel","Dann werden sie nervös. Rolvering lässt schon umladen: Vor Halle 5 steht ein Lieferwagen voller Kisten."],["Inken Sörgel","Wenn ich eine einzige davon auf den Tisch stellen könnte …"],[ICH,"Warum eine? Ich bringe den ganzen Wagen."],["Inken Sörgel","Mika! Janssens Leute werden dich jagen! … Fahr zu Frauke in den Möwenweg. Die hat eine Garage und keine Angst."]]):return false
		if not await a.zeitsprung(21.4,"21:24 Uhr, Hafenstraße",b(232,190.5),-1.57):return false
		a.sicher(1)
	var v:Fahrzeug;var wa:=[]
	if ab<2:
		v=a.auto("rolvering",b(213,234),PI*.5);v.kraft=6400.0;v.robust=1.8
		for x in [["Construction_Male_03",209.6,231.5,PI],["Male_Adult_09",217.6,232.0,PI*.5]]:var e:=a.gegner(x[0],x[1],x[2],x[3],"schlaeger",62.0);e.folgt_nicht=true;wa.append(e)
		Spiel.fahndung_aus=true
		if not await _einsteigen(v,"Stiehl den Lieferwagen vor Halle 5"):return false
		h.hinweis("{gas} Gas   {bremse} Bremse   {handbremse} Handbremse   {aktion} aussteigen",7.0);a.sicher(2,b(213,238),0.0)
	else:v=a.auto("rolvering",b(213,234),PI*.5);v.kraft=6400.0;v.robust=1.8;s().versetze(b(213,237.5)+Vector3.UP*.05,0.0);s().einsteigen(v);v.licht_an=true
	Spiel.fahndung_aus=false;Ton.musik("jagd");Spiel.letzter_ort=v.global_position
	if not await a.warte(2.0):return false
	Spiel.ruf(s(),"",.1);a.rede([["Funk der Stadtwache","An alle Streifen: Lieferwagen der Reederei gestohlen. Anhalten. Befehl von Wachführer Janssen."]]);Spiel.fahndung_setzen(3);Spiel._wt=10.0;var heil:=_heil.bind(v)
	while Spiel.fahndung>0:
		if s().auto==v:a._ziel("Häng die Stadtwache ab. Fahr schnell, bieg oft ab",Vector3.INF,{})
		else:a._ziel("Steig wieder in den Lieferwagen",v,{})
		for i in 6:if not await a.warte(.05) or not heil.call():return false
	Ton.musik("");a.sicher(2,b(213,238),0.0);var fr:=a.person("Frauke",b(-316,83.6),PI*.5,"stehen1");var ik:=a.person("Inken Sörgel",b(-317.4,84.6),PI*.4,"stehen1");ik.fest_y=-999.0
	while true:
		if s().auto==v and Spiel.fahndung>0:a._ziel("Häng erst die Stadtwache ab",Vector3.INF,{})
		elif s().auto==v:a._ziel("Bring den Lieferwagen zu Frauke in den Möwenweg",b(-310,80.5),{"r":7.0})
		else:a._ziel("Steig wieder in den Lieferwagen",v,{})
		for i in 6:if not await a.warte(.05) or not heil.call():return false
		if v.global_position.distance_to(b(-310,80.5))<9.0 and v.linear_velocity.length()<2.5 and Spiel.fahndung==0:break
		if v.global_position.distance_to(b(-310,80.5))<14.0 and Spiel.fahndung>0:h.hinweis("Erst die Stadtwache abhängen!",1.0)
		elif v.global_position.distance_to(b(-310,80.5))<13.0 and s().auto==v:h.hinweis("Halt hier an",1.0)
	h.ziele=[];if s().auto:s().aussteigen()
	v.set_meta("zu",true)
	if not await a.gespraech(fr,[["Frauke","Dreißig Jahre zur See, und so schlecht eingeparkt hat noch keiner."],[ICH,"Es ging etwas hektisch zu."],["Inken Sörgel","Mach auf, mach auf! … Frauke, halt mal die Lampe.","Frauke"],["Frauke","Das ist kein Fischmehl. Das ist Bernstein. Für das, was da liegt, kannst du den Möwenweg kaufen. Beide Seiten.","Inken Sörgel"],["Inken Sörgel","Morgen steht es in der Zeitung. Auf Seite eins. Und wenn ich sie selbst setze."],["Frauke","Und morgen Nacht kommt das Schiff. Triff mich dann an der Mole, Mika. Bring den Schlüssel mit."]]):return false
	return true
func _heil(v:Fahrzeug)->bool:
	if not is_instance_valid(v) or v.leben<=0.0:a.scheitere("Der Lieferwagen ist Schrott.");return false
	return true
func _einsteigen(v:Fahrzeug,text:String)->bool:
	a._ziel(text,v,{"farbe":Hud.SIGNAL,"hoch":2.6})
	while s().auto!=v:
		if not await a.warte(.05) or not _heil(v):return false
	return true
# ==== 7 Leuchtfeuer ===========================================================
const KISTEN:=[[-147.6,214,.1],[-144.4,221,.3],[-147.4,229,-.2],[-144.6,238,.1],[-147.6,247,.2],[-144.4,256,-.1],[-147.4,266,.15],[-139.6,288,.5],[-133.4,297,.55],[-129.6,311,.5],[-121.6,320,.6],[-112.8,331,.9],[-103.6,346,.95],[-92.2,349,.9],[-83.4,362,.9],[-70.6,365,1.0],[-59.4,376,1.05],[-48.0,376.5,1.0],[-40.0,387,1.1]]
func _leuchtfeuer(ab:int)->bool:
	var h:=Spiel.hud;var sp:=s();Spiel.fahndung_aus=true
	if ab<1:
		if not await a.gespraech(a.person("Frauke",b(-143,200),PI*.5),[["Frauke","Der Bote ist heute nicht erschienen. Janssen hat die Druckerei versiegelt."],[ICH,"Dann war alles umsonst?"],["Frauke","Ach was. Dann müssen es eben alle sehen. Heute Nacht läuft die Aldebaran ein, ohne ein einziges Licht. Wenn da oben der Turm brennt, schaut die ganze Stadt zu."],["Frauke","Rolvering weiß das auch. Auf der Mole stehen seine Leute, und die haben mehr als Fäuste."],["Frauke","Nimm Jontes alte Dienstpistole. Er war mal beim Zoll, wusstest du das? Er hat sie nie benutzt. Du hoffentlich auch nicht oft."]]):return false
		sp.gib("pistole",36);sp.magazin=12;sp.waffe_nehmen("pistole")
		if not await a.zeitsprung(23.6,"23:36 Uhr, auf der Mole",b(-146,206),PI):return false
		a.sicher(1)
	if not sp.hat_waffe("pistole"):sp.gib("pistole",36)
	sp.waffe_nehmen("pistole");for k in KISTEN:
		var o:=b(k[0],k[1]);o.y=2.62;var hoch:=int(absf(k[0]*7.0))%3==0;a.ding("kiste1",o,k[2],Vector3(1.0,1.0,1.0));if hoch:a.ding("fass",o+Vector3(.9 if int(k[1])%2==0 else -.9,0,.3),0.0,Vector3(.6,.9,.6))
	Ton.musik("kampf");a.spaeter(.8,func():h.hinweis("{zielen} zielen   {schiessen} schießen   {laden} nachladen",7.0));a.spaeter(9.0,func():h.hinweis("{deckung} an einer Kiste: Deckung nehmen. Zum Schießen zielst du aus der Deckung heraus.",8.0))
	var w1:=[["Security_Male_01",-146,236],["Male_Adult_09",-145,250],["Security_Female_01",-147,258]];var w2:=[["Male_Adult_11",-136,293],["Security_Male_01",-124,318],["Delivery_Male_01",-116,328],["Security_Female_01",-108,340]];var w3:=[["Security_Male_01",-72,366],["Male_Adult_09",-55,376],["Security_Female_01",-42,382],["Construction_Male_07",-38,385]];var i:=1
	for w in [w1,w2,w3]:
		if ab<=i:
			var l:=[];for x in w:var e:=a.gegner(x[0],x[1],x[2],.0,"schuetze",58.0);e.treff=.30;e.weite_sicht=36.0;l.append(e)
			if not await a.besiege("Räum den Weg zum Leuchtturm frei",l):return false
			sp.munition+=12;h.hinweis("Munition gefunden: +12 Schuss",3.0);a.sicher(i+1)
		i+=1
	if ab<=4:
		Ton.musik("spannung");if not await a.nimm("Schließ den Leuchtturm auf",Vector3(-25.6,2.7,387.9),"Aufschließen und hinaufsteigen",2.2):return false
		Ton.spiele("tuer_auf",-3.0);sp.fest(true);await h.blende(1.0,.7);sp.fest(false);sp.versetze(Spiel.ort("leuchtturm","oben")+Vector3.UP*.05,PI);sp.waffe_nehmen("faust");a.sicher(5);h.blende(0.0,1.0)
	var schiff:=a.ding("kutter1",Vector3(170,-.2,640),1.9);schiff.scale=Vector3.ONE*3.4;schiff.visibility_range_end=2000.0 if schiff is GeometryInstance3D else 0.0
	if not await a.nimm("Leg den Hebel um",Spiel.ort("leuchtturm","licht")-Vector3.UP*1.3,"Leuchtfeuer einschalten",4.2,{"dy":4.0}):return false
	Ton.spiele("hebel",-2.0);var lf:=Leuchtfeuer.an(Spiel.welt);lf.rotation.y=2.6;Spiel.in_gespraech=true;sp.fest(true);h.leiste=1.0;Ton.musik("finale");Spiel.kamera.fliege([[Vector3(-46,27,404),Vector3(-26,26,392)],[Vector3(-78,24,440),Vector3(-26,24,392)],[Vector3(-70,30,330),Vector3(20,16,470)],[Vector3(-30,16,250),Vector3(-26,24,392)],[Vector3(8,9,196),Vector3(-26,24,392)]],15.0);a.spaeter(3.0,func():Ton.spiele("nebelhorn",-3.0))
	a.rede([[ICH,"Komm schon … ja! Da ist es!"],["Inken Sörgel","Mika? Hörst du mich? Der ganze Kai steht voller Leute! Alle sehen das Schiff!"],["Frauke","Sechsundzwanzig Meter hoch und kein bisschen eingerostet. Jonte wäre stolz."]])
	while not Spiel.kamera.flug_fertig():
		if not await a.warte(.05):Spiel.in_gespraech=false;return false
	Spiel.in_gespraech=false;h.leiste=0.0;await h.blende(1.0,.8);sp.fest(false);Spiel.kamera.frei();return await a.zeitsprung(9.0,"Am nächsten Morgen",Spiel.ort("boot","start"),PI)
# ==== 8 Sturmnacht ============================================================
func _sturmnacht(ab:int)->bool:
	var h:=Spiel.hud;var sp:=s();Spiel.fahndung_aus=true
	if ab<1:
		if not await a.gespraech(_hauke(),[["Hauke Tamms","Die Aldebaran liegt fest. Die halbe Stadt hat ihre Ladung gesehen, da traut sich nicht mal Janssen, sie auslaufen zu lassen."],[ICH,"Und Rolvering?"],["Hauke Tamms","Ist an Bord. Heute Nacht kommt Sturm, und im Sturm schaut keiner hin. Dann will er weg."],["Hauke Tamms","Tietje von der Wache steht auf unserer Seite. Sie braucht aber jemanden, der ihn aufhält, bis sie da ist."],[ICH,"Leih mir dein Auto, Hauke."],["Hauke Tamms","Der zweite Gang klemmt. Der dritte auch. Viel Glück."]]):return false
		if not await a.zeitsprung(21.6,"21:36 Uhr. Der Sturm ist da.",b(-106,186.4),PI*.5):return false
		a.sicher(1)
	_sturm();var au:Fahrzeug
	if ab<2:
		au=a.auto("kombi",b(-101,180.0) if false else Vector3(-101,Spiel.welt.hoehe(-101,180.2),180.2),-PI*.5,1);h.hinweis("Haukes Wagen steht bereit.",4.0);Ton.musik("spannung")
		if not await a.gehe("Fahr zum Frachthafen",b(236,190.5),14.0):return false
		a.sicher(2,b(236,190.5),-1.57)
	if not sp.hat_waffe("pistole"):sp.gib("pistole",24)
	if ab<3:
		sp.munition=maxi(sp.munition,24);Ton.musik("kampf")
		var l:=[];var wer:=[["Security_Male_01",316,212],["Male_Adult_09",324,226],["Security_Female_01",334,214],["Security_Male_01",342,232],["Delivery_Male_01",352,216],["Security_Female_01",360,236],["Male_Adult_11",366,226]]
		if Folgen.hat("streik"):wer=wer.filter(func(x:Array)->bool:return not String(x[0]).begins_with("Male_Adult"));a.rede([["Jette Brandt","Kein Hafenarbeiter steht heute für ihn. Es sind nur noch die mit den Uniformen!"]])
		if Folgen.hat("bohlen_hilft"):wer.pop_back();h.hinweis("Bohlen hat einen Teil der Wache an Land geschickt.",5.0)
		if Folgen.hat("bohlen_verraten"):wer.append(["Security_Male_01",348,222])
		for x in wer:var e:=a.gegner(x[0],x[1],x[2],1.57,"schuetze",62.0);e.treff=.32;e.weite_sicht=34.0;l.append(e)
		if not await a.besiege("Kämpf dich zum Frachter durch",l):return false
		sp.munition+=12;sp.kaffee+=1;h.hinweis("+12 Schuss, ein Kaffee aus der Thermoskanne",3.5);a.sicher(3)
	var ro:Passant
	if ab<4:
		Ton.musik("spannung");var dp:=Spiel.ort("frachter","deck");ro=a.person("Eckhard Rolvering",dp+Vector3(-1.0,0,2.9),0.0,"stehen1",true);var bo:=a.person("Kapitän Bohlen",dp+Vector3(1.0,0,3.4),.15,"stehen1",true)
		if not await a.gehe("Geh an Bord der Aldebaran",dp,3.2,{"dy":1.6,"zu_fuss":true}):return false
		sp.waffe_nehmen("faust")
		if not await a.gespraech(ro,[["Eckhard Rolvering","Reents. Ihr seid wie Rost. Man streicht drüber, und im Frühjahr seid ihr wieder da."],[ICH,"Was ist mit meinem Onkel passiert?"],["Eckhard Rolvering","Er hat gewinkt. Mit der Lampe, wie ein Narr. Wir haben nur das Feuer ausgemacht. Den Rest hat die See erledigt."],["Kapitän Bohlen","Das stimmt nicht.",ICH],["Kapitän Bohlen",("Das Fieber, die Mullbinden, der Kaffee: Er lebt, Mika. Ich habe ihn herausgezogen." if Folgen.hat("bohlen_hilft") else ("Sie wollten es hören, vor allen: Er lebt. Ich habe ihn herausgezogen und versteckt." if Folgen.hat("bohlen_wort") else ("Er lebt. Obwohl Sie mit Janssen geredet haben. Ich habe ihn herausgezogen und versteckt." if Folgen.hat("bohlen_verraten") else "Ich habe ihn herausgezogen. Er lebt. Ich habe ihn versteckt, bevor Stang ihn finden konnte."))),ICH],[ICH,"Er … lebt?"],["Eckhard Rolvering","Bohlen, Sie sind entlassen!","Kapitän Bohlen"],["Kapitän Bohlen","Mika, er haut ab! Halt ihn auf!",ICH]]):return false
		if not await a.zeitsprung(22.0,"Rolvering flieht!",b(300,190.0),1.57):return false
		a.sicher(4,b(300,190.0),1.57)
	if ab<5:
		_sturm();au=a.auto("kombi",Vector3(300,Spiel.welt.hoehe(300,185.5),185.5),PI*.5,1);au.kraft=7200.0;au.v_max=36.0;sp.einsteigen(au);au.licht_an=true;Spiel.auto_gesperrt=true;Ton.musik("jagd")
		var fl:=a.auto("limousine",Vector3(268,Spiel.welt.hoehe(268,185.2),185.2),PI*.5,4);fl.licht_an=true;Spiel.verkehr._fahrer(fl,"Male_Adult_03");var ki:=Streifenwagen.neu(fl,"flucht");ki.tempo=15.5;fl.linear_velocity=Vector3(-9,0,0);au.linear_velocity=Vector3(-6,0,0);var ro_i:=[0];var rund:=[14,13,12,17,16,11,6,1,2,7,8,13,18,17,12,11,10,5,0,1,2,3,8,9,14]
		ki.route=_fluchtweg(19,rund);ki.ziel_ort=Vector3(0,0,0);h.fortschritt_name="Rolverings Wagen";fl.leben=70.0;var zeit:=0.0;a._ziel("Ramm Rolverings Wagen, bis er stehen bleibt",fl,{"farbe":Hud.SIGNAL,"hoch":2.4,"nah":0.0})
		while fl.leben>0.0:
			if not await a.warte(.05):return false
			if not is_instance_valid(ki) or fl.leben<=0.0:break
			zeit+=.05;h.fortschritt_=fl.leben/70.0;var e:=fl.global_position.distance_to(sp.global_position);ki.tempo=lerpf([14.5,17.5,19.0][Einstellungen.schwer],9.5,clampf((e-12.0)/60.0,0,1)) if e<95.0 else 4.0;if e<7.0:fl.leben-=.05*2.2
			if zeit>75.0:fl.leben-=.05*1.2
			if ki.fertig or ki.ri>=ki.route.size()-1:ki.fertig=false;ki.route=_fluchtweg(14,rund);ki.ri=0
			if au.leben<=5.0:au.leben=5.0
			if e>240.0:a.scheitere("Rolvering ist entkommen.");return false
		h.fortschritt_=-1.0;if is_instance_valid(ki):ki.queue_free()
		fl.steuern(0,0,true);fl.verkehr={};fl.linear_velocity*=.2;Wirkung.rauch(fl.global_position+Vector3.UP);Ton.spiele3d("krach",fl.global_position,2.0,.9,90.0);Ton.musik("");Zeit.ziel_regen=.25
		if not await a.warte(1.6):return false
		await h.blende(1.0,.6);Spiel.auto_gesperrt=false;if sp.auto:sp.aussteigen(true)
		fl.leeren()
		var o:=fl.global_position;var vor:=-fl.global_basis.z;vor.y=0;vor=vor.normalized();var re:=vor.cross(Vector3.UP);var rp:=o+vor*4.6+re*.4;rp.y=Spiel.welt.boden_y(rp.x,rp.z);ro=a.person("Eckhard Rolvering",rp,0.0,"nervoes");ro.fest_y=-999.0;ro.setze(rp,atan2(-vor.x,-vor.z));var ti:=a.person("Wachtmeisterin Tietje",rp+re*1.7+vor*.5,0.0,"stehen1");var pp:=rp+vor*1.7;pp.y=Spiel.welt.boden_y(pp.x,pp.z)+.05;sp.versetze(pp,atan2(vor.x,vor.z));ti.schau(ro.global_position);h.blende(0.0,.8)
		if not await a.gespraech(ro,[["Eckhard Rolvering","Das … das ist ein Missverständnis. Fischmehl! Alles Fischmehl!"],["Wachtmeisterin Tietje","Eckhard Rolvering, im Namen der Stadt Haversund: Hände auf den Rücken.","Eckhard Rolvering"],["Wachtmeisterin Tietje","Janssen sitzt schon. Er redet wie ein Wasserfall.",ICH],["Wachtmeisterin Tietje","Gute Arbeit, Reents. Die Frachtpapiere. Wem gibst du sie?",ICH]]):return false
		var w:=await a.wahl("Wem gibst du die Frachtpapiere?",["Tietje: Das Gericht soll sie zuerst sehen","Inken: Die ganze Stadt soll sie lesen"]);if w<0:return false
		Spiel.stand["ende"]=w;if not await a.zeitsprung(8.1,"Drei Tage später",b(26.4,-391.8),.85):return false
		a.sicher(5,b(26.4,-391.8),.85)
	Zeit.setze(8.1,.35,.34,0.0);Zeit.sturm=0.0;Ton.musik("titel");a.offen.append("huette")
	a.rede([["Inken Sörgel",("Titelseite, Mika! Mit Foto! Der Verlag gehört jetzt wieder uns." if int(Spiel.stand.get("ende",0))==1 else "Das Gericht hat alles. Rolvering, Janssen, Stang. Und ich darf endlich darüber schreiben.")],[ICH,"Bohlen hat gesagt: im Tannenwald. Vier Strich daneben. Genau da, wo der Kompass hinzeigt."]])
	var jo:=a.person("Jonte",Spiel.ort("huette","mitte"),PI*.5,"stehen1",true)
	if not await a.sprich("Folge dem Kompass zur Funkhütte",jo,[["Jonte","Da bist du ja. Du hast den Kompass gefunden."],[ICH,"Er zeigt vier Strich daneben."],["Jonte","Immer hierher. Seit dreißig Jahren. Ich dachte, darauf kommt nie einer."],[ICH,"Alle dachten, du bist tot, Onkel Jonte."],["Jonte","Das dachte ich auch, einen Moment lang. Dann hat mich dieser Bohlen am Kragen gehabt. … Von hier oben habe ich das Feuer gesehen, Mika. In der Nacht, als es wieder anging."],["Jonte","212 Stufen. Und keiner hat dir geholfen."],[ICH,"Doch. Ein paar schon."],["Jonte","Dann komm. Ich habe seit Wochen keinen Kaffee mehr gehabt. Schwarz. Ohne Zucker."],[ICH,"Zwei Löffel. Ich habe mit Birte gesprochen."]]):return false
	await h.blende(1.0,1.2);h.tafel("Haversund\n\nEnde");if not await a.warte(4.5):return false
	h.tafel("");sp.versetze(b(-128.5,186.6)+Vector3.UP*.06,-1.2);Spiel.leute.alle_weg();Spiel.verkehr.neu_ordnen();h.blende(0.0,1.5);return true
func _sturm()->void:Zeit.setze(Zeit.stunde,1.0,.9,1.0);Zeit.sturm=1.0;Zeit._wetter_t=900.0
func _fluchtweg(von:int,rund:Array)->PackedVector3Array:
	var o:PackedVector3Array=[];var n:=Spiel.netz;var v:=von;var alt:=-1
	for z in rund:
		for i in n.route(v,z):
			if alt>=0:o.append_array(n.bogen(alt,i))
			o.append_array(n.spuren[i].p);alt=i
		v=z
	return o
## Nach dem Ende: Jonte sitzt wieder am Kai
func nachher()->void:
	Spiel.hud.auftrag("","")
	if Folgen.hat("jonte_bruch") or Folgen.hat("jonte_aussage") or Spiel.neben.offen(Spiel.neben.finde("h5")):return
	var j:=a.person("Jonte",b(-118.5,187.6),0.0,"stehen1");j.ansprechbar=true;j.t=Passant.T.STEHT;j.rolle="bewohner";j.zeilen=["Der Knurrhahn wird wieder schwimmen. Hauke streitet schon mit der Farbe.","Ich trinke ihn ohne Zucker. Frag Birte nicht.","Schau abends mal zum Turm. Dreht sich schön, was?","Levke hat angerufen. Sie sucht noch Flaschen. Oder die Flaschen suchen sie."];j.set_meta("soll",[0,-118.5,187.6,"stehen1",0.0]);Spiel.hud.auftrag("","")
