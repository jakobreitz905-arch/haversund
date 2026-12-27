class_name Auftraege extends Node3D
## Rahmen fuer die Geschichte: Gespraeche, Ziele, Zwischenstaende, Neustart. Die acht Auftraege selbst stehen in geschichte.gd
const ICH:="Mika"
const LISTE:=["Heimkehr","Der Kompass","Der Mann mit der Weste","Nachtschicht","Kaikampf","Heiße Fracht","Leuchtfeuer","Sturmnacht"]
const LOHN:=[10,40,50,60,60,80,80,250]
const MODELL:={"Hauke Tamms":"Gardener_Male_01","Birte Lönn":"Female_Adult_09","Inken Sörgel":"Female_Adult_14","Eckhard Rolvering":"Male_Adult_03","Dierk Stang":"Business_Male_04","Wachführer Janssen":"Police_Male_03","Wachtmeisterin Tietje":"Police_Female_02","Kapitän Bohlen":"Pilot_Male_03","Frauke":"Female_Adult_13","Jonte":"Male_Adult_05","Dieb":"Male_Adult_11"}
signal takt
var aktiv:=false;var nr:=-1;var aktiv_wieder:=-1;var cp:=0;var _tok:=0;var cpd:={};var _dt:=.016
var dinge:Array=[];var punkte:Array=[];var rest:Array=[];var rollen:={};var offen:Array=[];var zu:Array=[];var bahn_zu:=false
var _fehl:={} # Fehlversuche je Auftrag
var _wartet:="";var _wartet_l:Passant;var g:Geschichte;var ueberspringen:=false
var titel_akt:="";var neben_akt:Dictionary={};var rad_zu:=false
func _ready()->void:g=Geschichte.new();g.a=self
func _physics_process(dt:float)->void:
	_dt=dt;takt.emit()
	if Engine.get_physics_frames()%30==0 and rest.size()>0 and Spiel.spieler:
		for i in range(rest.size()-1,-1,-1):
			var x=rest[i];if not is_instance_valid(x):rest.remove_at(i);continue
			if x is Node3D and x.global_position.distance_to(Spiel.spieler.global_position)>42.0:_frei(x);rest.remove_at(i)
func _frei(x:Variant)->void:
	if not is_instance_valid(x):return
	if x is Passant:Spiel.leute.leute.erase(x)
	if x is Fahrzeug:
		Spiel.verkehr.autos.erase(x);if x.fahrer is Spieler:x.fahrer.aussteigen(true)
	x.queue_free()
# ---- Ablauf --------------------------------------------------------------
func starte(i:int,ab:=0)->void:
	_tok+=1;aktiv=true;nr=i;titel_akt=LISTE[i];neben_akt={};aktiv_wieder=i;cp=ab;Spiel.fahndung_aus=false;var t:=_tok;Spiel.hud.auftrag(LISTE[i],"")
	if ab==0 and cpd.get("nr",-1)!=i:cpd={"nr":i,"ort":Spiel.spieler.global_position,"blick":Spiel.spieler.rotation.y,"stunde":Zeit.stunde}
	var gut:bool=await g.lauf(i,ab)
	if t!=_tok or not gut:return
	_fertig(i)
func _fertig(i:int)->void:
	_tok+=1;aktiv=false;aktiv_wieder=-1;cpd={};Spiel.stand.auftrag=i+1;Spiel.spieler.geld+=LOHN[i];_aufraeumen(false);Spiel.hud.titel("Auftrag abgeschlossen",LISTE[i]+"   +%d Taler"%LOHN[i],4.5);Ton.spiele("erfolg",-3.0);Ton.musik("");Spiel.fahndung_setzen(0);Spiel.geheim.aufbauen();Spiel.speichern(false)
	if i==7:Spiel.stand.fertig=true;Spiel.speichern(false)
	vorbereiten()
## Ein Anliegen aus der Stadt (neben.gd): keine Zwischenstaende, beim Scheitern einfach noch einmal fragen
func starte_neben(q:Dictionary,wer:Passant)->void:
	start_weg();_tok+=1;aktiv=true;nr=-1;aktiv_wieder=-1;cp=0;cpd={};neben_akt=q;titel_akt=q.name;Spiel.fahndung_aus=false;Spiel.hud.ziele=[];Spiel.hud.auftrag("","");var t:=_tok
	rollen[q.wer]=wer;dinge.append(wer);wer.t=Passant.T.ROLLE;_vorher={"folgen":(Spiel.stand.folgen as Dictionary).duplicate(true),"geld":Spiel.spieler.geld} if q.get("haupt",false) else {};var e:int=await Spiel.neben.lauf(q,wer)
	if t!=_tok:return
	neben_ende(e>=1,e==2)
## anders: das Kapitel ist zu Ende, aber es ist nicht gut ausgegangen. Die Geschichte geht trotzdem weiter
func neben_ende(gut:bool,anders:=false)->void:
	if gut:_vorher={}
	else:   # auch mitten in Gespraech oder Zeitsprung abbrechbar
		_zurueck();if Spiel.in_gespraech:_gespraech_ende()
		Spiel.hud.wahl_={};Spiel.hud.zettel_={};Spiel.hud.tafel("");Spiel.hud.blende(0.0,.5)
		if Spiel.spieler.z==Spieler.Z.FEST:Spiel.spieler.fest(false)
	var q:=neben_akt;_tok+=1;aktiv=false;neben_akt={};aktiv_wieder=-1;_aufraeumen(false);var s:=Spiel.spieler
	if gut:
		var erst:bool=Spiel.neben.stand(q.id)<2;Spiel.neben.setze_stand(q.id,2);var l:int=int(q.lohn) if erst else int(q.get("lohn2",0));s.geld+=l;Ton.spiele("erfolg",-3.0);Spiel.hud.titel(q.name,("Es kam anders" if anders else ("Kapitel abgeschlossen" if q.get("haupt",false) else "Nebenauftrag erledigt"))+("   +%d Taler"%l if l>0 else ""),4.0)
		if erst:
			Spiel.ansehen(int(q.get("ruhm",3)));if q.has("meldung"):Spiel.meldung(q.meldung)
	Ton.musik("");Spiel.speichern(false);vorbereiten()
## Ein abgebrochenes Kapitel hat nie stattgefunden: Entscheidungen und Vorschuss gelten erst am Ende
var _vorher:={}
## Einkauf mitten im Kapitel: Die Ware bleibt auch nach einem Abbruch, also bleibt auch das Geld weg
func bezahlt(p:int)->void:
	if not _vorher.is_empty():_vorher.geld=maxi(0,int(_vorher.geld)-p)
func _zurueck()->void:
	if _vorher.is_empty():return
	Spiel.stand.folgen=_vorher.folgen;Spiel.spieler.geld=int(_vorher.geld);_vorher={}
func gescheitert_still()->void:
	if not neben_akt.is_empty():_zurueck();Ton.musik("");_tok+=1;aktiv=false;neben_akt={};aktiv_wieder=-1;_aufraeumen(false);if Spiel.in_gespraech:_gespraech_ende()
	if not aktiv:return
	_tok+=1;aktiv=false;aktiv_wieder=nr;_aufraeumen(true);if Spiel.in_gespraech:_gespraech_ende()
func scheitere(grund:String)->void:
	if not neben_akt.is_empty():gescheitert_still();Spiel.hud.titel("Nicht geschafft",grund+" Du kannst es jederzeit noch einmal versuchen.",4.0);Ton.spiele("scheitern",-4.0);Ton.musik("");vorbereiten();return
	gescheitert_still();Spiel.hud.titel("Nicht geschafft",grund,3.2);Ton.spiele("scheitern",-4.0);Spiel.laeuft=false;await get_tree().create_timer(2.4).timeout;await Spiel.hud.blende(1.0,.6);Spiel.laeuft=true;await neu_starten()
func neu_starten(_nach_ko:=false)->void:
	var i:=aktiv_wieder if aktiv_wieder>=0 else nr;if i<0:return
	if Spiel.hud._schwarz.color.a<.9:await Spiel.hud.blende(1.0,.5)
	_tok+=1;_aufraeumen(true);Spiel.fahndung_leeren();var s:=Spiel.spieler;Spiel.leute.alle_weg();Spiel.verkehr.neu_ordnen();var c:=cpd
	if c.is_empty():c={"ort":s.letzter_boden,"blick":s.rotation.y,"stunde":Zeit.stunde}
	Zeit.setze(float(c.stunde));s.aufstehen((c.ort as Vector3)+Vector3.UP*.06,c.blick)
	if c.has("magazin"):s.magazin=maxi(int(c.magazin),6);s.munition=maxi(int(c.munition),24 if i>=6 else 0);s.rucksack.ergaenze(c.rucksack);s.kaffee=maxi(s.kaffee,1)
	Spiel.laeuft=true;starte(i,cp);if not Spiel.in_gespraech:Spiel.hud.blende(0.0,.8)
	_fehl[i]=int(_fehl.get(i,0))+1
	if _fehl[i]==2 and Einstellungen.schwer>0:Spiel.hud.hinweis("Zu knifflig? Im Pausenmenü unter Einstellungen gibt es die Schwierigkeit „Leicht“.",8.0)
func abbruch()->void:
	_vorher={};_tok+=1;aktiv=false;neben_akt={};aktiv_wieder=-1;cpd={};_aufraeumen(true);start_weg();if Spiel.in_gespraech:_gespraech_ende()
	if Spiel.spieler.z==Spieler.Z.FEST:Spiel.spieler.fest(false)
	Spiel.hud.wahl_={};Spiel.hud.zettel_={};Spiel.hud.tafel("")
	offen.clear();zu.clear()
## Zwischenstand: hier geht es nach einem Fehlschlag weiter
func sicher(n:int,ort:=Vector3.INF,blick:=99.0)->void:
	var s:=Spiel.spieler;cp=n;cpd={"nr":nr,"ort":ort if ort!=Vector3.INF else (s.global_position if s.z!=Spieler.Z.AUTO else s.letzter_boden),"blick":blick if blick<90.0 else s.rotation.y,"stunde":Zeit.stunde,"magazin":s.magazin,"munition":s.munition,"rucksack":s.rucksack.daten()}
func _aufraeumen(sofort:bool)->void:
	for p in punkte:Spiel.punkt_weg(p)
	punkte.clear();rollen.clear();_wartet=""
	if sofort:
		for x in dinge:_frei(x)
		for x in rest:_frei(x)
		rest.clear()
	else:rest.append_array(dinge)
	dinge.clear();var h:=Spiel.hud;h.ziele=[];h.auftrag("","");h.messer=[];h.zeit_bis=-1.0;h.fortschritt_=-1.0;h.still();Spiel.auto_gesperrt=false;Zeit.laeuft=true;offen.clear();zu.clear();bahn_zu=false;rad_zu=false
	Spiel.leute.immer.clear();Spiel.leute.gesperrt.clear();Spiel.leute.sperren_auf();Spiel.fahndung_aus=false;Zeit.sturm=0.0;_balken(0.0)
# ---- Startpunkt des naechsten Auftrags -------------------------------------
var _sp:Array=[]
func start_weg()->void:
	for p in _sp:Spiel.punkt_weg(p)
	_sp.clear()
func vorbereiten()->void:
	start_weg();var i:=int(Spiel.stand.auftrag);if aktiv:return
	Spiel.hud.ziele=[];Spiel.hud.auftrag("","")
	if i>=LISTE.size():g.nachher();return
	if i==0:starte.call_deferred(0);return
	var d:Dictionary=g.start(i);var ziel:Variant=d.get("node",d.get("ort"));Spiel.hud.auftrag("Nächster Auftrag",d.text);Spiel.hud.ziele=[{"ort":d.ort,"farbe":Hud.GOLD,"text":LISTE[i],"hoch":2.2}]
	if d.has("raum"):_wartet="start:"+String(d.raum);return
	_sp.append(Spiel.punkt(ziel,d.knopf,func():start_weg();starte(i),2.2,Callable(),1.5));_sp[-1]["blick"]=true
## Personal hinter einem Tresen wurde angesprochen
func personal(l:Passant)->bool:
	var r:String=l.get_meta("raum","");if r=="":return false
	if _wartet==r:_wartet="";_wartet_l=l;return true
	if _wartet=="start:"+r:_wartet="";start_weg();starte(int(Spiel.stand.auftrag));_wartet_l=l;return true
	Spiel.geheim.laden(l,r);return true
# ---- Figuren und Dinge -----------------------------------------------------
func person(n:String,ort:Vector3,blick:float,anim:="stehen1",innen:=false)->Passant:
	var a:Passant=rollen[n] if rollen.has(n) and is_instance_valid(rollen[n]) else null
	if a==null:
		for x in rest:if is_instance_valid(x) and x is Passant and x.name_anzeige==n:a=x;rest.erase(x);break
	Spiel.leute.sperre(n)
	if a==null:
		a=Passant.neu(_modell(n) if _modell(n)!="" else "Male_Adult_08");Spiel.leute.add_child(a);Spiel.leute.leute.append(a);a.rolle="rolle";a.name_anzeige=n;a.fig.ergraue(n);a.unverletzlich=true;a.ansprechbar=false;a.setze(ort,blick);a.fest_y=ort.y if innen else -999.0;a.fig.spiele(anim,0.0,1.0,randf())
	elif a.global_position.distance_to(ort)>9.0:a.setze(ort,blick);a.fest_y=ort.y if innen else -999.0;a.fig.spiele(anim,.2)
	a.t=Passant.T.ROLLE;a.ruhe=anim;a.pfad=[];rollen[n]=a;if not a in dinge:dinge.append(a)
	return a
func gegner(modell:String,x:float,z:float,blick:float,art:="schlaeger",leben:=75.0,streife:=[])->Gegner:
	var e:=Gegner.neu(modell,art,leben);Spiel.welt.add_child(e);e.setze(Spiel.boden(x,z)+Vector3.UP*.05,blick)
	for p in streife:e.streife.append(Spiel.boden(p[0],p[1]))
	dinge.append(e);return e
func ding(vorlage:String,ort:Vector3,dreh:=0.0,fest:=Vector3.ZERO)->Node3D:
	var m:=MeshInstance3D.new();m.mesh=load("res://stadt/vorlagen/%s.res"%vorlage);m.visibility_range_end=160.0;Spiel.welt.add_child(m);m.global_position=ort;m.rotation.y=dreh;dinge.append(m)
	if fest!=Vector3.ZERO:var b:=StaticBody3D.new();b.collision_layer=1;b.collision_mask=0;var c:=CollisionShape3D.new();var s:=BoxShape3D.new();s.size=fest;c.shape=s;c.position.y=fest.y*.5;b.add_child(c);m.add_child(b)
	return m
func auto(art:String,ort:Vector3,dreh:float,farbe:=-1)->Fahrzeug:
	var f:=Fahrzeug.neu(art,farbe);Spiel.verkehr.add_child(f);Spiel.verkehr.autos.append(f);f.global_transform=Transform3D(Basis(Vector3.UP,dreh),ort+Vector3.UP*.15);f.reset_physics_interpolation();f.set_meta("fest",true);f.set_meta("auftrag",true);f.gestohlen=true;dinge.append(f);return f
# ---- Zeit ------------------------------------------------------------------
func warte(z:float)->bool:
	var k:=_tok;var t:=0.0
	while t<z:
		await takt;t+=_dt
		if k!=_tok:return false
	return true
func spaeter(z:float,f:Callable)->void:
	var k:=_tok;if await warte(z) and k==_tok:f.call()
func zeitsprung(h:float,text:String,ort:=Vector3.INF,blick:=0.0)->bool:
	var k:=_tok;var s:=Spiel.spieler;s.fest(true);if Spiel.hud._schwarz.color.a<.9:await Spiel.hud.blende(1.0,.8)
	if k!=_tok:return false
	if h<Zeit.stunde-.01:Zeit.tag+=1
	Zeit.setze(h);Spiel.hud.tafel(text);Spiel.leute.alle_weg();Spiel.verkehr.neu_ordnen();s.fest(false);if ort!=Vector3.INF:s.versetze(ort+Vector3.UP*.06,blick)
	s.fest(true);if not await warte(2.0):return false
	Spiel.hud.tafel("");await Spiel.hud.blende(0.0,.9)
	if k!=_tok:return false
	s.fest(false);return true
# ---- Gespraeche ------------------------------------------------------------
func _balken(z:float)->void:var t:=create_tween();t.tween_property(Spiel.hud,"leiste",z,.35)
func _kopf(n:Node3D)->Vector3:
	var f:Figur=n.fig;var i:=f.koerper.ih;if i<0:return n.global_position+Vector3.UP*1.62
	return f.sk.global_transform*f.sk.get_bone_global_pose(i).origin+Vector3.UP*.05
var _seite:=1.0;var _art:=0;var _film:OmniLight3D
func _einstellung(x:Node3D,y:Node3D,art:int)->void:
	var ka:=_kopf(x);var kb:=_kopf(y);var d:=ka-kb;d.y=0;var l:=maxf(d.length(),.1);var r:=d/l;var kam:=Spiel.kamera;var p:=Vector3.ZERO;var z:=Vector3.ZERO;var f:=36.0;var se:=_seite*(1.0 if x!=Spiel.spieler else -1.0)
	for v in 3:
		var q:=r.cross(Vector3.UP)*se
		match art:
			0:p=kb-r*.72+q*.46+Vector3.UP*.07;z=ka-Vector3.UP*.07-q*.10;f=clampf(rad_to_deg(2.0*atan(.46/(l+.72))),22.0,44.0)
			1:p=ka-r*1.15+q*.52+Vector3.UP*.02;z=ka-Vector3.UP*.06;f=31.0
			_:var m:=(ka+kb)*.5;p=m+q*(l*.85+1.35)+Vector3.UP*.12-r*.35;z=m-Vector3.UP*.22;f=42.0
		var aus:Array[RID]=[];var e:=kam._kugel(z,p,.12,aus)
		if e>.93:break
		if v==0:se=-se
		elif v==1:art=1;se=-se
		else:p=z+(p-z)*maxf(e-.04,.35)
	kam.zeige(p,z,f)
	# Filmlicht: nachts und im Schatten ein weiches Licht von der Kameraseite, damit man die Gesichter sieht
	var dunkel:=0.0
	if Spiel.welt.raum_bei(x.global_position).is_empty():
		dunkel=smoothstep(8.0,17.0,Zeit.belichtung);var so:=Zeit.sonne_ri
		if dunkel<.6:
			var im_licht:=so.y>.02 and get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(ka,ka+so*150.0,1)).is_empty()
			var von_vorn:=clampf((p-ka).normalized().dot(so)*1.6+.35,0.0,1.0) if im_licht else 0.0;dunkel=maxf(dunkel,.62*(1.0-von_vorn))
	if _film==null:_film=OmniLight3D.new();_film.light_cull_mask=2;_film.shadow_enabled=false;_film.light_color=Color(1,.88,.74);_film.light_specular=.35;add_child(_film)
	_film.visible=dunkel>.02
	if _film.visible:
		var zk:=p-ka;zk.y=0;zk=zk.normalized();var qs:=zk.cross(Vector3.UP)
		_film.omni_range=6.0 if art==2 else 4.0;_film.global_position=(ka+kb)*.5+zk*1.5+Vector3.UP*.75 if art==2 else ka+zk*1.15+qs*.75*signf(qs.dot(kb-ka)+.001)+Vector3.UP*.42
		_film.light_energy=dunkel*(.75 if art==2 else .62)*Zeit.vor/maxf(Zeit.belichtung*Zeit.anpassung,1.0)
func _knoten(n:String,partner:Node3D)->Node3D:
	if n==ICH:return Spiel.spieler
	if rollen.has(n) and is_instance_valid(rollen[n]):return rollen[n]
	return partner
## Abstand von p zur naechsten anderen Figur des Auftrags
func _abstand_andere(p:Vector3,ausser:Node3D)->float:
	var o:=99.0
	for x in rollen.values():
		if is_instance_valid(x) and x!=ausser and x is Node3D and x.is_inside_tree():o=minf(o,Vector2(x.global_position.x-p.x,x.global_position.z-p.z).length())
	return o
## Platz 1,5 m vor dem Gespraechspartner: moeglichst in der bisherigen Richtung, aber nicht in einer dritten Figur und nicht im Gebuesch
func _standort(partner:Node3D,ri:Vector3)->Vector3:
	var o:=partner.global_position;var best:=o+ri*1.5;var bw:=-99.0
	for g:float in [0.0,25.0,-25.0,50.0,-50.0,75.0,-75.0,100.0,-100.0,130.0,-130.0]:
		var p:=o+ri.rotated(Vector3.UP,deg_to_rad(g))*1.5;var ab:=0.0
		if Navi.aktuell:var q:=Navi.aktuell.punkt(p);ab=Vector2(q.x-p.x,q.z-p.z).length()
		var w:=minf(_abstand_andere(p,partner),1.3)*2.0-minf(ab,1.0)*2.5-absf(g)*.006
		if w>bw+.001:bw=w;best=p
	return best
## z: Liste aus [Name, Text]; die Kamera wechselt zwischen den Sprechenden
func gespraech(partner:Node3D,z:Array)->bool:
	_rede_nr+=1;var k:=_tok;var s:=Spiel.spieler;var h:=Spiel.hud;Spiel.in_gespraech=true;Eingabe.gesperrt=true;h.angebot({});h.hinw.clear();s.fest(true);s.fig.brich_ab();Zeit.laeuft=false;_balken(1.0);_seite=1.0 if randf()<.5 else -1.0
	if partner:
		var d:=s.global_position-partner.global_position;d.y=0;var l:=d.length()
		if (l<1.15 or l>2.5 or _abstand_andere(s.global_position,partner)<.85) and Spiel.welt.raum_bei(partner.global_position).is_empty():
			if l>3.6 and s.z in [Spieler.Z.FREI,Spieler.Z.FEST] and Navi.aktuell:# Filmschnitt: das letzte Stueck Weg entfaellt, sonst redet man ueber zehn Meter miteinander
				var w:PackedVector3Array=Navi.aktuell.weg(s.global_position,partner.global_position);var r:=2.3;var i2:=w.size()-1
				if w.size()>1 and w[i2].distance_to(partner.global_position)<1.6:
					while i2>0 and w[i2].distance_to(w[i2-1])<r:r-=w[i2].distance_to(w[i2-1]);i2-=1
					if i2>0:
						var q:Vector3=w[i2].move_toward(w[i2-1],r);s.global_position=q+Vector3.UP*.06;s.velocity=Vector3.ZERO;s.letzter_boden=q;s.schau(partner.global_position);s.rotation.y=s.ziel_blick;s.reset_physics_interpolation()
						d=s.global_position-partner.global_position;d.y=0
			s.gehe_zu(_standort(partner,d.normalized()),1.6)
		if partner is Passant:partner.schau(s.global_position);partner.fig.spiele("stehen1" if partner.ruhe in ["arbeiten","tippen","telefon","anlehnen"] else partner.ruhe,.4)
		s.schau(partner.global_position);partner.fig.koerper.blick_ziel=s.kopf()
	var letzter:Node3D=partner;var i:=0;ueberspringen=false
	for x in z:
		var n:String=x[0];var t:String=x[1];var a:Node3D=_knoten(n,partner);var b:Node3D=(letzter if letzter!=null and letzter!=s else partner) if a==s else s
		if x.size()>2:b=_knoten(x[2],partner)
		if a is Passant:letzter=a
		if a and b and a!=b:
			if a is Mensch:a.schau(b.global_position)
			elif a is Passant and i==0 or x.size()>2:a.schau(b.global_position)
			_einstellung(a,b,2 if i==0 else ([0,1,0,0,1][i%5]));a.fig.koerper.blick_ziel=_kopf(b);b.fig.koerper.blick_ziel=_kopf(a)
		h.sage(n,t,0.0,true);var rede_s:=Ton.rede(a,t,-8.0,true,n,_modell(n))
		if a:
			a.fig.koerper.spricht=true;var ge:=_geste(t,i);if b and b!=a:_hoert_zu(b,t)
			if a is Passant and not String(a.ruhe).begins_with("sitz") and a.ruhe!="tisch1" and a.ruhe!="hocken":a.fig.spiele(ge,.45)
			elif a is Mensch and a.fig.baum:a.fig.tu(ge,1.0,false,0.0,.5)
		var u:=0.0;var weiter:=false
		while not weiter:
			await takt
			if k!=_tok:return false
			u+=_dt
			if a and is_instance_valid(a) and u>rede_s:a.fig.koerper.spricht=false
			if u>.22 and Input.is_action_just_pressed("weiter"):weiter=true
			elif u>.3 and Input.is_action_just_pressed("abbruch") and not Input.is_action_just_pressed("weiter"):ueberspringen=true;weiter=true
			elif u>t.length()*.072+2.8:weiter=true
		if a and is_instance_valid(a):
			a.fig.koerper.spricht=false
			if a is Passant and not String(a.ruhe).begins_with("sitz"):a.fig.spiele(a.ruhe,.5)
			elif a is Mensch and a.fig.baum:a.fig.brich_ab()
		i+=1
		if ueberspringen:break
	_gespraech_ende();return true
## Koerpersprache aus dem Satz: Ausrufe gestikulieren, Trauriges sinkt, kurze Antworten nicken oder schuetteln den Kopf
static func _geste(t:String,i:int)->String:
	var k:=t.to_lower();var kurz:=t.length()<34
	if kurz and (k.begins_with("nein") or k.begins_with("nö")):return "nein"
	if kurz and (k.begins_with("ja") or k.begins_with("doch") or k.begins_with("abgemacht") or k.begins_with("gut")):return "ja"
	if t.count("!")>=2:return "reden_wut" if ("schläg" in k or "dieb" in k or "raus" in k or "halt" in k or "wut" in k) else "reden_eifrig"
	for x in ["tut mir leid","tot","unglück","verlor","schuld","allein","traurig","nicht mehr","vermiss"]:if x in k:return "reden_traurig"
	if "!" in t:return "reden_eifrig"
	if t.begins_with("…") or "weiß es nicht" in k or "weiß ich nicht" in k:return "schulter"
	return ["reden1","reden2","reden3","reden4"][(i+t.length())%4]
## Wer zuhoert, tut auch etwas: nickt bei langen Saetzen, neigt sich bei Fragen vor
func _hoert_zu(b:Node3D,t:String)->void:
	if not (b is Passant) or String((b as Passant).ruhe).begins_with("sitz") or (b as Passant).ruhe in ["hocken","tisch1","nervoes"]:return
	b.fig.spiele("hoeren2" if t.length()>70 or "?" in t else "hoeren1",.6)
func _modell(n:String)->String:return MODELL.get(n,Nebenakte.MODELL.get(n,Kapitel.MODELL_H.get(n,Zwischenspiel.MODELL_Z.get(n,KaltesWasser.MODELL_K.get(n,"")))))
func _gespraech_ende()->void:
	Ton.schweig()
	if _film:_film.visible=false
	Spiel.in_gespraech=false;Eingabe.gesperrt=false;Spiel.hud.still();_balken(0.0);Zeit.laeuft=true;var s:=Spiel.spieler;s.fest(false);s.fig.koerper.spricht=false
	if Spiel.kamera.modus==Kamera.M.REGIE:Spiel.kamera.gier=s.ziel_blick;Spiel.kamera.neig=-.08;Spiel.kamera.frei()
## Untertitel ohne Kamerawechsel (Selbstgespraech, Funk, Belauschtes). Beginnt ein Gespraech, bricht der Rest ab, sonst ueberschreiben sich die Zeilen
var _rede_nr:=0
func rede(z:Array)->bool:
	_rede_nr+=1;var nr:=_rede_nr
	for x in z:
		if nr!=_rede_nr:return true
		var t:String=x[1];var d:=1.6+t.length()*.062;Spiel.hud.sage(x[0],t,d);var a:=_knoten(x[0],null);var rede_s:=Ton.rede(a,t,-10.0,true,x[0],_modell(x[0]))
		if a:a.fig.koerper.spricht=true;get_tree().create_timer(rede_s,false).timeout.connect(Spiel.mund_zu.bind(a.fig.koerper.get_instance_id()))
		if not await warte(d+.15):return false
	return true
## Auswahl; liefert die Nummer der Antwort
func wahl(titel:String,l:Array)->int:
	_rede_nr+=1;var s:=Spiel.spieler;var h:=Spiel.hud;Spiel.in_gespraech=true;Eingabe.gesperrt=true;s.fest(true);h.angebot({});h.wahl_={"t":titel,"l":l,"i":0};var k:=_tok;var halt:=.2;var alt:=0;var sperre:=.2 # so lange zaehlt der Knopf, der die Auswahl geoeffnet hat, nicht als Antwort
	while true:
		await takt
		if k!=_tok:h.wahl_={};return -1
		halt-=_dt;sperre-=_dt;var r:=0
		if Input.is_action_pressed("ui_down") or Input.is_action_pressed("zurueck"):r=1
		elif Input.is_action_pressed("ui_up") or Input.is_action_pressed("vor"):r=-1
		if r!=0 and (r!=alt or halt<=0.0):h.wahl_.i=wrapi(h.wahl_.i+r,0,l.size());halt=.32 if r!=alt else .16;Ton.spiele("m_wahl",-10.0)
		alt=r
		if sperre<=0.0:
			if Input.is_action_just_pressed("weiter"):break
			if Input.is_action_just_pressed("abbruch") and not Input.is_action_just_pressed("weiter"):h.wahl_.i=l.size()-1;break
	var i:int=h.wahl_.i;h.wahl_={};Ton.spiele("m_ok",-8.0);Spiel.in_gespraech=false;Eingabe.gesperrt=false;s.fest(false);return i
## Schriftstueck in der Hand lesen
func zettel(titel:String,text:String)->bool:
	var k:=_tok;var s:=Spiel.spieler;Spiel.in_gespraech=true;Eingabe.gesperrt=true;s.fest(true);Spiel.hud.angebot({});Spiel.hud.zettel_={"t":titel,"x":text};Ton.spiele("papier",-4.0);var u:=0.0
	while true:
		await takt;u+=_dt
		if k!=_tok:Spiel.hud.zettel_={};return false
		if u>.5 and (Input.is_action_just_pressed("weiter") or Input.is_action_just_pressed("abbruch")):break
	Spiel.hud.zettel_={};Ton.spiele("papier",-6.0,1.15);Spiel.in_gespraech=false;Eingabe.gesperrt=false;s.fest(false);return true
# ---- Ziele -------------------------------------------------------------------
func _ort(o:Variant)->Vector3:return (o as Node3D).global_position if o is Node3D else o
func _ziel(text:String,o:Variant,opt:Dictionary)->void:
	Spiel.hud.auftrag(titel_akt,text);var z:={"farbe":opt.get("farbe",Hud.GOLD),"text":opt.get("name","")};if o is Node3D:z["node"]=o
	else:z["ort"]=o
	for x in opt:z[x]=opt[x]
	Spiel.hud.ziele=[z]
## Zu einem Ort gehen
func gehe(text:String,o:Variant,r:=2.5,opt:={})->bool:
	var k:=_tok;_ziel(text,o,opt);var s:=Spiel.spieler
	while true:
		await takt
		if k!=_tok:return false
		if o is Node3D and not is_instance_valid(o):return false
		var d:=s.global_position-_ort(o);if Vector2(d.x,d.z).length()<r and absf(d.y)<float(opt.get("dy",3.0)) and not (opt.get("zu_fuss",false) and s.z==Spieler.Z.AUTO) and s.z!=Spieler.Z.LUFT:break
		if opt.has("je") and not (opt.je as Callable).call():return false
	Spiel.hud.ziele=[];return true
## Etwas benutzen oder nehmen
func nimm(text:String,o:Variant,knopf:String,r:=1.8,opt:={})->bool:
	var k:=_tok;_ziel(text,o,opt);var da:=[false];var p:=Spiel.punkt(o,knopf,func():da[0]=true,r,Callable(),2.5);p["blick"]=opt.get("blick",false);p["wasser"]=opt.get("wasser",false);punkte.append(p)
	while not da[0]:
		await takt
		if k!=_tok:return false
		if opt.has("je") and not (opt.je as Callable).call():return false
	Spiel.punkt_weg(p);punkte.erase(p);Spiel.hud.ziele=[];return true
func sprich(text:String,p:Passant,z:Array)->bool:
	if not await nimm(text,p,"Ansprechen: "+p.name_anzeige,2.3,{"blick":true}):return false
	return await gespraech(p,z)
func tresen(text:String,raum:String)->Passant:
	var k:=_tok;if not raum in Spiel.leute.immer:Spiel.leute.immer.append(raum)
	if not raum in offen:offen.append(raum)
	var o:Vector3=Spiel.ort(raum,"theke");_ziel(text,o,{});_wartet=raum;_wartet_l=null
	while _wartet_l==null:
		await takt
		if k!=_tok:return null
	Spiel.hud.ziele=[];return _wartet_l
func besiege(text:String,l:Array,opt:={})->bool:
	var k:=_tok
	while true:
		var n:=0;var z:=[]
		for e in l:if is_instance_valid(e) and not e.ko:n+=1;z.append({"node":e,"farbe":Hud.ROT,"nah":4.0})
		if n==0:break
		Spiel.hud.auftrag(titel_akt,text+("" if l.size()==1 else "  (%d übrig)"%n));Spiel.hud.ziele=z
		for i in 8:
			await takt
			if k!=_tok:return false
		if opt.has("je") and not (opt.je as Callable).call():return false
	Spiel.hud.ziele=[];return true
