class_name MenueMehr extends RefCounted
## Seiten fuer Inventar, Faehigkeiten, Aussehen, Werkstatt und Waffenhandel. Menue zeichnet und bedient, hier steht der Inhalt.
var m:Menue
func s()->Spieler:return Spiel.spieler
func _geschafft()->int:
	var n:=int(Spiel.stand.auftrag);for q in Neben.alle():if q.get("haupt",false) and Spiel.neben.stand(q.id)==2:n+=1
	return n
func _kachel(t:String,bild:String,zahl:String,f:Callable,info:="",an:=false)->Dictionary:return {"t":t,"kachel":bild,"zahl":zahl,"f":f,"info":info,"an":an}
func _wert(t:String,werte:Array,namen:Array,hol:Callable,setz:Callable,info:="",farben:=[])->Dictionary:return {"t":t,"werte":werte,"namen":namen,"hol":hol,"setz":setz,"info":info,"farben":farben}
func _taler()->String:return "Geld: %d Taler"%s().geld
## Wahr, wenn die Seite hier gebaut wurde
func seite(n:String)->bool:
	m.schau="";var teil:=n.get_slice(":",0);var nr:=int(n.get_slice(":",1)) if ":" in n else -1
	match teil:
		"rucksack":_rucksack()
		"koennen":_koennen()
		"aussehen":_aussehen()
		"rufen":_rufen()
		"werkstatt":_werkstatt()
		"w_kauf":_w_kauf()
		"w_auto":_w_auto(nr)
		"laden_schiff":_laden()
		"laden_teile":_teile()
		_:return false
	return true
func neu(n:String)->void:var i:=m.wahl;m._seite(n);m.wahl=clampi(i,0,m.liste.size()-1);m._auf=1.0;m._gewaehlt()
# ---- Inventar ----------------------------------------------------------------
func _rucksack()->void:
	var sp:=s();m.titel="Rucksack";m.text_="Leben %d von %d      Weste %d      %s"%[ceili(sp.leben),int(sp.leben_max),ceili(sp.ruestung),_taler()];m.liste=[]
	for id:String in sp.besitz:
		var w:Dictionary=Mensch.WAFFEN[id];var z:="";if w.has("magazin"):z="%d / %d"%[sp.magazin if id=="pistole" else int(sp.geladen.get(id,0)),sp.vorrat_von(id)]
		var info:String=w.info;if (sp.teile.get(id,[]) as Array).size()>0:info+="  Umbauten: "+", ".join((sp.teile[id] as Array).map(func(x:String)->String:return Spieler.TEILE[x].name))+"."
		m.liste.append(_kachel(w.name,id,z,m._nimm_waffe.bind(id),info,sp.waffe==id))
	for id:String in Rucksack.DINGE:if sp.rucksack.zahl(id)>0:m.liste.append(_kachel(Rucksack.DINGE[id].name,id,"×%d"%sp.rucksack.zahl(id),m._benutze.bind(id),Rucksack.DINGE[id].info))
	if sp.ruestung>0.5:m.liste.append(_kachel("Schutzweste","weste","%d %%"%ceili(sp.ruestung),func():m.unten="Du trägst sie schon.","Fängt 70 Prozent von Schlägen und Schüssen ab, bis sie durch ist. Gibt es bei Herrn Quast."))
	for p:String in ["schrot","leucht"]:if int(sp.patronen.get(p,0))>0:m.liste.append(_kachel(Mensch.PATRONEN[p].name,"mun_"+p,"×%d"%int(sp.patronen[p]),func():m.unten="Wird beim Nachladen benutzt.","Vorrat für die passende Waffe."))
	var pu:=sp.koennen.punkte(_geschafft());m.liste.append(m._k("Fähigkeiten und Talente"+("  (%d %s frei)"%[pu,"Punkt" if pu==1 else "Punkte"] if pu>0 else ""),func():m.auf("koennen"),"Was du kannst und was du noch lernen willst."))
	m.liste.append(m._k("Aussehen",_nur_frei.bind("aussehen"),"Figur, Kleidung, Haare und Rucksack."))
	if Garage.liste().size()>0:m.liste.append(m._k("Auto rufen",_nur_frei.bind("rufen"),"Die Werkstatt Möwe bringt dir deinen Wagen an die nächste Straße."))
	m.liste.append(m._k("Zurück",m.zurueck))
func _nur_frei(n:String)->void:
	if Spiel.auftraege.aktiv:m.unten="Das geht nicht während eines Auftrags."
	elif s().z!=Spieler.Z.FREI or Spiel.fahndung>0:m.unten="Das geht nur in Ruhe und zu Fuß."
	else:m.auf(n)
func _koennen()->void:
	var k:=s().koennen;var ge:=_geschafft();var pu:=k.punkte(ge);m.titel="Fähigkeiten";m.text_="Talentpunkte: %d. Einen gibt es je drei Stufen und für jeden Auftrag."%pu;m.liste=[]
	for id:String in Faehigkeiten.ART:var st:=k.stufe(id);m.liste.append({"t":Faehigkeiten.ART[id].name,"balken":k.anteil(id),"wert":"Stufe %d"%st if st<Faehigkeiten.HOECHST else "Meister","info":Faehigkeiten.ART[id].info,"f":func():pass})
	for id:String in Faehigkeiten.TALENTE:
		var t:Dictionary=Faehigkeiten.TALENTE[id];var st:="gelernt" if k.hat(id) else ("lernen" if k.kann_lernen(id,ge) else ("erst „%s“"%Faehigkeiten.TALENTE[t.nach].name if t.has("nach") and not k.hat(t.nach) else "kein Punkt frei"))
		m.liste.append({"t":t.name,"wert":st,"an":k.hat(id),"info":t.info,"f":_lerne.bind(id)})
	m.liste.append(m._k("Zurück",m.zurueck))
func _lerne(id:String)->void:
	var sp:=s()
	if sp.koennen.hat(id):m.unten="Das kannst du schon.";return
	if not sp.koennen.lerne(id,_geschafft()):m.unten="Dafür fehlt dir noch etwas.";Ton.spiele("leer",-10.0);return
	sp.leben_max_neu();sp.rucksack.mehr=sp.koennen.taschen();Ton.spiele("erfolg",-8.0);neu("koennen");m.unten="Gelernt: %s"%Faehigkeiten.TALENTE[id].name
# ---- Aussehen ----------------------------------------------------------------
func _look()->Dictionary:
	if not Spiel.stand.get("look") is Dictionary:Spiel.stand["look"]={}
	return Spiel.stand.look
func _aussehen()->void:
	m.titel="Aussehen";m.schau="figur";var l:=_look();var fw:=Kleidung.FARBEN.map(func(x:Array)->String:return x[1]);var fn:=Kleidung.FARBEN.map(func(x:Array)->String:return x[0]);m.liste=[]
	var nam:=[];for i in Kleidung.FIGUREN.size():nam.append("%d von %d"%[i+1,Kleidung.FIGUREN.size()])
	m.liste.append(_wert("Figur",Kleidung.FIGUREN,nam,func()->Variant:return s().fig.modell,func(v:Variant)->void:Spiel.stand.modell=v;s().modell_wechseln(v);neu("aussehen")))
	for x in [["Oberteil","oben"],["Hose, Rock","unten"],["Schuhe","schuhe"]]:m.liste.append(_wert(x[0],fw,fn,_hol.bind(x[1]),_setz.bind(x[1]),"",fw))
	if Kleidung.hat_haar(s().fig):var hw:=Kleidung.HAARE.map(func(x:Array)->String:return x[1]);m.liste.append(_wert("Haare",hw,Kleidung.HAARE.map(func(x:Array)->String:return x[0]),_hol.bind("haar"),_setz.bind("haar"),"",hw))
	m.liste.append(_wert("Rucksack",[0,1,2,3,4,-1],["Segeltuch","Marine","Rot","Schwarz","Grün","Ohne"],func()->Variant:return int(l.get("sack",0)),func(v:Variant)->void:_look()["sack"]=v;s()._rucksack_an()))
	m.liste.append(m._k("Fertig",func():Spiel.speichern(false);m.zurueck()))
func _hol(k:String)->Variant:return String(_look().get(k,""))
func _setz(v:Variant,k:String)->void:_look()[k]=v;s().aussehen_neu()
# ---- Autos -------------------------------------------------------------------
func _lage(i:int)->String:
	var e:Dictionary=Garage.liste()[i];if e.get("hin",false):return "Schrott, wird repariert"
	return "steht bereit" if Spiel.garage.wagen.has(i) else "in der Werkstatt"
func _rufen()->void:
	m.titel="Auto rufen";m.text_=_taler()+"\nEin Anruf kostet 5 Taler, Abschleppen und Reparatur 30.";m.liste=[]
	for i in Garage.liste().size():var e:Dictionary=Garage.liste()[i];m.liste.append(_kachel(Garage.NAMEN[e.art],"auto_"+e.art,"30" if e.get("hin",false) else "5",_ruf.bind(i),_lage(i)))
	m.liste.append(m._k("Zurück",m.zurueck))
func _ruf(i:int)->void:
	var e:Dictionary=Garage.liste()[i];var p:=30 if e.get("hin",false) else 5
	if s().geld<p:m.unten="Dir fehlen %d Taler."%(p-s().geld);return
	if not Spiel.garage.rufe(i):m.unten="Hier kommt kein Wagen hin. Geh näher an eine Straße.";return
	s().geld-=p;Ton.spiele("kasse",-8.0);m.zu();Spiel.hud.hinweis("Dein %s steht in der Nähe. Das helle Zeichen zeigt ihn."%Garage.NAMEN[e.art],4.5)
func _werkstatt()->void:
	m.titel="Werkstatt Möwe";m.text_="„Wir reparieren alles. Außer Ehen.“\n"+_taler();m.liste=[m._k("Auto kaufen",func():m.auf("w_kauf"))]
	for i in Garage.liste().size():var e:Dictionary=Garage.liste()[i];m.liste.append({"t":Garage.NAMEN[e.art],"wert":_lage(i),"f":func():m.auf("w_auto:%d"%i),"info":"Umbauen, lackieren, abholen oder verkaufen."})
	m.liste.append(m._k("Zurück",m.zurueck))
func _w_kauf()->void:
	m.titel="Auto kaufen";m.text_=_taler();m.schau="auto";m.liste=[]
	for art:String in Garage.PREISE:
		var d:=_kachel(Garage.NAMEN[art],"auto_"+art,str(Folgen.preis(Garage.PREISE[art])),_kauf.bind(art),Garage.INFO[art]);d["neu"]=func():Spiel.garage.schau_auf({"art":art,"farbe":Garage.LACK[Garage.PREISE.keys().find(art)%Garage.LACK.size()][1]})
		m.liste.append(d)
	m.liste.append(m._k("Zurück",m.zurueck))
func _kauf(art:String)->void:
	if Garage.liste().size()>=8:m.unten="Mehr als acht Autos passen nicht auf den Hof.";return
	if not Spiel.garage.kaufe(art):m.unten="Dir fehlen %d Taler."%(Folgen.preis(Garage.PREISE[art])-s().geld);Ton.spiele("leer",-10.0);return
	Ton.spiele("kasse",-3.0);m.auf("w_auto:%d"%(Garage.liste().size()-1));m.stapel.pop_back();m.unten="Gehört jetzt dir."
func _w_auto(i:int)->void:
	if i<0 or i>=Garage.liste().size():m.liste=[m._k("Zurück",m.zurueck)];return
	var e:Dictionary=Garage.liste()[i];m.titel=Garage.NAMEN[e.art];m.text_=Garage.INFO[e.art]+"\n"+_taler();m.schau="auto";Spiel.garage.schau_auf(e,i);m.liste=[]
	for t:String in Garage.UMBAU:var st:=int(e.get(t,0));m.liste.append({"t":Garage.UMBAU[t].name,"punkte":[st,3],"wert":"%d Taler"%Garage.kosten(e,t) if st<3 else "voll","info":Garage.UMBAU[t].info,"f":_umbau.bind(i,t)})
	m.liste.append(_wert("Lack",Garage.LACK.map(func(x:Array)->String:return x[1]),Garage.LACK.map(func(x:Array)->String:return x[0]),func()->Variant:return String(e.farbe),func(v:Variant)->void:Spiel.garage.lackiere(i,v),"Lackieren geht aufs Haus.",Garage.LACK.map(func(x:Array)->String:return x[1])))
	m.liste.append(m._k("Abholen"+("  (Reparatur 30 Taler)" if e.get("hin",false) else ""),_abholen.bind(i),"Der Wagen steht auf dem Hof bereit."));m.liste.append(m._k("Verkaufen",_verkauf.bind(i),"Bringt etwa die Hälfte. Zweimal drücken."))
	m.liste.append(m._k("Zurück",m.zurueck));_sicher=false
var _sicher:=false
func ruhe()->void:_sicher=false   # Auswahl bewegt: Rueckfrage beim Verkaufen beginnt neu
func _abholen(i:int)->void:
	if Garage.liste()[i].get("hin",false):
		if s().geld<30:m.unten="Dir fehlen %d Taler."%(30-s().geld);return
		s().geld-=30;Ton.spiele("kasse",-8.0)
	Spiel.garage.hole(i);m.zu();Spiel.speichern(false)
func _umbau(i:int,t:String)->void:
	var e:Dictionary=Garage.liste()[i]
	if int(e.get(t,0))>=3:m.unten="Mehr geht nicht.";return
	if not Spiel.garage.umbauen(i,t):m.unten="Dir fehlen %d Taler."%(Garage.kosten(e,t)-s().geld);Ton.spiele("leer",-10.0);return
	Ton.spiele("eisen",-8.0,1.2);neu("w_auto:%d"%i);m.unten="Eingebaut."
func _verkauf(i:int)->void:
	if not _sicher:_sicher=true;m.unten="Wirklich verkaufen? Noch einmal drücken.";return
	var p:=Spiel.garage.verkaufe(i);Ton.spiele("kasse",-4.0);m.zurueck();m.unten="Verkauft für %d Taler."%p
# ---- Herr Quast --------------------------------------------------------------
func _laden()->void:
	var sp:=s();m.titel="Schiffsbedarf Quast";m.text_="„Alles, was schwimmt. Oder schwimmen soll.“\n"+_taler();m.liste=[]
	for id:String in Mensch.WAFFEN:
		var w:Dictionary=Mensch.WAFFEN[id];if not w.has("preis") or sp.hat_waffe(id) or (id=="pistole" and int(Spiel.stand.auftrag)<6):continue
		m.liste.append(_kachel(w.name,id,str(Folgen.preis(w.preis)),_kaufe.bind(id,int(w.preis)),w.info))
	for p:String in Mensch.PATRONEN:
		var passt:=sp.besitz.any(func(w:String)->bool:return Mensch.WAFFEN[w].get("mun","")==p);if not passt:continue
		var q:Dictionary=Mensch.PATRONEN[p];m.liste.append(_kachel("%d %s"%[q.zahl,q.name],"mun_"+p,str(Folgen.preis(q.preis)),_kaufe.bind("mun:"+p,int(q.preis)),"Du hast noch %d."%(sp.munition if p=="kugel" else int(sp.patronen.get(p,0)))))
	for x in [["weste","Leichte Weste",60,50.0],["weste2","Schwere Weste",130,100.0]]:if sp.ruestung<float(x[3]):m.liste.append(_kachel(x[1],"weste",str(Folgen.preis(x[2])),_kaufe.bind(x[0],x[2]),"Fängt 70 Prozent von Schlägen und Schüssen ab. Hält %d Punkte Schaden aus."%int(x[3])))
	if not sp.rucksack.voll("verband"):m.liste.append(_kachel("Verbandszeug","verband",str(Folgen.preis(12)),_kaufe.bind("verband",12),Rucksack.DINGE.verband.info))
	if sp.besitz.any(func(w:String)->bool:return Mensch.WAFFEN[w].has("magazin")):m.liste.append(m._k("Waffen umbauen",func():m.auf("laden_teile"),"Magazin, Lauf und Griffstück."))
	m.liste.append(m._k("Zurück",m.zurueck))
func _kaufe(was:String,grund:int)->void:
	var sp:=s();var p:=Folgen.preis(grund)
	if sp.geld<p:m.unten="Das reicht nicht. Dir fehlen %d Taler."%(p-sp.geld);Ton.spiele("leer",-10.0);return
	if was.begins_with("mun:") and sp.vorrat_voll(was.get_slice(":",1)):m.unten="Mehr kannst du nicht tragen.";return
	sp.geld-=p;Spiel.auftraege.bezahlt(p);Ton.spiele("kasse",-5.0);var satz:="Gekauft."
	if was=="verband":sp.rucksack.nimm("verband")
	elif was=="weste":sp.ruestung=50.0;satz="Sitzt. Atmen kannst du auch noch."
	elif was=="weste2":sp.ruestung=100.0;satz="Schwer wie ein Anker. Aber einer, der dich mag."
	elif was.begins_with("mun:"):var a:=was.get_slice(":",1);sp.patronen_dazu(a,int(Mensch.PATRONEN[a].zahl))
	else:sp.gib(was,int(Mensch.PATRONEN[Mensch.WAFFEN[was].mun].zahl) if Mensch.WAFFEN[was].has("mun") else 0);satz="%s liegt im Rucksack."%Mensch.WAFFEN[was].name
	Spiel.speichern(false);neu("laden_schiff");m.unten=satz
func _teile()->void:
	var sp:=s();m.titel="Waffen umbauen";m.text_=_taler();m.liste=[]
	for w:String in sp.besitz:
		if not Mensch.WAFFEN[w].has("magazin"):continue
		for t:String in Spieler.TEILE:var d:Dictionary=Spieler.TEILE[t];var da:=sp.hat_teil(w,t);m.liste.append({"t":"%s: %s"%[Mensch.WAFFEN[w].name,d.name],"an":da,"wert":"eingebaut" if da else "%d Taler"%Folgen.preis(d.preis),"info":d.info,"f":_teil.bind(w,t)})
	m.liste.append(m._k("Zurück",m.zurueck))
func _teil(w:String,t:String)->void:
	var sp:=s();if sp.hat_teil(w,t):m.unten="Ist schon eingebaut.";return
	var p:=Folgen.preis(Spieler.TEILE[t].preis);if sp.geld<p:m.unten="Dir fehlen %d Taler."%(p-sp.geld);Ton.spiele("leer",-10.0);return
	sp.geld-=p;Spiel.auftraege.bezahlt(p);if not sp.teile.has(w):sp.teile[w]=[]
	(sp.teile[w] as Array).append(t);Ton.spiele("eisen",-8.0,1.3);Spiel.speichern(false);neu("laden_teile");m.unten="Eingebaut."
