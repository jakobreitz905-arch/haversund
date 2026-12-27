class_name Ereignisse extends Node3D
## Zufaellige Begebenheiten beim freien Umherlaufen: Taschendieb, Panne, Tourist, Streit, Ueber Bord, Geldboerse, Hund, Rettungswagen, Verfolgungsjagd, Wettlauf.
## Dazu das Alltagsgerede: Leute unterhalten sich, gruessen, wundern sich ueber die Spielfigur.
signal takt
const FARBE:=Color(.55,.80,1.0)
const ALLE:=["taschendieb","panne","tourist","streit","ueber_bord","boerse","hund","notarzt","jagd","wettlauf","tourist","boerse","schutzgeld","begegnung","kontrolle"]
var akt:="";var _tok:=0;var _dt:=.016;var _t:=55.0;var _zuletzt:=[];var figuren:Array=[];var dinge:Array=[];var punkte:Array=[];var ziel:Array=[];var zahl:={}
var _plausch:=8.0;var _komm:=6.0;var _rad_t:=0.0;var _nass:=0.0
func _physics_process(dt:float)->void:
	var sp:=Spiel.spieler;if sp==null:return
	_dt=dt;takt.emit();Spiel.hud.neben=ziel+(Spiel.neben.marken() if Spiel.neben else [])+(Spiel.besitz.marken() if Spiel.besitz else [])+(Spiel.garage.marken() if Spiel.garage else [])
	if akt!="" and (Spiel.auftraege.aktiv or not Spiel.laeuft or (Spiel.fahndung>0 and not akt in ["taschendieb","jagd","notarzt"])):ende(false)
	if not _bereit():return
	_alltag(dt)
	if akt=="":
		_t-=dt
		if _t<=0.0:
			_t=6.0;if Einstellungen.has_meta("keine_ereignisse"):return
			var l:=ALLE.filter(func(x):return not x in _zuletzt);starte(l[randi()%l.size()])
func _bereit()->bool:
	var sp:=Spiel.spieler;return Spiel.laeuft and not Spiel.auftraege.aktiv and not Spiel.in_gespraech and int(Spiel.stand.auftrag)>=1 and not Spiel.leute.aus and sp.z in [Spieler.Z.FREI,Spieler.Z.SCHWIMMEN,Spieler.Z.AUTO,Spieler.Z.LUFT,Spieler.Z.RAD] and Spiel.welt.raum_bei(sp.global_position).is_empty() and Spiel.geheim.laeufer.is_empty()
func starte(n:String)->bool:
	if akt!="":return false
	var im_auto:=Spiel.spieler.z==Spieler.Z.AUTO;if im_auto and not n in ["jagd","notarzt","panne"]:return false
	if n!="jagd" and (Spiel.fahndung>0 or Spiel.spieler.global_position.z<-300.0):return false
	akt=n;_tok+=1;var k:=_tok;zahl[n]=int(zahl.get(n,0))+1;_lauf(n,k);return true
func _lauf(n:String,k:int)->void:
	var gut:bool=await call("_"+n)
	if k!=_tok:return
	if gut:
		_zuletzt.append(n);if _zuletzt.size()>4:_zuletzt.pop_front()
	ende(gut)
## Aufraeumen: Figuren mischen sich unter die Leute, Dinge verschwinden ausser Sicht
func ende(gut:=false)->void:
	_tok+=1;_t=randf_range(75.0,150.0) if gut else 7.0;akt="";ziel=[]
	for p in punkte:Spiel.punkt_weg(p)
	punkte.clear();Spiel.hud.fortschritt_=-1.0 if not Spiel.auftraege.aktiv else Spiel.hud.fortschritt_
	for a in figuren:if is_instance_valid(a) and a is Passant and not a.has_meta("weg") and not a.ko:_frei(a)
	for x in dinge:if is_instance_valid(x):_spaeter_weg(x)
	figuren.clear();dinge.clear()
func _frei(a:Passant)->void:
	a.rolle="passant";a.ansprechbar=true;a.unverletzlich=false;a.fest_y=-999.0;a.zeilen=[];a.name_anzeige="";a.ruhe=["stehen1","stehen2"][randi()%2] if a.halt=="" else a.ruhe
	if a.t in [Passant.T.STEHT,Passant.T.ROLLE,Passant.T.WEG]:a.t=Passant.T.STEHT;a.v=0.0;a.tempo=randf_range(1.1,1.45);a.knoten=-1;a.letzter=-1;Spiel.leute.neuer_weg(a)
func _laeuft_weg(d:Passant,z:float)->void:
	await get_tree().create_timer(z,false).timeout
	if is_instance_valid(d) and not d.ko:_frei(d);d.fliehe(_sp())
func _spaeter_weg(x:Node)->void:
	while is_instance_valid(x) and x is Node3D and ((x as Node3D).global_position.distance_to(Spiel.spieler.global_position)<45.0 and Spiel.leute._sichtbar((x as Node3D).global_position)):await get_tree().create_timer(1.0,false).timeout
	if is_instance_valid(x):
		if x is Fahrzeug:Spiel.verkehr.autos.erase(x)
		x.queue_free()
func alle_weg()->void:
	if akt=="":return
	_tok+=1;akt="";_t=30.0;ziel=[]
	for p in punkte:Spiel.punkt_weg(p)
	punkte.clear()
	for a in figuren:if is_instance_valid(a):Spiel.leute.leute.erase(a);Uebergang.entferne(a)
	for x in dinge:
		if is_instance_valid(x):
			if x is Fahrzeug:Spiel.verkehr.autos.erase(x)
			Uebergang.entferne(x)
	figuren.clear();dinge.clear()
# ---- Bausteine ------------------------------------------------------------------
func _sp()->Vector3:return Spiel.spieler.global_position
func _abstand(o:Vector3)->float:var d:=o-_sp();return Vector2(d.x,d.z).length()
func warte(z:float)->bool:
	var k:=_tok;var t:=0.0
	while t<z:
		await takt;t+=_dt
		if k!=_tok:return false
	return true
## Ein Gehweg-Punkt in der Naehe, moeglichst vor der Spielfigur und nicht im Bild
func _platz(von:float,bis:float,art:="")->Vector3:
	var n:=Spiel.netz;var best:=Vector3.INF;var bw:=-1e9;var f:=Spiel.kamera.flach()
	for i in n.gehn.size():
		var o:=n.gehn[i];var d:=o.distance_to(_sp());if d<von or d>bis or n.gehk[i].is_empty() or absf(o.y-_sp().y)>6.0:continue
		for e in n.gehk[i]:
			if e[3]=="quer" or (art!="" and e[3]!=art) or e[1].size()<3:continue
			var q:Vector3=e[1][int(e[1].size()/2.0)];var l:=q.distance_to(_sp());if l<von or l>bis or Spiel.leute._sichtbar(q) and l<34.0:continue
			var w:=(q-_sp()).normalized().dot(f)*1.2+randf()*1.6
			for a in Spiel.leute.nahe(q,2.0):w-=.8
			if w>bw:bw=w;best=q
	return best
func _figur(modell:String,p:Vector3,blick:float,anim:="stehen1")->Passant:
	var a:=Passant.neu(modell if modell!="" else Spiel.leute._modell(Vector3.ZERO));Spiel.leute.add_child(a);a.rolle="ereignis";a.setze(Vector3(p.x,Spiel.welt.boden_y(p.x,p.z),p.z),blick);a.ruhe=anim;a.steh(anim,0.0,randf());a.ansprechbar=false;a.fig.toenen(Passanten.TOENE[randi()%Passanten.TOENE.size()]);Spiel.leute.leute.append(a);figuren.append(a)
	return a
func _ding(n:String,p:Vector3,d:=0.0)->MeshInstance3D:
	var m:=Requisit.mesh(n,70.0);add_child(m);m.global_position=p;m.rotation.y=d;dinge.append(m);return m
func _punkt(o:Variant,text:String,tu:Callable,r:=2.0,wenn:=Callable())->Dictionary:var p:=Spiel.punkt(o,text,tu,r,wenn,2.0);punkte.append(p);return p
## Wartet, bis die Spielfigur den Knopf drueckt; false bei Abbruch, Zeitablauf oder grosser Entfernung
func _druck(o:Node3D,text:String,r:=2.0,zeit:=90.0,weit:=95.0,je:=Callable())->bool:
	var k:=_tok;var da:=[false];var p:=_punkt(o,text,func():da[0]=true,r);p["blick"]=true;p["wasser"]=akt=="ueber_bord";var t:=0.0
	while not da[0]:
		await takt;t+=_dt
		if k!=_tok:return false
		if not is_instance_valid(o) or t>zeit or _abstand(o.global_position)>weit or (o is Passant and (o.ko or o.t==Passant.T.FLIEHT)):Spiel.punkt_weg(p);return false
		if je.is_valid() and not je.call(t):Spiel.punkt_weg(p);return false
	Spiel.punkt_weg(p);return true
## Die Leute rufen, bis die Spielfigur nah genug ist
func _rufer(a:Passant,l:Array,alle_s:=7.0)->Callable:
	var z:=[1.0,0];return func(_t2:float)->bool:
		z[0]-=_dt;var d:=_abstand(a.global_position);if d<14.0 and d>1.0:a.schau(_sp())
		if z[0]<=0.0 and d<24.0:z[0]=alle_s*randf_range(.8,1.3);Spiel.ruf(a,l[z[1]%l.size()],3.2);z[1]+=1
		return true
func _lohn(taler:int,ruf_:int,text:String,meld:="")->void:
	Spiel.spieler.geld+=taler;Ton.spiele("fund",-5.0);if text!="":Spiel.hud.hinweis(text+("   +%d Taler"%taler if taler>0 else ""),3.5)
	if ruf_!=0:Spiel.ansehen(ruf_)
	if meld!="":Spiel.meldung(meld)
	Spiel.stand["hilfen"]=int(Spiel.stand.get("hilfen",0))+(1 if ruf_>0 else 0)
static func pfad(von:Vector3,nach:int)->PackedVector3Array:
	var n:=Spiel.netz;var o:PackedVector3Array=[];var v:=n.gehknoten(von);var alt:=v
	for i in n.fussweg(v,nach):
		if i==alt:o.append(n.gehn[i]);continue
		for e in n.gehk[alt]:if e[0]==i:o.append_array(e[1]);break
		alt=i
	return o
func _rolle_geht(a:Passant,p:PackedVector3Array,v:float)->void:a.t=Passant.T.ROLLE;a.geh(p,v)
# ---- Folgen auf der Strasse --------------------------------------------------------
## Schutzgeld: Rolverings Leute (spaeter die der Nordlinie) nehmen jemanden aus. Eingreifen, zahlen oder mitverdienen
func _schutzgeld()->bool:
	if int(Spiel.stand.auftrag)<3 or Folgen.hat("ende_hafen") or Folgen.hat("ende_wache"):return false
	var o:=_platz(24,50);if o==Vector3.INF:return false
	var k:=_tok;var r:=Vector3(1,0,0).rotated(Vector3.UP,randf()*TAU);var x:=_figur(["Chef_Female_01","Male_Adult_16","Female_Adult_13"][randi()%3],o,0.0,"nervoes");var a:=_figur("Male_Adult_09",o+r*1.3,0.0,"reden_wut");var b:=_figur("Construction_Male_07",o+r.rotated(Vector3.UP,.9)*1.4,0.0,"warten");a.schau(o);b.schau(o);x.schau(a.global_position)
	ziel=[{"node":a,"farbe":FARBE,"text":"Schutzgeld"}];var st:=[1.0,0];var l:=[[a,"Donnerstag war Zahltag. Heute ist Sonntag."],[x,"Ich habe doch letzte Woche schon!"],[b,"Schöner Laden. Brennbar."],[x,"Bitte. Ich habe Kinder. Und Heringe."]]
	if not await _druck(a,"Einmischen",2.8,80.0,75.0,func(_t2:float)->bool:
		st[0]-=_dt
		if st[0]<=0.0:st[0]=4.0;Spiel.ruf(l[st[1]%4][0],l[st[1]%4][1],3.2);st[1]+=1
		return not a.ko and not b.ko):return false
	ziel=[];var w:=await Spiel.auftraege.wahl("Zwei Kerle kassieren Schutzgeld.",["Lasst den Laden in Ruhe","Ich zahle für heute (10 Taler)","Und wie viel bekomme ich?"]);if k!=_tok or w<0:return false
	if w==1 and Spiel.spieler.geld<10:Spiel.ruf(a,"Damit? Davon kriege ich nicht mal ein Fischbrötchen. Zisch ab.",3.4);return await warte(3.4)
	if w==1:Spiel.spieler.geld-=10;Ton.spiele("kasse",-8.0);Spiel.ruf(a,"Bis Donnerstag. Diesmal wirklich Donnerstag.",3.0);_laeuft_weg(a,1.0);_laeuft_weg(b,1.2);x.steh("ja");Folgen.plus({"hafen":1});_lohn(0,2,"Für heute ist Ruhe");return await warte(3.0)
	if w==2:Spiel.ruf(a,"Endlich mal jemand mit Geschäftssinn.",3.0);Folgen.plus({"hafen":-2,"nord":1});_lohn(15,-3,"Mitkassiert");x.steh("nervoes");return await warte(3.0)
	var g:=[]
	for y:Passant in [a,b]:var m:=y.fig.modell;var p:=y.global_position;var d:=y.rotation.y;figuren.erase(y);Spiel.leute.leute.erase(y);y.queue_free();var e:=Gegner.neu(m,"schlaeger",58.0);Spiel.welt.add_child(e);e.setze(p+Vector3.UP*.05,d);dinge.append(e);e.alarm(false);g.append(e)
	ziel=[{"node":g[0],"farbe":Hud.ROT,"text":""},{"node":g[1],"farbe":Hud.ROT,"text":""}];var t:=0.0
	while g.any(func(e)->bool:return is_instance_valid(e) and not e.ko):
		await takt;t+=_dt
		if k!=_tok:return false
		if t>75.0 or _abstand(o)>70.0:return true
	ziel=[];Folgen.plus({"hafen":2,"nord":-1});_lohn(12,3,"Schutzgeld beendet","SCHUTZGELD-EINTREIBER BITTEN UM SCHUTZ")
	if is_instance_valid(x) and not x.ko:x.steh("klatschen");Spiel.ruf(x,"Das vergesse ich dir nie! Nimm wenigstens einen Hering!",3.4)
	return await warte(3.5)
## Jemand erkennt die Spielfigur und reagiert auf das, was sie getan hat
func _begegnung()->bool:
	var siggi:=Folgen.hat("siggi_frei") and not Folgen.hat("siggi_dank") and int(Spiel.stand.auftrag)>=3;var h:=Folgen.wert("hafen");var an:=Gerede.ansehen()
	if not siggi and absi(h)<2 and absi(an)<8:return false
	var o:=_platz(26,55);if o==Vector3.INF:return false
	var gut:=h>=2 or (an>=8 and h>-2);var a:=_figur("Male_Adult_11" if siggi else "",o,0.0,"warten");if siggi:a.name_anzeige="Siggi"
	var t:=0.0;a.t=Passant.T.ROLLE;var k:=_tok
	while _abstand(a.global_position)>2.3:   # kommt auf die Spielfigur zu
		if fmod(t,.8)<_dt:
			var w:=Navi.aktuell.weg(a.global_position,_sp());if w.size()<2:w=[a.global_position,_sp()]
			a.geh(w,3.4 if siggi or gut else 2.0,"laufen" if siggi else "")
		await takt;t+=_dt
		if k!=_tok:return false
		if t>40.0 or a.ko or _abstand(a.global_position)>95.0 or Spiel.spieler.z==Spieler.Z.AUTO:return false
	a.pfad=[];a.t=Passant.T.STEHT;a.schau(_sp())
	if siggi:
		a.steh("reden_eifrig");Folgen.merke("siggi_dank");Spiel.ruf(a,"Mika! Ich schulde dir was! Hier! Frag nicht, woher. Bitte wirklich nicht.",4.0);var s:=Spiel.spieler;s.munition+=18;s.kaffee+=1;_lohn(25,0,"Siggis Dank: 18 Schuss, ein Kaffee");return await warte(4.0)
	if gut:
		a.steh("ja");Spiel.ruf(a,["Du bist doch Mika! Das hier ist von uns allen. Na ja, von mir.","Danke. Du weißt schon wofür. Ganz Haversund weiß wofür.","Meine Oma lässt grüßen. Sie sagt, du sollst mehr essen."].pick_random(),4.0);Spiel.spieler.kaffee+=1;_lohn(randi_range(3,9),0,"Ein kleines Dankeschön, dazu ein Kaffee");return await warte(4.0)
	a.steh("reden_wut");Spiel.ruf(a,["Dass du dich noch auf die Straße traust!","Mein Bruder hat wegen euch die Arbeit verloren. Schönen Tag noch!","Früher hatten die Reents Anstand. Und einen Leuchtturm."].pick_random(),4.0);return await warte(4.0)
## Die Wache merkt sich, mit wem sie es zu tun hat
func _kontrolle()->bool:
	var v:=Folgen.wert("wache");if absi(v)<2:return false
	var o:=_platz(22,45);if o==Vector3.INF:return false
	var k:=_tok;var a:=_figur("Police_Male_03",o,0.0,"warten");ziel=[{"node":a,"farbe":FARBE,"text":"Stadtwache"}]
	if not await _druck(a,"Ansprechen: Stadtwache",2.4,70.0,75.0,_rufer(a,["Reents? Auf ein Wort!","Einen Moment, bitte!"],6.0)):
		if k==_tok and v<0 and _abstand(a.global_position)<40.0:Spiel.ruf(a,"Schon notiert, Reents!",3.0)
		return false
	ziel=[]
	if v>0:
		a.steh("ja");Spiel.ruf(a,["Tietje sagt, wir sollen ein Auge zudrücken. Welches, hat sie nicht gesagt.","Falls Sie jemand ärgert: Wir sind in der Nähe. Meistens."].pick_random(),4.0);Spiel.spieler.munition+=6;Spiel.hud.hinweis("Fundsache mitbekommen: 6 Schuss",3.0);return await warte(3.5)
	var w:=await Spiel.auftraege.wahl("„Taschen leeren, Reents. Routine.“",["Bitte sehr","Fünfzehn Taler, und Sie haben mich nie gesehen","Weglaufen"]);if k!=_tok or w<0:return false
	match w:
		0:Spiel.ruf(a,"Ein Kompass, Krümel, ein halbes Fischbrötchen. … Sie können gehen.",3.6);Folgen.plus({"wache":1})
		1:
			if Spiel.spieler.geld>=15 and randf()<.6:Spiel.spieler.geld-=15;Ton.spiele("kasse",-8.0);Spiel.ruf(a,"Wen gesehen?",2.5)
			else:Spiel.ruf(a,"Beamtenbestechung! Mit so wenig!",2.6);Folgen.plus({"wache":-1});Spiel.fahndung_setzen(1);return true
		2:Spiel.ruf(a,"Halt! Stehen bleiben! Immer dasselbe!",2.6);Folgen.plus({"wache":-1});Spiel.fahndung_setzen(1);return true
	return await warte(3.5)
# ---- 1 Taschendieb ----------------------------------------------------------------
func _taschendieb()->bool:
	var o:=_platz(20,48);if o==Vector3.INF:return false
	var k:=_tok;var n:=Spiel.netz;var op:=_figur("",o,Szenen.blick(o,_sp()),"hilfe");var d:=_figur(["Male_Adult_08","Male_Adult_06","Male_Adult_17"][randi()%3],o+Vector3(.9,0,.4),0.0);d.vogelfrei=true;d.leben=60.0;var za:=-1;var bw:=-1e9
	for i in n.gehn.size():var e:=n.gehn[i].distance_to(o);if e>130.0 and e<230.0 and not n.gehk[i].is_empty() and n.gehn[i].z<190.0:var w:=randf()*40.0+absf(e-180.0)*-.2;if w>bw:bw=w;za=i
	if za<0:return false
	Requisit.gib(d.fig,"tasche");_rolle_geht(d,pfad(o,za),5.35);Ton.stimme(op,"schreck");Spiel.ruf(op,["Haltet den Dieb! Meine Tasche!","Hilfe! Der hat meine Tasche!","Dieb! Da läuft er! Da! Der mit der hässlichen Jacke!"][randi()%3],3.4);ziel=[{"node":d,"farbe":Hud.SIGNAL,"text":"Taschendieb"}];Spiel.hud.hinweis("Ein Taschendieb! Lauf ihm nach und halt ihn fest.",4.5);var gef:=[false];var p:=_punkt(d,"Festhalten",func():gef[0]=true,1.9);var t:=0.0;var ruf_t:=5.0
	while not gef[0] and not d.ko:
		await takt;t+=_dt;ruf_t-=_dt
		if k!=_tok:return false
		var e:=_abstand(d.global_position);d.tempo=5.35 if t<9.0 else (4.7 if t<26.0 else 4.05);if e<16.0 and ruf_t<0.0:ruf_t=8.0;Spiel.ruf(d,["Lass mich! Ich habe Seitenstechen!","Hör auf, mir nachzulaufen!","Das ist meine Tasche! Steht mir halt!","Können wir … kurz … Pause machen?"][randi()%4],2.6)
		if d.pfad.is_empty() or d.pi>=d.pfad.size():var j:=n.gehknoten(d.global_position);var w:int=n.gehk[j][randi()%n.gehk[j].size()][0];_rolle_geht(d,pfad(d.global_position,w),4.0)
		if e>95.0 or t>100.0:Spiel.ruf(op,"Weg ist sie. Da war mein Käsebrot drin.",3.0);Spiel.hud.hinweis("Der Dieb ist entwischt.",2.5);d.verschwinde();return true
	Spiel.punkt_weg(p);Requisit.weg(d.fig);Ton.spiele("nehmen",-3.0)
	if not d.ko:d.t=Passant.T.STEHT;d.pfad=[];d.v=0.0;d.schau(_sp());d.steh("nein");Spiel.ruf(d,["Ist ja gut! Da! Da war eh nur ein Käsebrot drin.","Au! Nimm sie! Ich wollte Bäcker werden, wirklich!","Schon gut, schon gut. Früher war ich schneller."][randi()%3],3.6)
	op.ansprechbar=false;op.ruhe="nervoes";op.steh("nervoes");ziel=[{"node":op,"farbe":FARBE,"text":"Tasche zurückgeben"}];Spiel.hud.hinweis("Du hast die Tasche. Bring sie zurück.",3.0);_laeuft_weg(d,6.0)
	if not await _druck(op,"Tasche zurückgeben",2.2,150.0,260.0):return false
	Spiel.spieler.fig.tu("greifen",1.3);op.ruhe="stehen1";op.steh("lachen");Requisit.gib(op.fig,"tasche");Spiel.ruf(op,["Du bist ein Schatz! Hier, für deine Beine.","Meine Tasche! Und das Käsebrot ist noch warm. Danke!","So was gibt es noch! Warte, das hier ist für dich."][randi()%3],3.8);_lohn(14,3,"Tasche zurückgebracht","TASCHENDIEB GESTELLT: LÄUFER RETTET KÄSEBROT");return await warte(3.0)
# ---- 2 Panne ------------------------------------------------------------------------
func _panne()->bool:
	var n:=Spiel.netz;var best:=-1;var bs:=0.0;var bw:=-1e9;var f:=Spiel.kamera.flach();var im_auto:=Spiel.spieler.z==Spieler.Z.AUTO
	for i in n.spuren.size():
		var s:Dictionary=n.spuren[i];if s.typ=="D" or s.l<46.0:continue
		var u:=randf_range(10.0,float(s.l)-32.0);var q:=Verkehr.punkt(s.p,u);var d:=q.distance_to(_sp());if d<26.0 or d>(95.0 if im_auto else 60.0) or (d<48.0 and Spiel.leute._sichtbar(q)):continue
		var w:=(q-_sp()).normalized().dot(f)+randf();if w>bw:bw=w;best=i;bs=u
	if best<0:return false
	var k:=_tok;var v:=Spiel.verkehr;var q0:=Verkehr.punkt(n.spuren[best].p,bs)
	for b in v.autos:if is_instance_valid(b) and b.global_position.distance_to(q0)<9.0:return false
	var a:=Fahrzeug.neu(["klein","kombi","limousine"][randi()%3]);v.add_child(a);v.autos.append(a);dinge.append(a);a.set_meta("fest",true);a.set_meta("auftrag",true);a.set_meta("zu",true);v.setze_auf_spur(a,best,bs);a.verkehr["eile"]=0.0;a.verkehr["v"]=0.0;var h:=a.global_basis.z;var re:=a.global_basis.x
	var m:=_figur("",a.global_position+re*1.75-h*1.2,Szenen.blick(a.global_position+re*1.75-h*1.2,a.global_position-h*2.0),"denken");var rt:=[0.0];var rl:=_rufer(m,["Entschuldigung? Könntest du kurz schieben? Er springt nur im Rollen an.","Er hat gestern noch gefahren. Bergab.","Bitte! Hinter mir hupt schon mein Schwager."]);ziel=[{"node":a,"farbe":FARBE,"text":"Panne"}]
	var je:=func(t:float)->bool:
		rt[0]-=_dt;if rt[0]<0.0:rt[0]=.5;Wirkung.rauch(a.global_position-a.global_basis.z*1.6+Vector3.UP*.95)
		a.blinker=1 if fmod(t,1.6)<.8 else -1;return rl.call(t)
	var gr:=Node3D.new();a.add_child(gr);gr.position=Vector3(0,.2,float(a.d.L)*.5+.55)
	if not await _druck(gr,"Anschieben",1.7,140.0,120.0,je):return false
	ziel=[];var s:=Spiel.spieler;s.fest(true);Spiel.ruf(m,"Sehr gut! Und jetzt: schieben! Halte {vor} gedrückt.".replace("{vor}",Eingabe.text("nach vorn")),3.0);Spiel.hud.fortschritt_name="Anschieben: nach vorn drücken";var weg:=0.0;s.fig.zustand("schieben",.3);s.collision_layer=0;var tempo:=0.0;var t2:=0.0;m.t=Passant.T.STEHT
	while weg<13.0:
		await takt;t2+=_dt
		if k!=_tok or t2>40.0:s.collision_layer=2;s.fig.zustand("");s.fest(false);Spiel.hud.fortschritt_=-1.0;return false
		var dr:=clampf(-Eingabe.lauf().y,0.0,1.0) if not Einstellungen.has_meta("bot") else 1.0;tempo=move_toward(tempo,dr*1.9,_dt*(.8 if dr>.1 else 1.6));weg+=tempo*_dt;a.verkehr["s"]=float(a.verkehr.s)+tempo*_dt;var hin:=a.global_transform*Vector3(0,0,float(a.d.L)*.5+.62);hin.y=Spiel.welt.boden_y(hin.x,hin.z);s.global_position=hin;s.velocity=Vector3.ZERO;s.rotation.y=a.global_rotation.y;s.ziel_blick=s.rotation.y;Spiel.hud.fortschritt_=weg/13.0;m.global_position=m.global_position.lerp(a.global_transform*Vector3(1.75,0,-1.0),1.0-exp(-_dt*3.0));if tempo>.2:m.fig.geht(tempo,"gehen2")
		else:m.fig.spiele("stehen1")
	Spiel.hud.fortschritt_=-1.0;s.collision_layer=2;s.fig.zustand("");s.fest(false);a._toene();for i in 3:Wirkung.rauch(a.global_transform*Vector3(.4,.3,2.2))
	a.blinker=0;Spiel.ruf(m,["Er läuft! Er läuft! Schnell, bevor er es merkt!","Hörst du das? Musik! Hier, für deinen Rücken.","Danke! Ich halte jetzt einfach nie wieder an."][randi()%3],3.4);_lohn(9,2,"Angeschoben");m.steh("jubeln")
	if not await warte(2.2):return false
	if is_instance_valid(m):m.verschwinde()
	await warte(.6);if k!=_tok:return true
	a.verkehr.erase("eile");a.remove_meta("fest");dinge.erase(a);v._fahrer(a,m.fig.modell if is_instance_valid(m) else "");return true
# ---- 3 Tourist ----------------------------------------------------------------------
const FRAGEN:=[["Wo geht es hier zum Leuchtturm?",["Ganz im Süden, am Ende der Mole","Im Norden, hinter dem Tannenwald","Der steht doch auf dem Marktplatz"]],["Ich suche die Kirche St. Nikolai!",["Gleich nördlich vom Marktplatz","Draußen am Strand","Neben der Fischhalle im Frachthafen"]],["Wo finde ich hier guten Kaffee?",["In der Rösterei Lönn, Ankergasse","Bei der Stadtwache am Ostwall","Im Schiffsbedarf Quast"]],["Wo ist denn der Strand?",["Im Südwesten, die Strandstraße entlang","Im Norden, beim Wasserturm","Im Osten, hinter dem Frachthafen"]],["Wo kann man in Haversund eine Zeitung aufgeben?",["Beim Haversunder Boten, Ankergasse","In der Kirche, beim Küster","Im Gasthaus Zum Anker, bei Ubbo"]],["Wie komme ich zum Bürgerpark?",["Westlich vom Marktplatz, bei der Wallstraße","Einmal über die Mole","Er liegt mitten im Hafenbecken"]],["Wo steht denn der alte Wasserturm?",["Im Norden, am Rand des Waldes","Am Kai, neben dem Bootshaus","Auf der Seebrücke"]],["Ich habe mein Auto falsch geparkt. Wo ist die Stadtwache?",["Im Osten, am Ostwall","Im Westen, am Westwall","Am Ende der Seebrücke"]]]
func _tourist()->bool:
	var o:=_platz(16,40);if o==Vector3.INF:return false
	var m:String=["Male_Adult_02","Female_Adult_01","Business_Male_05","Female_Adult_12","Business_Female_04"][randi()%5];var a:=_figur(m,o,Szenen.blick(o,_sp()),"umsehen");a.halte("koffer" if randf()<.5 else "foto");ziel=[{"node":a,"farbe":FARBE,"text":"Braucht Hilfe"}]
	if not await _druck(a,"Weiterhelfen",2.3,80.0,75.0,_rufer(a,["Entschuldigung! Kennst du dich hier aus?","Hallo? Ich stehe hier schon seit der letzten Laterne.","Der Stadtplan sagt, ich stehe im Wasser."])):return false
	ziel=[];var f:Array=FRAGEN[randi()%FRAGEN.size()];var l:Array=(f[1] as Array).duplicate();l.shuffle();a.schau(_sp());var k:=_tok;var i:=await Spiel.auftraege.wahl("„%s“"%f[0],l);if k!=_tok or i<0:return false
	Spiel.spieler.fig.tu("reden2")
	if l[i]==f[1][0]:
		Spiel.ruf(a,["Ach, so einfach! Danke. Hier, für ein Eis.","Vielen Dank! Bei uns zu Hause hätte mich keiner angehört.","Wunderbar! Und ich dachte, der Norden sei wortkarg."][randi()%3],3.6);_lohn(4,1,"Weg gewiesen")
	else:Spiel.ruf(a,["Aha! Na, dann mal los!","Klingt weit. Aber du musst es ja wissen!","Danke! Komisch, im Reiseführer steht das anders."][randi()%3],3.4);Spiel.hud.hinweis("Das war leider die falsche Richtung …",3.0);Spiel.stand["ansehen"]=int(Spiel.stand.get("ansehen",0))-1
	return await warte(3.4)
# ---- 4 Streit -------------------------------------------------------------------------
const ZANK:=[["Das ist MEIN Parkplatz! Seit 1998!","Da stand ein Hering drauf, kein Schild!",["Der Parkplatz gehört der Stadt. Und die Stadt schläft gerade.","Dann parkt doch übereinander!","Ich hole gleich die Möwen."],"Hm. Stimmt. Eigentlich habe ich gar kein Auto."],["Du hast mir einen halben Fisch verkauft!","Es war ein ganzer halber Fisch!",["Zwei halbe Meinungen, ein ganzer Fisch: teilt ihn.","Wer zuerst zuhaut, hat recht!","Fisch stinkt. Ihr auch."],"Teilen. Darauf bin ich nicht gekommen. Kopf oder Schwanz?"],["Deine Möwe hat meinen Hut gefressen!","Das ist nicht meine Möwe! Wir sind nur befreundet!",["Kauft zusammen einen neuen Hut. Einen aus Blech.","Der Hut war sowieso hässlich.","Haut euch doch!"],"Aus Blech! Das ist gut. Das ist sogar sehr gut."],["Der SV hat verloren, weil du im Tor eingeschlafen bist!","Ich habe mich konzentriert! Mit geschlossenen Augen!",["Sieben zu null heißt: Es kann nur besser werden.","Schlick 09 ist eben besser.","Schlaft doch beide!"],"Besser werden. Ja. Das wäre mal was Neues."]]
func _streit()->bool:
	var o:=_platz(22,46);if o==Vector3.INF:return false
	var k:=_tok;var z:Array=ZANK[randi()%ZANK.size()];var r:=Vector3(1,0,0).rotated(Vector3.UP,randf()*TAU);var a:=_figur(["Male_Adult_10","Male_Adult_17","Male_Adult_18"][randi()%3],o+r*.75,0.0,"reden_wut");var b:=_figur(["Male_Adult_01","Male_Adult_16","Construction_Male_07"][randi()%3],o-r*.75,0.0,"reden_eifrig");a.schau(b.global_position);b.schau(a.global_position)
	for i in 3:var w:=r.rotated(Vector3.UP,PI*.5+(i-1)*.6)*randf_range(2.4,3.0);var g:=_figur("",o+w,Szenen.blick(o+w,o),"hoeren1");if i==1:g.halte("film");g.steh("filmen")
	ziel=[{"node":a,"farbe":FARBE,"text":"Streit"}];var st:=[1.5,0];var je:=func(_t2:float)->bool:
		st[0]-=_dt
		if st[0]<=0.0:st[0]=4.4;Spiel.ruf(a if st[1]%2==0 else b,z[st[1]%2],3.4);st[1]+=1
		return not a.ko and not b.ko
	if not await _druck(a,"Dazwischengehen",2.6,80.0,70.0,je):return false
	ziel=[];var l:Array=(z[2] as Array).duplicate();l.shuffle();var i:=await Spiel.auftraege.wahl("Was sagst du?",l);if k!=_tok or i<0:return false
	if l[i]==z[2][0]:
		a.steh("lachen");b.steh("ja");Spiel.ruf(a,z[3],3.6);for g in figuren.slice(2):if is_instance_valid(g):g.fig.spiele("klatschen",.3)
	else:
		var m:=a.fig.modell;var p:=a.global_position;var d:=a.rotation.y;Spiel.ruf(b,"Oha. Jetzt hast du ihn wütend gemacht. Also dich. Er dich!",2.6);if not await warte(.7):return false
		figuren.erase(a);Spiel.leute.leute.erase(a);a.queue_free();var e:=Gegner.neu(m,"schlaeger",55.0);Spiel.welt.add_child(e);e.setze(p+Vector3.UP*.05,d);dinge.append(e);e.alarm(false);ziel=[{"node":e,"farbe":Hud.ROT,"text":""}];var t:=0.0
		while is_instance_valid(e) and not e.ko:
			await takt;t+=_dt
			if k!=_tok:return false
			if t>60.0 or _abstand(e.global_position)>60.0:return true
		ziel=[];b.steh("klatschen");Spiel.ruf(b,"So kann man es auch klären. Ich nehme dann den Parkplatz.",3.4);_lohn(6,1,"Streit beendet");return await warte(3.0)
	_lohn(5,2,"Streit geschlichtet");return await warte(4.0)
# ---- 5 Jemand im Wasser -----------------------------------------------------------------
func _ueber_bord()->bool:
	var p0:=_sp();if p0.z<120.0:return false
	var best:=Vector3.INF
	for v in 90:
		var w:=randf()*TAU;var r:=randf_range(18,46);var q:=p0+Vector3(cos(w),0,sin(w))*r;if Spiel.welt.bodenart(q.x,q.z)!=7 or Spiel.welt.hoehe(q.x,q.z)>-1.6 or q.z<188.0:continue
		var land:=false;for i in 8:var x:=q+Vector3(cos(i*PI/4),0,sin(i*PI/4))*7.0;if Spiel.welt.bodenart(x.x,x.z)!=7:land=true
		if land:best=q;break
	if best==Vector3.INF:return false
	var k:=_tok;var a:=_figur(["Male_Adult_14","Male_Adult_06","Female_Adult_08"][randi()%3],best,Szenen.blick(best,p0),"hilfe");a.fest_y=-1.22;a.setze(Vector3(best.x,-1.22,best.z),a.rotation.y);a.unverletzlich=true;a.t=Passant.T.STEHT;ziel=[{"node":a,"farbe":Hud.SIGNAL,"text":"Jemand ist im Wasser"}];Ton.spiele3d("platsch",best,0.0);var pl:=[1.0];var rf:=_rufer(a,["Hilfe! Ich kann nicht … ich hab die guten Schuhe an!","Hilfe! Es ist nass! Und tief!","Ich wollte nur die Möwe streicheln!"],5.0);Spiel.hud.hinweis("Jemand ist ins Wasser gefallen. Schwimm hin!",4.0)
	var wo:=func(_t2:float)->bool:
		pl[0]-=_dt;a.global_position.y=-1.22+sin(Time.get_ticks_msec()*.003)*.07;if pl[0]<0.0:pl[0]=1.1;Ton.spiele3d("plaetschern",a.global_position+Vector3.UP,-7.0);Wirkung.spritzer(Vector3(a.global_position.x,.04,a.global_position.z),.45)
		return rf.call(_t2)
	if not await _druck(a,"Festhalten",2.6,110.0,90.0,wo):Spiel.hud.hinweis("Ein Fischer hat die Person herausgezogen.",3.0);return true
	Spiel.ruf(a,"Danke! Langsam! Ich schlucke gerade die halbe Bucht!",3.0);Spiel.hud.hinweis("Bring die Person ans Ufer.",3.5);ziel=[];a.steh("schwimm_ruhe");var s:=Spiel.spieler;var t:=0.0
	while s.z==Spieler.Z.SCHWIMMEN or s.z==Spieler.Z.KLETTERN or s.global_position.y<-.3:
		await takt;t+=_dt
		if k!=_tok:return false
		var z:=s.global_position-s.vorn()*1.05;a.global_position=a.global_position.lerp(Vector3(z.x,-1.18,z.z),1.0-exp(-_dt*5.0));a.rotation.y=lerp_angle(a.rotation.y,s.rotation.y,.1);if t>150.0:return false
	var l:=Navi.aktuell.punkt(s.global_position-s.vorn()*-1.3) if Navi.aktuell else s.global_position;a.fest_y=-999.0;a.setze(Vector3(l.x,Spiel.welt.boden_y(l.x,l.z),l.z),Szenen.blick(l,s.global_position));a.erscheine(.4);a.steh("gaehnen");Wirkung.spritzer(a.global_position+Vector3.UP*.3,.6);Spiel.ruf(a,["Du hast mich gerettet! Die Schuhe nicht. Aber mich!","Danke! Das mit der Möwe erzählst du bitte keinem.","Ich spendiere dir alles, was in meiner Tasche ist. Es ist nass."][randi()%3],4.2);_lohn(16,4,"Gerettet","MUTIGE RETTUNG AUS DEM HAFENBECKEN, SCHUHE BLEIBEN VERMISST");return await warte(4.5)
# ---- 6 Geldboerse -----------------------------------------------------------------------
const BESITZER:=[["Hinnerk Sander","Male_Adult_16","ein Foto von einem Hering"],["Oda Matzen","Female_Adult_11","drei Rabattmarken und ein getrocknetes Kleeblatt"],["Sönke Bruhn","Business_Male_03","ein Kassenzettel über neun Matjesbrötchen"],["Wiebke Thoms","Female_Adult_02","eine Einkaufsliste: „Milch, Milch, Milch“"]]
func _boerse()->bool:
	var o:=_platz(12,30);if o==Vector3.INF:return false
	var k:=_tok;var b:Array=BESITZER[randi()%BESITZER.size()];o.y=Spiel.welt.boden_y(o.x,o.z);var d:=_ding("koffer",o+Vector3.UP*.02,randf()*TAU);d.scale=Vector3(.42,.42,.55);d.rotation.x=PI*.5;ziel=[{"node":d,"farbe":FARBE,"text":"Etwas liegt am Boden"}]
	if not await _druck(d,"Geldbörse aufheben",1.8,70.0,60.0):return false
	Spiel.spieler.fig.tu("aufheben",1.2);Ton.spiele("nehmen",-5.0);d.visible=false;ziel=[];var g:=randi_range(24,41);var i:=await Spiel.auftraege.wahl("Eine Geldbörse: %d Taler, %s und ein Name: %s."%[g,b[2],b[0]],["Zurückbringen","Behalten"]);if k!=_tok or i<0:return false
	if i==1:Spiel.spieler.geld+=g;Spiel.hud.hinweis("+%d Taler. Irgendwo sucht jetzt jemand."%g,3.5);Spiel.ansehen(-2);return true
	var q:=_platz(35,95);if q==Vector3.INF:q=_platz(12,120)
	if q==Vector3.INF:return false
	var a:=_figur(b[1],q,randf()*TAU,"umsehen");a.name_anzeige=b[0];ziel=[{"node":a,"farbe":FARBE,"text":b[0]}];Spiel.hud.hinweis("%s ist bestimmt noch in der Nähe und sucht."%b[0],3.5)
	if not await _druck(a,"Geldbörse zurückgeben",2.2,180.0,190.0,_rufer(a,["Sie muss hier irgendwo liegen …","Braun, klein, traurig. Hat die jemand gesehen?"],9.0)):return false
	a.schau(_sp());a.steh("lachen");Spiel.ruf(a,"Meine Börse! Und alles drin, sogar %s! Du bist ein guter Mensch."%b[2].split(" und ")[0],4.4);_lohn(12,3,"Geldbörse zurückgegeben");return await warte(4.0)
# ---- 7 Entlaufener Hund --------------------------------------------------------------------
func _hund()->bool:
	var o:=_platz(26,52);if o==Vector3.INF:return false
	var k:=_tok;var n:=Spiel.netz;var na:String=["Bootsmann","Käpt’n","Frieda","Krümel"][randi()%4];var a:=_figur("",o,Szenen.blick(o,_sp()),"hilfe");var h:=Tier.neu(["Dog_Beagle_01","Dog_GermanShepard_01"][randi()%2]);add_child(h);dinge.append(h);h.setze(o+Vector3(2,0,2),0.0);h.verhalten=Tier.V.PFAD;h.scheu=0.0;var j:=n.gehknoten(o);var los:=func():var x:=n.gehknoten(h.global_position);var e:Array=n.gehk[x][randi()%n.gehk[x].size()];h.pfad=pfad(h.global_position,e[0]);h.tempo=5.2
	los.call();Spiel.ruf(a,"%s! Hierher! %s! Ach, dieser Hund!"%[na,na],3.6);ziel=[{"node":h,"farbe":FARBE,"text":na}];Spiel.hud.hinweis("%s ist ausgebüxt. Fang den Hund: langsam nähern, sonst rennt er wieder los."%na,5.0);var da:=[false];var p:=_punkt(h,"Festhalten",func():da[0]=true,1.8);var t:=0.0;var ruhe:=6.0
	while not da[0]:
		await takt;t+=_dt;ruhe-=_dt
		if k!=_tok:return false
		var e:=_abstand(h.global_position);var v:=Vector2(Spiel.spieler.velocity.x,Spiel.spieler.velocity.z).length()
		if h.pfad.size()>0 and ruhe<0.0 and e>7.0:h.pfad=PackedVector3Array();h.laut(-3.0);ruhe=randf_range(5.0,9.0)
		elif h.pfad.is_empty() and ((e<6.5 and v>3.6) or ruhe<-9.0):los.call();ruhe=randf_range(2.5,4.0);if randf()<.6:h.laut(-3.0)
		if t>150.0 or e>120.0:Spiel.ruf(a,"Er kommt wieder. Er kommt immer wieder. Spätestens zum Essen.",3.4);return true
	Spiel.punkt_weg(p);Spiel.spieler.fig.tu("greifen",1.1);h.laut(-3.0,1.1);h.pfad=PackedVector3Array();h.verhalten=Tier.V.FOLGT;h.besitzer=Spiel.spieler;a.ruhe="nervoes";a.steh("nervoes");ziel=[{"node":a,"farbe":FARBE,"text":"%s zurückbringen"%na}];Spiel.hud.hinweis("%s folgt dir. Bring den Hund zurück."%na,3.5)
	if not await _druck(a,"%s übergeben"%na,2.6,170.0,240.0):return false
	dinge.erase(h);a.ruhe="stehen1";a.schau(_sp());h.an_leine(a);a.hund=h;a.geh_art="leine";a.steh("stehen1");Spiel.ruf(a,"%s! Du Lump! Danke, vielen Dank! Beim nächsten Mal binde ich ihn an den Leuchtturm."%na,4.4);_lohn(10,3,"%s ist wieder da"%na);return await warte(4.2)
# ---- 8 Rettungswagen ------------------------------------------------------------------------
func _notarzt()->bool:
	var n:=Spiel.netz;var v:=Spiel.verkehr;var o:=_platz(24,52,"geh");if o==Vector3.INF:return false
	var k:=_tok;var li:=_figur("",o,randf()*TAU,"liegen");li.unverletzlich=true;var he:=_figur("",o+Vector3(.85,0,.3),0.0,"hocke_arbeit");he.schau(o);for i in 2:var q:=o+Vector3(-1.4+i*2.8,0,1.9);_figur("",q,Szenen.blick(q,o),["nervoes","telefon"][i])
	ziel=[{"node":he,"farbe":FARBE,"text":"Notfall"}];var ge:=[false];var p:=_punkt(he,"Den Rettungsdienst rufen",func():ge[0]=true,2.6);var t:=0.0;Spiel.ruf(he,"Ist hier ein Arzt? Er ist einfach umgefallen!",3.4)
	while not ge[0] and t<26.0:
		await takt;t+=_dt
		if k!=_tok:return false
	Spiel.punkt_weg(p);ziel=[]
	if ge[0]:Spiel.spieler.fig.tu("telefon",1.0,false,0.0,.6);Spiel.ruf(he,"Sie kommen! Danke. Atmen, ganz ruhig. Du auch!",3.2);Spiel.ansehen(2);get_tree().create_timer(3.0,false).timeout.connect(func():Spiel.spieler.fig.brich_ab())
	# naechste Stelle auf der Strasse und eine Anfahrt von weiter her
	var z:=n.naechste_spur(o);var zi:int=z[0];var zs:float=clampf(float(z[1]),6.0,float(n.spuren[zi].l)-4.0);var r:Array[int]=[zi];var L:=zs
	for i in 7:
		var vorg:=[];for x in n.spuren.size():if (n.spuren[x].folge as Array).has(r[0]) and n.spuren[x].a!=n.spuren[r[0]].b:vorg.append(x)
		if vorg.is_empty() or L>190.0:break
		r.push_front(vorg[randi()%vorg.size()]);L+=n.spuren[r[0]].l
	var a:=Fahrzeug.neu("rettung");v.add_child(a);v.autos.append(a);dinge.append(a);a.set_meta("fest",true);a.set_meta("auftrag",true);a.set_meta("zu",true);v.setze_auf_spur(a,r[0],minf(4.0,zs));a.verkehr["route"]=r.slice(2);a.verkehr["eile"]=2.1;if r.size()>1:a.verkehr["naechste"]=r[1]
	a.sirene_an(true);v._fahrer(a,"Medical_Male_02");t=0.0
	while true:
		await takt;t+=_dt
		if k!=_tok:return false
		if a.verkehr.spur==zi and a.verkehr.knoten<0:
			var re:=zs-float(a.verkehr.s);a.verkehr["eile"]=clampf(re/14.0,0.0,1.6);if re<1.2 or float(a.verkehr.v)<.15 and re<5.0:a.verkehr["eile"]=0.0;break
		if t>45.0:break
	if a.global_position.distance_to(o)>30.0:a.sirene_an(false);a.verkehr.erase("eile");li.steh("aufstehen");Spiel.ruf(li,"Alles gut. Es war nur der Labskaus.",3.0);return await warte(3.0)
	a._sir.stop();a.sirene=false;await warte(.8);if k!=_tok:return false
	var aerzte:=[]
	for i in 2:
		var q:=a.global_transform*Vector3(1.7 if i==0 else -1.7,0,-1.0+i*2.2);var x:=_figur(["Medical_Female_03","Medical_Male_02"][i],q,a.rotation.y,"stehen1");x.fig.toenen(Color.WHITE);x.halte("koffer") if i==0 else null;aerzte.append([x,x.global_position]);var w:=o+Vector3(-.8 if i==0 else .1,0,-.7 if i==0 else -.95);_rolle_geht(x,PackedVector3Array([w]) if Navi.aktuell==null else Navi.aktuell.weg(q,w),2.4)
	he.steh("stehen2");he.schau(o)
	if not await warte(5.0):return false
	for x in aerzte:if is_instance_valid(x[0]):x[0].lass();x[0].schau(o);x[0].steh("hocke_arbeit")
	Spiel.ruf(aerzte[0][0],["Puls ist da. Humor auch?","Wann haben Sie zuletzt gegessen? Und bitte nicht „Labskaus“ sagen.","Wie viele Finger? Das ist ein Fischbrötchen. Gut, das zählt."][randi()%3],3.6)
	if not await warte(6.0):return false
	li.steh("strecken",.8);Spiel.ruf(li,["Mir geht es gut. Ich hab nur den Preis vom Hering gesehen.","Wo bin ich? Haversund? Ach so. Dann ist ja alles normal.","Ich hab das Grüne Leuchten gesehen! Oder eine Ampel."][randi()%3],4.0)
	if not await warte(4.0):return false
	for x in aerzte:if is_instance_valid(x[0]):x[0].ruhe="stehen1";_rolle_geht(x[0],Navi.aktuell.weg(x[0].global_position,x[1]),1.7)
	if not await warte(6.0):return false
	for x in aerzte:if is_instance_valid(x[0]):x[0].verschwinde()
	await warte(1.0);if k!=_tok:return true
	a.blaulicht=false;a.verkehr.erase("eile");a.remove_meta("fest");dinge.erase(a);return true
# ---- 9 Verfolgungsjagd zieht vorbei -------------------------------------------------------------
func _jagd()->bool:
	var n:=Spiel.netz;var v:=Spiel.verkehr;var zi:=int(n.naechste_spur(_sp())[0]);var r:Array[int]=[zi];var L:=0.0
	for i in 8:
		var vorg:=[];for x in n.spuren.size():if (n.spuren[x].folge as Array).has(r[0]) and n.spuren[x].a!=n.spuren[r[0]].b:vorg.append(x)
		if vorg.is_empty() or L>150.0:break
		r.push_front(vorg[randi()%vorg.size()]);L+=n.spuren[r[0]].l
	if L<70.0 or n.spuren[r[0]].l<40.0:return false
	for i in 9:
		var f:=(n.spuren[r[-1]].folge as Array).filter(func(x):return n.spuren[x].b!=n.spuren[r[-1]].a);if f.is_empty():break
		r.append(f[randi()%f.size()])
	var k:=_tok;var au:Array=[]
	for i in 2:
		var a:=Fahrzeug.neu(["limousine","wache"][i],3 if i==0 else -1);v.add_child(a);v.autos.append(a);dinge.append(a);a.set_meta("fest",true);a.set_meta("auftrag",true);a.set_meta("zu",true);v.setze_auf_spur(a,r[0],24.0-i*17.0);a.verkehr["route"]=r.slice(2);a.verkehr["naechste"]=r[1];a.verkehr["eile"]=2.35;v._fahrer(a,"Male_Adult_08" if i==0 else "Police_Male_03");au.append(a)
	au[1].sirene_an(true);var t:=0.0;var da:=false;var alt:=999.0
	while t<48.0:
		await takt;t+=_dt
		if k!=_tok:return false
		if not is_instance_valid(au[0]) or not is_instance_valid(au[1]) or au[0].frei or au[1].frei:break
		au[1].verkehr["eile"]=clampf(2.35+(au[0].global_position.distance_to(au[1].global_position)-15.0)*.05,1.6,2.9);var e:=_abstand(au[0].global_position)
		if e<24.0 and not da:da=true;Spiel.leute.schreck(au[0].global_position,7.0);var z:=Spiel.leute.zeuge(_sp()+Vector3.UP,16.0);if z:Spiel.ruf(z,["Die Wache! Und zwar schnell! Seit wann das denn?","Was hat der angestellt? Falsch geparkt?","Achtung, Kinder und Rentner von der Straße!"][randi()%3],3.0)
		if da and e>130.0:break
	if is_instance_valid(au[1]):au[1].sirene_an(false)
	return da
# ---- 10 Wettlauf ------------------------------------------------------------------------------
func _wettlauf()->bool:
	var o:=_platz(16,36);if o==Vector3.INF or Zeit.regen>.3:return false
	var k:=_tok;var n:=Spiel.netz;var a:=_figur(["Sports_Male_04","Sports_Female_02"][randi()%2],o,Szenen.blick(o,_sp()),"stehen3");a.fig.toenen(Color.WHITE);ziel=[{"node":a,"farbe":FARBE,"text":"Wettlauf"}]
	if not await _druck(a,"Ansprechen",2.3,80.0,70.0,_rufer(a,["He! Du siehst schnell aus. Wettrennen?","Um zehn Taler! Traust du dich?","Meine Uhr sagt, ich brauche einen Gegner."])):return false
	var zi:=-1;for v in 80:
		var i:=randi()%n.gehn.size();var d:=n.gehn[i].distance_to(o);if d>85.0 and d<150.0 and not n.gehk[i].is_empty() and n.gehn[i].z<190.0:zi=i;break
	if zi<0:return false
	var w:=pfad(a.global_position,zi);if w.size()<4 or Netz.l3(w)>260.0:Spiel.ruf(a,"Ach nee, da ist Kopfsteinpflaster. Ein andermal!",2.8);return true
	var z:=w[w.size()-1];var wo:=Spiel.ort_name(z);var i2:=await Spiel.auftraege.wahl("„Bis zur Ecke %s, um zehn Taler. Dabei?“"%wo,["Abgemacht!","Heute nicht"]);if k!=_tok:return false
	if i2!=0 or Spiel.spieler.geld<10:Spiel.ruf(a,"Schade. Dann laufe ich gegen meinen Schatten. Der gewinnt immer." if i2!=0 else "Zehn Taler solltest du schon haben!",3.0);return true
	ziel=[{"ort":z,"farbe":Hud.GOLD,"text":"Ziel"}];for s in ["Drei …","Zwei …","Eins …"]:Spiel.ruf(a,s,.9);if not await warte(.9):return false
	Spiel.ruf(a,"Los!",1.0);Ton.spiele("ziel",-3.0);_rolle_geht(a,w,5.0+minf(float(zahl.wettlauf)*.06,.35));var t:=0.0
	while true:
		await takt;t+=_dt
		if k!=_tok:return false
		var sp_da:=_abstand(z)<3.4 and Spiel.spieler.z!=Spieler.Z.AUTO;var a_da:=a.global_position.distance_to(z)<2.4
		if Spiel.spieler.z==Spieler.Z.AUTO:Spiel.ruf(a,"Mit dem Auto?! Das zählt nicht!",3.0);return true
		if sp_da:
			ziel=[];_lohn(10,1,"Wettlauf gewonnen");await warte(2.5);if is_instance_valid(a):Spiel.ruf(a,"Ich hatte … Gegenwind!",3.0)
		elif a_da:ziel=[];a.t=Passant.T.STEHT;a.steh("jubeln");Spiel.spieler.geld-=10;Spiel.hud.hinweis("Verloren   −10 Taler",3.0);Ton.spiele("scheitern",-8.0)
		elif t<90.0:continue
		return await warte(3.0)
	return false
# ---- Alltag: Geplauder und Bemerkungen --------------------------------------------------------------
func _alltag(dt:float)->void:
	var s:=Spiel.spieler;_plausch-=dt;_komm-=dt;_nass=60.0 if s.z==Spieler.Z.SCHWIMMEN else maxf(0.0,_nass-dt)
	if s.z==Spieler.Z.AUTO:return
	var p:=s.global_position
	if _plausch<=0.0:
		_plausch=3.0
		for l in Spiel.leute.nahe(p,8.0):
			if not is_instance_valid(l) or l.ko or l.t==Passant.T.FLIEHT or l.global_position.distance_to(p)>8.5 or l is Radler:continue
			var b:Passant=l.begleiter if l.begleiter!=null and is_instance_valid(l.begleiter) else null
			if b==null and l.rolle=="platz" and String(l.ruhe).begins_with("reden"):for m in Spiel.leute.nahe(l.global_position,2.0):if m!=l and is_instance_valid(m) and m.rolle=="platz" and m.global_position.distance_to(l.global_position)<2.2 and not m.ko:b=m
			if b:Gerede.plausch(l,b);_plausch=randf_range(11.0,20.0);break
	if _komm<=0.0:
		_komm=1.2;var best:Passant=null;var bd:=6.0
		for l in Spiel.leute.nahe(p,6.0):
			if not is_instance_valid(l) or l.ko or l.rolle!="passant" or l.t==Passant.T.FLIEHT or l is Radler or l.partner!=null:continue
			var d:Vector3=l.global_position-p;var e:=d.length();if e<bd and Vector3(-sin(l.rotation.y),0,-cos(l.rotation.y)).dot(-d.normalized())>.2:bd=e;best=l
		if best==null:return
		var t:=_bemerkung(s);if t!="":Spiel.ruf(best,t,maxf(2.4,t.length()*.06));_komm=randf_range(14.0,26.0)
		elif bd<3.4 and randf()<.22:
			var an:=Gerede.ansehen();_komm=randf_range(16.0,30.0);var g:String=Gerede.gruss() if an>=10 else (["Moin.","Moin, moin.","Tach.","Na?","Moin!"][randi()%5] if not Zeit.ist_nacht() else ["'n Abend.","Nacht.","Moin. Auch nachts."][randi()%3]);if an<=-8:g=Gerede._nimm(Gerede.SCHLECHT)
			Spiel.ruf(best,g,2.2)
func _bemerkung(s:Spieler)->String:
	if s.z==Spieler.Z.RAD:return ["Schönes Rad! Gehört das dir?","Klingeln nicht vergessen!","Vorsicht, Kopfsteinpflaster!"][randi()%3] if randf()<.12 else ""
	if s.waffe=="brecheisen":return ["Baust du was? Bitte sag, dass du was baust.","Mit dem Ding in der Hand grüßt man aber nicht.","Schlüssel verloren?"][randi()%3] if randf()<.5 else ""
	if _nass>25.0 and s.z!=Spieler.Z.SCHWIMMEN:return ["Du tropfst.","Warst du schwimmen? Mit Schuhen?","Da ist jemand in den Hafen gefallen. Willkommen im Verein."][randi()%3] if randf()<.6 else ""
	var v:=Vector2(s.velocity.x,s.velocity.z).length()
	if v>5.0:return ["Wo brennt's denn?","Nicht so schnell, die Stadt läuft nicht weg!","Der Bus ist weg! Es gibt keinen Bus!"][randi()%3] if randf()<.16 else ""
	if s.geduckt>.5:return ["Hast du was verloren?","Rückenschmerzen? Kenn ich.","Ich seh dich, weißt du."][randi()%3] if randf()<.6 else ""
	if s.leben<35.0:return ["Du siehst schlimm aus. Trink einen Kaffee.","Soll ich jemanden rufen?","Wer war das denn? Eine Treppe?"][randi()%3] if randf()<.6 else ""
	if s.lampe and not Zeit.ist_nacht():return "Du weißt, dass es Tag ist, ja?" if randf()<.4 else ""
	if s.global_position.y>Spiel.welt.boden_y(s.global_position.x,s.global_position.z)+.6:return ["Komm da runter!","Schöne Aussicht?","Das ist kein Klettergerüst!"][randi()%3] if randf()<.5 else ""
	return ""
