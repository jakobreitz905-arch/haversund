extends Node
## Spielkern: verbindet Welt, Spieler, Leute, Verkehr, Fahndung, Aufträge und Spielstand
signal laerm(ort:Vector3,weite:float,wer:Node3D)
signal schuss_gefallen(ort:Vector3)
signal fahndung_neu(stufe:int)
const MODELLE:=["Female_Adult_04","Male_Adult_20","Female_Adult_07","Male_Adult_04"]
const DATEI:="user://spielstand.json"
var welt:Welt;var spieler:Spieler;var kamera:Kamera;var hud:Hud;var menue:Menue;var netz:Netz;var leute:Passanten;var verkehr:Verkehr;var auftraege:Auftraege;var geheim:Geheimnisse;var fauna:Fauna;var szenen:Szenen;var ereignisse:Ereignisse;var folgen:Folgen;var besitz:Besitz;var garage:Garage;var neben:Neben;var radio:Radio;var leben:Leben
var laeuft:=false;var auto_gesperrt:=false;var in_auftrag:=false;var in_gespraech:=false
var punkte:Array[Dictionary]=[]       # {ort/node, r, text, tu, wenn?, blick?}
var tueren:Array[Tuer]=[]
var stand:={}
# Fahndung
var fahndung:=0;var _druck:=0.0;var _ungesehen:=0.0;var _meldung:=-1.0;var _melde_wert:=0.0;var letzter_ort:=Vector3.ZERO;var _wt:=2.0;var streifen:Array=[];var wachen:Array[Gegner]=[];var fahndung_aus:=false;var _gesehen:=false;var _parkt:=0.0
const ANHALTEN:=.06;var _zl:=0.0;var _zl_f:=1.0;var _an:=0.0;var _frisch:=false # der Zeitschritt des laufenden Bildes stammt noch vom alten Tempo
func _ready()->void:
	process_mode=Node.PROCESS_MODE_ALWAYS;laerm.connect(_laerm);schuss_gefallen.connect(_geschossen);neuer_stand()
func neuer_stand()->void:stand={"auftrag":0,"modell":MODELLE[0],"geld":40,"rucksack":{"kaffee":1},"munition":0,"magazin":12,"besitz":["faust"],"flaschen":[],"orte":[],"stunde":17.9,"tag":1,"ort":[],"blick":0.0,"zeit":0.0,"ko":0,"fertig":false,"dinge":[],"ansehen":0,"unfug":0,"neben":{},"folgen":{"wert":{},"merk":{},"post":[]},"meldungen":[]}
func hat_stand()->bool:return Ablage.da(DATEI)
var lade_fehler:="";var aus_sicherung:=false # Ergebnis des letzten Ladens, siehe Ablage.lies
func laden_stand()->bool:
	var a:=Ablage.lies(DATEI);lade_fehler=a.fehler;aus_sicherung=a.sicherung;if lade_fehler!="":return false
	neuer_stand();stand.merge(a.stand,true);return true
func speichern(zeigen:=true)->bool:
	if spieler==null:return false
	stand.geld=spieler.geld;stand.rucksack=spieler.rucksack.daten();stand.munition=spieler.munition;stand.magazin=spieler.magazin;stand.besitz=spieler.besitz.duplicate();stand.stunde=Zeit.stunde;stand.tag=Zeit.tag;var p:=spieler.global_position if spieler.z!=Spieler.Z.AUTO else spieler.letzter_boden;stand.ort=[p.x,p.y,p.z];stand.blick=spieler.rotation.y;stand.modell=spieler.fig.modell
	stand["wolken"]=Zeit.ziel_wolken;stand["koennen"]=spieler.koennen.daten();stand["ruestung"]=spieler.ruestung;stand["geladen"]=spieler.geladen.duplicate();stand["patronen"]=spieler.patronen.duplicate();stand["teile"]=spieler.teile.duplicate(true);stand["regen"]=Zeit.ziel_regen;stand["nass"]=Zeit.nass
	var sicht:=stand   # mitten im Kapitel gilt noch der Stand von vorher
	if auftraege and not auftraege._vorher.is_empty():sicht=stand.duplicate();sicht.folgen=auftraege._vorher.folgen;sicht.geld=mini(int(stand.geld),int(auftraege._vorher.geld))
	var e:=Ablage.schreibe(DATEI,sicht)
	if e!=OK:
		push_warning("Speichern fehlgeschlagen: "+error_string(e));if hud:hud.hinweis("Speichern hat nicht geklappt. Ist der Speicherplatz voll?",6.0)
		return false
	if zeigen and hud:hud.gespeichert()
	return true
func anwenden_stand()->void:
	spieler.geld=int(stand.geld);spieler.rucksack.lies(stand.rucksack);spieler.munition=int(stand.munition);spieler.magazin=int(stand.magazin);spieler.besitz.clear();for b in stand.besitz:spieler.besitz.append(String(b))
	Zeit.tag=int(stand.tag);Zeit.setze(float(stand.stunde),float(stand.get("nass",.5)),float(stand.get("wolken",.46)),float(stand.get("regen",0.0)))
	spieler.koennen.lies(stand.get("koennen",{}));spieler.rucksack.mehr=spieler.koennen.taschen();spieler.ruestung=clampf(float(stand.get("ruestung",0.0)),0.0,100.0)
	spieler.geladen={"revolver":6,"flinte":2,"leuchtpistole":1};spieler.patronen={"schrot":0,"leucht":0};spieler.teile={}
	for p in [["geladen",spieler.geladen],["patronen",spieler.patronen]]:if stand.get(p[0]) is Dictionary:for k in stand[p[0]]:p[1][k]=int(stand[p[0]][k])
	if stand.get("teile") is Dictionary:spieler.teile=(stand.teile as Dictionary).duplicate(true)
	spieler.besitz.assign(spieler.besitz.filter(func(w:String)->bool:return Mensch.WAFFEN.has(w)));spieler.waffe_nehmen("faust");spieler.leben_max_neu();spieler.leben=spieler.leben_max
	if spieler.fig.modell!=stand.modell and stand.modell in Kleidung.FIGUREN:spieler.modell_wechseln(stand.modell)
	else:spieler._rucksack_an();spieler.aussehen_neu()
	if (stand.ort as Array).size()==3:spieler.versetze(Vector3(stand.ort[0],stand.ort[1]+.1,stand.ort[2]),float(stand.blick))
# ---- Umgebung -------------------------------------------------------------
func ort(n:String,a:String,i:=0)->Vector3:
	var k:=0
	for o in welt.daten.orte:
		if o.n==n and o.a==a:
			if k==i:return Vector3(o.p[0],o.p[1],o.p[2])
			k+=1
	push_error("Ort fehlt: "+n+"/"+a);return Vector3.ZERO
func marke(n:String)->Vector3:
	for m in welt.daten.marken:if m.n==n:return Vector3(m.p[0],m.p[1],m.p[2])
	push_error("Marke fehlt: "+n);return Vector3.ZERO
func boden(x:float,z:float)->Vector3:return Vector3(x,welt.boden_y(x,z),z)
func ort_name(p:Vector3)->String:
	var r:=welt.raum_bei(p)
	if not r.is_empty():return {"kontor":"Kontor Rolvering","bote":"Haversunder Bote","schiff":"Schiffsbedarf Quast","cafe":"Kaffeerösterei Lönn","fisch":"Fischladen Jorid","anker":"Gasthaus Zum Anker","museum":"Stadtmuseum","wache":"Stadtwache","kirche":"St.-Nikolai-Kirche","boot":"Bootshaus","fischhalle":"Fischhalle","halle7":"Halle 7","huette":"Funkhütte"}.get(r.n,"")
	var a:=welt.bodenart(p.x,p.z)
	if a==4:return "Marktplatz"
	if a==12:return "Mole"
	if a==8:return "Strand"
	if a==10:return "Strandpromenade"
	if a==13:return "Bürgerpark" if p.x<-100 else "Kirchhof"
	if a==7:return "Haversunder Bucht" if p.z>180 else "Wasser"
	if p.z>192 and p.x>146:return "Frachthafen"
	if a==6:return "Hafenkai"
	if p.z<-285 and absf(p.x+20)<200:return "Tannenwald"
	var best:="";var bd:=16.0
	for g in [welt.daten.strassen,welt.daten.wege]:
		for s in g:
			for i in range(1,s.p.size()):
				var x:=Vector2(s.p[i-1][0],s.p[i-1][1]);var y:=Vector2(s.p[i][0],s.p[i][1]);var q:=Geometry2D.get_closest_point_to_segment(Vector2(p.x,p.z),x,y).distance_to(Vector2(p.x,p.z));if q<bd:bd=q;best=s.name
	return best if best!="" else "Haversund"
func naechster_punkt(s:Spieler)->Dictionary:
	var best:={};var bw:=99.0;var p:=s.global_position;var f:=s.vorn();var kf:=kamera.flach()
	for q in punkte:
		var o:Vector3=(q.node as Node3D).global_position if q.has("node") and is_instance_valid(q.node) else q.get("ort",Vector3.INF)
		if o==Vector3.INF or (s.z==Spieler.Z.SCHWIMMEN and not q.get("wasser",false)):continue
		var d:=o-p;if absf(d.y)>1.9:continue
		d.y=0;var l:=d.length();if l>float(q.get("r",1.7)):continue
		if q.has("wenn") and not (q.wenn as Callable).call():continue
		var w:=l*(1.5-.5*maxf(d.normalized().dot(f),d.normalized().dot(kf)))-float(q.get("vorrang",0.0));if w<bw:bw=w;best=q
	if s.z==Spieler.Z.SCHWIMMEN:return best
	if not in_gespraech and fahndung<2:
		for l in get_tree().get_nodes_in_group("leute"):
			if s.z==Spieler.Z.RAD and s.rad_v>1.2:break
			if l.ko or not l.ansprechbar or l.t==Passant.T.FLIEHT or l.t==Passant.T.ROLLE:continue
			var d:Vector3=l.global_position-p;if absf(d.y)>1.5:continue
			d.y=0;var e:=d.length();if e>2.0+(0.8 if l.rolle=="personal" else 0.0) or d.normalized().dot(f)<.1:continue
			var w:=e*(1.5-.5*d.normalized().dot(f));if w<bw:bw=w;best={"node":l,"text":"Ansprechen"+(": "+l.name_anzeige if l.name_anzeige!="" else ""),"tu":ansprechen.bind(l),"blick":true}
	if verkehr and not auto_gesperrt and s.z!=Spieler.Z.RAD:
		var a:=verkehr.naechstes_auto(p)
		if a and bw>(.35 if a.gehoert_spieler else .9):best={"node":a,"text":"Einsteigen","tu":verkehr.nimm.bind(a)}
	return best
func punkt(o:Variant,text:String,tu:Callable,r:=1.7,wenn:=Callable(),vorrang:=0.0)->Dictionary:
	var d:={"text":text,"tu":tu,"r":r,"vorrang":vorrang}
	if o is Node3D:d["node"]=o
	else:d["ort"]=o
	if wenn.is_valid():d["wenn"]=wenn
	punkte.append(d);return d
func punkt_weg(d:Dictionary)->void:punkte.erase(d)
func _laerm(o:Vector3,w:float,wer:Node3D)->void:
	for g in get_tree().get_nodes_in_group("gegner"):g.hoere(o,w,wer)
	if w>40.0 and leute:leute.schreck(o,30.0);verkehr.schreck(o,38.0)
## Kurzer Ausruf einer Figur als Untertitel und mit bewegtem Mund
func ruf(wer:Node3D,text:String,dauer:=2.6)->void:
	if hud==null or not is_instance_valid(wer):return
	var d:=wer.global_position.distance_to(kamera.c.global_position);if d>26.0:return
	var n:String=wer.get("name_anzeige") if wer.get("name_anzeige") else "";hud.ausruf(wer,n,text,dauer);var k:Koerperspiel=wer.fig.koerper;k.spricht=true;var rede_s:=Ton.rede(wer,text,-8.0);get_tree().create_timer(minf(dauer,rede_s+.1),false).timeout.connect(mund_zu.bind(k.get_instance_id()))
func mund_zu(id:int)->void:
	var k=instance_from_id(id);if k:k.spricht=false
const SPRUECHE_TAG:=["Moin.","Schönes Licht heute.","Riecht nach Regen.","Hast du die Möwen gesehen? Frech wie immer.","Der Kaffee bei Birte Lönn ist der beste an der Küste.","Am Hafen ist wieder Betrieb. Fragt sich nur, wofür.","Der Leuchtturm? Seit dem Unglück dunkel.","Im Anker gibt es abends Labskaus. Oder Streit. Je nachdem.","Ich hab eine Flaschenpost gefunden. Lag am Strand unter dem Pier.","Rolvering kauft die halbe Stadt auf. Sag das aber nicht laut.","Der alte Wasserturm hat die beste Aussicht.","Entschuldige, ich hab es eilig.","Früher war mehr Fisch.","Im Wald steht eine Funkhütte. Da brennt manchmal Licht."]
const SPRUECHE_NACHT:=["Spät unterwegs, was?","Nachts hört man die Taue knarren.","Ich will nur noch nach Hause.","Die Laternen flackern wieder.","Hast du den Lieferwagen ohne Licht gesehen?"]
## Ruf in der Stadt: steigt durch Hilfe, faellt durch Unfug
func ansehen(n:int)->void:
	var alt:=int(stand.get("ansehen",0));stand["ansehen"]=clampi(alt+n,-30,99)
	if n<0:stand["unfug"]=int(stand.get("unfug",0))+1
	elif hud and laeuft:hud.hinweis("Ansehen in Haversund +%d"%n,2.2)
	for x in [[5,"Man kennt dich langsam. Im Guten."],[14,"Die Leute grüßen dich jetzt mit Namen."],[30,"Halb Haversund schuldet dir ein Bier."]]:if alt<x[0] and alt+n>=x[0] and hud:hud.hinweis(x[1],4.5)
func meldung(t:String)->void:
	var l:Array=stand.get("meldungen",[]);l.append(t)
	if l.size()>4:l.pop_front()
	stand["meldungen"]=l
func ansprechen(l:Passant)->void:
	if not is_instance_valid(l):return
	if neben and neben.faenger.is_valid() and neben.faenger.call(l):return
	l.schau(spieler.global_position);l._warte=3.4;l.fig.koerper.blick_ziel=spieler.kopf();var t:="";spieler.fig.tu("winken",1.3) if randf()<.25 else null
	if l.rolle=="personal" and auftraege and auftraege.personal(l):return
	if l.zeilen.size()>0:var i:int=l.get_meta("zeile",0);t=l.zeilen[i%l.zeilen.size()];l.set_meta("zeile",i+1)
	else:t=Gerede.satz(l)
	ruf(l,t,maxf(2.6,t.length()*.065))
	if l.t==Passant.T.STEHT and l.rolle in ["bewohner","passant"]:l.fig.spiele("reden1",.3);get_tree().create_timer(3.4,false).timeout.connect(l.ausgeredet)
## Zeitlupe und kurzes Anhalten bei Treffern duerfen sich ueberlappen: Es gilt immer das langsamere, danach wieder normales Tempo
func zeitlupe(f:float,dauer:float)->void:_zl_f=f;_zl=dauer;_frisch=true;_tempo()
func anhalten(dauer:float)->void:_an=maxf(_an,dauer);_frisch=true;_tempo()
func normales_tempo()->void:_zl=0.0;_an=0.0;_tempo()
func _tempo()->void:Engine.time_scale=minf(_zl_f if _zl>0.0 else 1.0,ANHALTEN if _an>0.0 else 1.0)
func fallen_lassen(art:String,p:Vector3)->void:
	if spieler.hat_waffe("pistole") or spieler.hat_waffe("revolver") or art!="munition":
		var m:=MeshInstance3D.new();m.mesh=load("res://stadt/vorlagen/paket.res");m.scale=Vector3.ONE*.5;welt.add_child(m);m.global_position=p+Vector3(.5,.02,.2);var d:=punkt(m,"Munition nehmen",func():pass,1.6);d.tu=func():punkt_weg(d);m.queue_free();spieler.munition+=9;Ton.spiele("nehmen",-4.0);hud.hinweis("+9 Schuss",1.8)
		m.tree_exiting.connect(punkt_weg.bind(d));get_tree().create_timer(90.0,false).timeout.connect(m.queue_free)
# ---- Fahndung -------------------------------------------------------------
const TATEN:={"angriff":.7,"schuss":1.3,"ueberfahren":1.1,"autodiebstahl":1.0,"autoknacken":.6,"wache":1.2,"einbruch":.8,"schuesse":.8}
func vergehen(art:String,p:Vector3)->void:
	if fahndung_aus or not laeuft:return
	var w:float=TATEN.get(art,.5);var sofort:=false;ansehen(-1)
	for l in leute.nahe(p,26.0):if is_instance_valid(l) and not l.ko and l.fig.modell.begins_with("Police"):sofort=true
	for g in wachen:if is_instance_valid(g) and not g.ko and g.global_position.distance_to(p)<45.0:sofort=true
	if art=="wache":sofort=true
	if fahndung>0 and (sofort or art in ["schuss","ueberfahren"]):_druck+=w*.55;_stufe();return
	if sofort:_druck=maxf(_druck+w,1.0);letzter_ort=p;_stufe();return
	if _meldung>0.0:_melde_wert+=w*.4;return
	var z:=leute.zeuge(p,60.0 if art in ["schuss","schuesse"] else 30.0)
	if z:_meldung=3.2;_melde_wert=maxf(w,1.0);letzter_ort=p;ruf(z,["Ich rufe die Wache!","Hilfe! Wache!","Das melde ich!"].pick_random(),2.4)
## Schuesse auf offener Strasse fallen auf, ausser man wehrt sich gerade gegen Bewaffnete
func _geschossen(o:Vector3)->void:
	for g in get_tree().get_nodes_in_group("gegner"):
		if not g.ko and not g.is_in_group("wache") and g.a==Gegner.A.KAMPF and g.global_position.distance_to(o)<60.0:return
	vergehen("schuesse",o)
func _stufe()->void:
	var n:=clampi(int(floor(_druck)),0,5)
	if n>fahndung:
		_ungesehen=-9.0 if fahndung==0 else 0.0;fahndung=n;_wt=minf(_wt,1.5);fahndung_neu.emit(n);hud.fahndung(n);Ton.spiele("fahndung",-3.0)
func fahndung_setzen(n:int)->void:
	_druck=float(n);_meldung=-1.0
	if n==0:fahndung=0;_aufloesen();fahndung_neu.emit(0);hud.fahndung(0)
	else:fahndung=0;_stufe()
func _aufloesen()->void:
	for g in wachen:
		if is_instance_valid(g) and not g.ko and not g.has_meta("fest"):g.a=Gegner.A.RUHE;g.heim=Vector3.INF;g.gewahr=0.0;g.set_meta("ab",Time.get_ticks_msec())
	for s in streifen:if is_instance_valid(s):s.auto.sirene_an(false);s.ruhe=999.0
func _fahndung_takt(dt:float)->void:
	if _meldung>0.0:
		_meldung-=dt;if _meldung<=0.0:_druck=maxf(_druck,_melde_wert);_stufe()
	_wt-=dt;var p:=spieler.global_position;_parkt=_parkt+dt if spieler.z==Spieler.Z.AUTO and spieler.auto and spieler.auto.linear_velocity.length()<1.4 else 0.0
	for i in range(wachen.size()-1,-1,-1):
		var g:=wachen[i];if not is_instance_valid(g):wachen.remove_at(i);continue
		if g.has_meta("fest"):continue
		var d:=g.global_position.distance_to(p);if (fahndung==0 and d>40.0 and not verkehr._sichtbar(g.global_position,90.0)) or d>150.0 or (g.ko and d>45.0):wachen.remove_at(i);g.queue_free()
	for i in range(streifen.size()-1,-1,-1):
		var s=streifen[i];if not is_instance_valid(s):streifen.remove_at(i);continue
		var a:Fahrzeug=s.auto;var d:=a.global_position.distance_to(p)
		if (fahndung==0 and d>60.0 and not verkehr._sichtbar(a.global_position)) or d>260.0:streifen.remove_at(i);verkehr.autos.erase(a);Uebergang.entferne(a);continue
		# Besatzung steigt aus, wenn der Spieler zu Fuss ist
		if fahndung>0 and not s.has_meta("leer") and s.steht() and ((d<22.0 and spieler.z!=Spieler.Z.AUTO) or (d<11.0 and _parkt>1.4)):
			s.set_meta("leer",true);s.ruhe=999.0
			for k in 2:_wache_rein(a.global_transform*Vector3(1.6 if k==0 else -1.6,0,.3),a.rotation.y)
	_sperre(dt)
	if fahndung==0:return
	var ges:=false
	for g in wachen:if is_instance_valid(g) and not g.ko and g.sicht_t<.6 and g.a==Gegner.A.KAMPF:ges=true
	for s in streifen:
		if is_instance_valid(s) and not s.has_meta("leer") and s.auto.global_position.distance_to(p)<55.0 and s._frei(s.auto.global_position,p):ges=true
	if ges:
		if not _gesehen:pass
		_ungesehen=0.0;letzter_ort=p
	else:
		var nah:=false # Solange noch niemand in der Naehe sucht, laeuft die Frist langsamer
		for g in wachen:if is_instance_valid(g) and not g.ko and g.global_position.distance_to(p)<90.0:nah=true
		for s in streifen:if is_instance_valid(s) and s.auto.global_position.distance_to(p)<120.0:nah=true
		_ungesehen+=dt*(1.0 if nah else .35)
	_gesehen=ges
	# Wagen kennen nur, was jemand sieht; danach suchen sie rund um die letzte Stelle
	for s in streifen:
		if not is_instance_valid(s) or s.has_meta("leer"):continue
		if _ungesehen<2.0:s.modus="jagd";s.ziel=spieler
		elif s.modus=="jagd":s.modus="ziel";s.fertig=false;s._t=0.0;s.ziel_ort=letzter_ort
		elif s.fertig:
			var sp:Dictionary=netz.spuren.pick_random();for k in 12:
				var c:Dictionary=netz.spuren.pick_random();if (c.p[0] as Vector3).distance_to(letzter_ort)<130.0:sp=c;break
			s.ziel_ort=sp.p[sp.p.size()-1];s.fertig=false;s._t=0.0
	var frist:=(9.0+fahndung*6.0)*Folgen.frist();hud.flucht(clampf(_ungesehen/frist,0.0,1.0))
	if _ungesehen>frist:fahndung_setzen(0);_druck=0.0;hud.hinweis("Abgehängt. Die Wache hat deine Spur verloren.",3.5);Ton.spiele("entkommen",-4.0);return
	if _wt<=0.0:
		_wt=3.0;var aktiv:=0
		for g in wachen:if is_instance_valid(g) and not g.ko and not g.has_meta("fest"):aktiv+=1
		var wagen:=0
		for s in streifen:if is_instance_valid(s) and not s.has_meta("leer") and s.auto.leben>0.0:wagen+=1
		if wagen<[0,1,1,2,3,3][fahndung] and p.z<240.0:_streife()
		if aktiv<[0,1,3,4,6,8][fahndung] and spieler.z!=Spieler.Z.AUTO:_fusswache()
## Der Streifenwagen verliert seinen Fahrer: Die Besatzung steigt aus und sucht zu Fuss weiter
func streife_leeren(a:Fahrzeug)->void:
	a.leeren()
	for s in streifen:
		if not is_instance_valid(s) or s.auto!=a or s.has_meta("leer"):continue
		s.set_meta("leer",true);s.ruhe=999.0
		if fahndung>0:for k in 2:_wache_rein(a.global_transform*Vector3(1.6 if k==0 else -1.6,0,.3),a.rotation.y)
func _wache_rein(p:Vector3,blick:float)->Gegner:
	var sp:=fahndung>=4 and randf()<.6;var g:=Gegner.neu("Police_Female_01" if sp else "Police_Male_03","spezial" if sp else "wache",110.0);welt.add_child(g);p.y=welt.boden_y(p.x,p.z)+.05;g.setze(p,blick);g.heim=Vector3.INF;g.letzte=letzter_ort;g.a=Gegner.A.KAMPF;g.sicht_t=1.0;g.treff=.34+.05*fahndung;wachen.append(g);return g
func _fusswache()->void:
	var best:=Vector3.INF;var bd:=1e9
	for i in netz.gehn.size():
		var k:=netz.gehn[i];var d:=k.distance_to(letzter_ort);if d<26.0 or d>75.0 or verkehr._sichtbar(k,70.0):continue
		var w:=d+randf()*22.0;if w<bd:bd=w;best=k
	if best!=Vector3.INF:_wache_rein(best,0.0)
## Strassensperre: zwei Wagen quer voraus auf der Fluchtrichtung, ab Stufe 4
var sperren:Array[Fahrzeug]=[];var _sperre_t:=8.0
func _sperre(dt:float)->void:
	for i in range(sperren.size()-1,-1,-1):
		var a:=sperren[i];if not is_instance_valid(a) or a.gehoert_spieler or a.ausgebrannt:sperren.remove_at(i);continue
		if a.global_position.distance_to(spieler.global_position)>210.0 or (fahndung==0 and not verkehr._sichtbar(a.global_position)):sperren.remove_at(i);verkehr.autos.erase(a);Uebergang.entferne(a)
	if fahndung<4 or auftraege.aktiv or spieler.auto==null or not sperren.is_empty():return
	_sperre_t-=dt;var v:=spieler.auto.linear_velocity;if _sperre_t>0.0 or v.length()<9.0:return
	_sperre_t=1.0;var f:=v.normalized();var best:=Vector3.INF;var ri:=f;var bw:=.8
	for sp:Dictionary in netz.spuren:
		var q:PackedVector3Array=sp.p
		for k in range(1,q.size()-1,2):
			var e:=q[k]-spieler.global_position;var l:=e.length();if l<75.0 or l>135.0 or e.dot(f)/l<bw or verkehr._sichtbar(q[k],110.0):continue
			var r2:=(q[k+1]-q[k]).normalized();if absf(r2.dot(f))<.6:continue
			bw=e.dot(f)/l;best=q[k];ri=r2
	if best==Vector3.INF:return
	for b in verkehr.autos:if is_instance_valid(b) and b.has_meta("fest") and b.global_position.distance_to(best)<12.0:return
	_sperre_t=30.0;var re:=ri.cross(Vector3.UP)
	for k in 2:
		var o:=best+re*(k*-4.6+.4);o.y=welt.boden_y(o.x,o.z)+.15
		for b in verkehr.autos:if is_instance_valid(b) and b.global_position.distance_to(o)<4.5 and not b.gehoert_spieler and not b in sperren:verkehr.autos.erase(b);b.queue_free()
		var a:=Fahrzeug.neu("wache");verkehr.add_child(a);verkehr.autos.append(a);a.set_meta("fest",true);a.global_transform=Transform3D(Basis.looking_at(re*(1.0 if k==0 else -1.0)+ri*.25,Vector3.UP),o);a.reset_physics_interpolation();a.sirene_an(true);if a._sir:a._sir.volume_db=-14.0
		sperren.append(a);_wache_rein(o+ri*2.4*signf(ri.dot(f))+re*(k-.5),atan2(f.x,f.z))
	hud.hinweis("Funk der Wache: „Straße dicht. Der kommt hier nicht durch.“",3.5)
func _streife()->void:
	var best:=-1;var bd:=1e9;var o:=Vector3.ZERO;var ri:=Vector3.FORWARD
	for i in netz.spuren.size():
		var q:PackedVector3Array=netz.spuren[i].p
		for k in range(0,q.size()-1,3):
			var d:=q[k].distance_to(spieler.global_position);if d<70.0 or d>170.0 or (d<130.0 and verkehr._sichtbar(q[k],130.0)):continue
			var r:=(q[k+1]-q[k]).normalized();var w:=d*(1.4-r.dot((spieler.global_position-q[k]).normalized())*.4)+randf()*30.0;if w<bd:bd=w;best=i;o=q[k];ri=r
	if best<0:return
	for b in verkehr.autos:if is_instance_valid(b) and b.global_position.distance_to(o)<9.0:return
	var a:=Fahrzeug.neu("wache");verkehr.add_child(a);verkehr.autos.append(a);a.set_meta("fest",true);a.global_transform=Transform3D(Basis.looking_at(ri,Vector3.UP),o+Vector3.UP*.12);a.reset_physics_interpolation();a.v_max=33.0;a.kraft=6400.0;var s:=Streifenwagen.neu(a);s.ziel=spieler;s.tempo=15.0+fahndung*2.3;streifen.append(s);a.linear_velocity=ri*9.0;a.sirene_an(true);a.licht_an=true;verkehr._fahrer(a)
func fahndung_leeren()->void:
	for a in sperren:if is_instance_valid(a) and not a.gehoert_spieler:verkehr.autos.erase(a);a.queue_free()
	sperren.clear()
	for g in wachen:if is_instance_valid(g) and not g.has_meta("fest"):g.queue_free()
	for s in streifen:if is_instance_valid(s):verkehr.autos.erase(s.auto);s.auto.queue_free()
	wachen=wachen.filter(func(g):return is_instance_valid(g) and g.has_meta("fest"));streifen.clear();_druck=0.0;_meldung=-1.0;fahndung=0;hud.fahndung(0);fahndung_neu.emit(0)
func verhaftet()->void:
	if not laeuft or spieler.ko:return
	laeuft=false;spieler.fest(true);hud.titel("Festgenommen","Die Wache nimmt 25 Taler Bußgeld");Ton.spiele("scheitern",-4.0);await get_tree().create_timer(2.6).timeout
	await hud.blende(1.0,.7);fahndung_leeren();if auftraege.aktiv:auftraege.gescheitert_still()
	spieler.geld=maxi(0,spieler.geld-25)
	if auftraege.aktiv_wieder<0:auftraege.vorbereiten()
	spieler.fest(false);spieler.leben=spieler.leben_max;Zeit.vorstellen(1.0);spieler.versetze(marke("wache")+Vector3(1.6,.15,0),-1.57);leute.alle_weg();verkehr.neu_ordnen();laeuft=true;await hud.blende(0.0,.9);if auftraege.aktiv_wieder>=0:auftraege.neu_starten()
func spieler_ko(_art:String)->void:
	if not laeuft:return
	laeuft=false;stand.ko=int(stand.ko)+1;zeitlupe(.35,.9);hud.titel("Ausgeknockt","");Ton.spiele("scheitern",-4.0);await get_tree().create_timer(2.4,true,false,true).timeout;await hud.blende(1.0,.8)
	fahndung_leeren();spieler.kamera.frei()
	if auftraege.aktiv and auftraege.neben_akt.is_empty():auftraege.gescheitert_still();laeuft=true;await auftraege.neu_starten(true)
	else:
		if auftraege.aktiv:auftraege.gescheitert_still();auftraege.vorbereiten()
		Zeit.vorstellen(2.0);var p:=Vector3(-128.5,0,188.0);p.y=welt.boden_y(p.x,p.z)+.1;spieler.aufstehen(p,-1.57);leute.alle_weg();verkehr.neu_ordnen();laeuft=true;await hud.blende(0.0,1.0);hud.hinweis("Hauke hat dich zum Bootshaus gebracht. Ruh dich aus.",4.0)
func _process(dt:float)->void:
	if _frisch:_frisch=false
	elif _zl>0.0 or _an>0.0:
		var echt:=dt/maxf(Engine.time_scale,.05);_zl=maxf(0.0,_zl-echt);_an=maxf(0.0,_an-echt);_tempo()
	if laeuft and spieler and not get_tree().paused:stand.zeit=float(stand.zeit)+dt
func _physics_process(dt:float)->void:
	if laeuft and spieler and not get_tree().paused:_fahndung_takt(dt)
func _input(e:InputEvent)->void:
	if menue==null or hud==null:return
	if laeuft and not menue.offen:
		if e.is_action_pressed("pause") and not in_gespraech:menue.pause();get_viewport().set_input_as_handled()
		elif e.is_action_pressed("karte") and not in_gespraech:menue.karte_zeigen();get_viewport().set_input_as_handled()
		elif e.is_action_pressed("inventar") and not in_gespraech:menue.rucksack();get_viewport().set_input_as_handled()
func _notification(w:int)->void:
	if w==NOTIFICATION_WM_WINDOW_FOCUS_OUT and laeuft and menue and not menue.offen and OS.has_feature("template"):menue.pause()
