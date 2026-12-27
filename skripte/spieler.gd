class_name Spieler extends Mensch
## Die Spielfigur: Laufen, Springen, Klettern, Schwimmen, Deckung, Kampf, Fahrzeuge
enum Z {FREI,LUFT,KLETTERN,DECKUNG,SCHWIMMEN,AUTO,FEST,KO,ROLLE,RAD,EINSTIEG}
var z:=Z.FREI
var kamera:Kamera
var rennt:=false;var zielt:=false;var auto:Fahrzeug
var _v:=Vector3.ZERO;var _luft:=0.0;var _fall_v:=0.0;var _koyote:=0.0;var _duck_toggle:=false
var _kl:={};var _deck:={};var _deck_weg:=0.0;var _rolle_t:=0.0;var _rolle_ri:=Vector3.ZERO;var unverwundbar:=0.0
const SCHLAG_PUFFER:=.25;var _schlag_wunsch:=0.0;var _kombi:=0;var _kombi_t:=0.0;var _ziel_menge:=0.0;var ziel_punkt:=Vector3.ZERO;var ziel_objekt:Object=null;var streuung:=.02
var besitz:Array[String]=["faust"];var geld:=40;var hat_pistole:=false
var rucksack:=Rucksack.new()
# ---- Koennen, Weste, Waffenbestand ---------------------------------------
var koennen:=Faehigkeiten.new()
var ruestung:=0.0                                    # Punkte der Schutzweste, 0..100
var geladen:={"revolver":6,"flinte":2,"leuchtpistole":1}  # Magazin je Waffe (Pistole: magazin)
var patronen:={"schrot":0,"leucht":0}                # Vorrat je Sorte (Kugeln: munition)
var teile:={}                                        # Umbauten je Waffe: {"pistole":["magazin","lauf","griff"]}
var schuss_zuletzt:="pistole"
const TEILE:={"magazin":{"name":"Größeres Magazin","info":"Die Hälfte mehr Schuss, mindestens einer.","preis":60},"lauf":{"name":"Längerer Lauf","info":"20 Prozent mehr Schaden.","preis":90},"griff":{"name":"Griffstück","info":"Ein Drittel weniger Streuung und Rückstoß.","preis":70}}
func hat_teil(w:String,t:String)->bool:return t in (teile.get(w,[]) as Array)
func mag()->int:return magazin if waffe=="pistole" else int(geladen.get(waffe,0))
func mag_setze(n:int)->void:
	if waffe=="pistole":magazin=n
	else:geladen[waffe]=n
func mag_max_von(w:String)->int:var n:=int(WAFFEN[w].get("magazin",0));return n+maxi(1,int(n*.5)) if n>0 and hat_teil(w,"magazin") else n
func mag_max()->int:return mag_max_von(waffe)
func vorrat_von(w:String)->int:var m:=String(WAFFEN[w].get("mun","kugel"));return munition if m=="kugel" else int(patronen.get(m,0))
func vorrat()->int:return vorrat_von(waffe)
func vorrat_setze(n:int)->void:
	var m:=String(WAFFEN[waffe].get("mun","kugel"));if m=="kugel":munition=n
	else:patronen[m]=n
func patronen_dazu(m:String,n:int)->void:
	if m=="kugel":munition=maxi(munition,mini(munition+n,240))
	else:patronen[m]=mini(int(patronen.get(m,0))+n,80)
func vorrat_voll(m:String)->bool:return munition>=240 if m=="kugel" else int(patronen.get(m,0))>=80
func ladezeit()->float:return koennen.ladezeit()
func waffen_schaden()->float:return super.waffen_schaden()*(1.2 if hat_teil(waffe,"lauf") else 1.0)
func ruhe_hand()->float:return koennen.streuung()*(.67 if hat_teil(waffe,"griff") else 1.0)
## Erste Schusswaffe fuer das Zielen aus dem Auto: die zuletzt benutzte, sonst irgendeine
func schusswaffe_dabei()->String:
	if schuss_zuletzt in besitz:return schuss_zuletzt
	for w in besitz:if WAFFEN[w].has("magazin"):return w
	return ""
func waffe_nehmen(n:String)->void:
	super.waffe_nehmen(n);if WAFFEN[n].has("magazin"):schuss_zuletzt=n
## Uebung macht besser: Stufenaufstieg wird kurz gezeigt
func uebe(id:String,menge:float)->void:
	if not koennen.gib(id,menge):return
	Ton.spiele("fund",-7.0);Spiel.hud.hinweis("%s: Stufe %d"%[Faehigkeiten.ART[id].name,koennen.stufe(id)],4.0)
	if koennen.summe()%3==0:Spiel.hud.hinweis("Neuer Talentpunkt. Pausenmenü > Rucksack > Fähigkeiten",5.0)
func leben_max_neu()->void:leben_max=koennen.leben_max();leben=minf(leben,leben_max)
func aussehen_neu()->void:Kleidung.anwenden(fig,Spiel.stand.get("look",{}))
var kaffee:int: # Kurzform, liegt im Rucksack
	get:return rucksack.zahl("kaffee")
	set(v):rucksack.setze("kaffee",v)
var _heil:=0.0;var _ruhe_t:=0.0;var _unten:=0.0;var _interakt_t:=0.0;var naechstes:Dictionary={}
var folge_ziel:=Vector3.INF;var folge_tempo:=1.5;var folge_fertig:=true
var _sauf:=0.0;var letzter_boden:=Vector3.ZERO;var _boden_t:=0.0;var lampe:=false;var _lampe:SpotLight3D
signal gelandet(tempo:float)
var _abzug:=0.0 # merkt sich einen kurzen Druck auf den Abzug, bis die Waffe wieder bereit ist
func aufbauen(modell:String)->void:
	koerper_bauen(modell,2);add_to_group("spieler");dreh_tempo=11.0
	var b:=MeshInstance3D.new();b.mesh=load("res://stadt/vorlagen/rucksack.res");b.name="Rucksack";_rucksack_an()
	_lampe=SpotLight3D.new();_lampe.spot_range=22.0;_lampe.spot_angle=26.0;_lampe.light_energy=.05;_lampe.light_color=Color(1,.93,.8);_lampe.visible=false;_lampe.position=Vector3(.12,1.35,-.25);_lampe.rotation.x=-.12;add_child(_lampe);b.free()
var _sack:MeshInstance3D
## Was die Figur sichtbar traegt (Rucksack, Waffe)
func traglast()->Array[GeometryInstance3D]:
	var o:Array[GeometryInstance3D]=[];for m in [_sack,_mesh]:if is_instance_valid(m):o.append(m)
	return o
func _rucksack_an()->void:
	var g:=fig.hand("","Bip01 Spine2");for c in g.get_children():c.free()
	var art:=int(Spiel.stand.get("look",{}).get("sack",0));if art<0:_sack=null;return
	var b:=MeshInstance3D.new();b.mesh=load("res://stadt/vorlagen/rucksack%s.res"%(str(art) if art>0 else ""));b.visibility_range_end=80.0;g.add_child(b);Uebergang.kamera_nah(b);_sack=b
	var i:=fig.sk.find_bone("Bip01 Spine2");var r:=fig.sk.get_bone_global_rest(i);b.transform=r.affine_inverse()*Transform3D(Basis(),Vector3(0,r.origin.y+.02,r.origin.z+(.115 if fig.frau else .135)))
func modell_wechseln(n:String)->void:figur_setzen(n);_rucksack_an();aussehen_neu()
func frei()->bool:return z in [Z.FREI,Z.LUFT,Z.DECKUNG,Z.SCHWIMMEN]
var _nass:=false   # im Wasser angehalten (Zettel lesen, waehlen): danach geht es dort weiter, auch unter Wasser
func _hand_los()->void:var k:=fig.koerper;k.hand_menge=0.0;k._hm=0.0;k._einzeln="";k.hand_bezug=null;k.anschlag=0.0
func fest(ja:bool)->void:
	if z==Z.EINSTIEG:_einstieg_ende(true);fig.zustand("",.2)
	if ja:
		if z==Z.SCHWIMMEN:_nass=true
		_hand_los()
		if z==Z.DECKUNG:_deck_ende()
		if z==Z.RAD:absitzen()
		if z!=Z.AUTO and z!=Z.KO:z=Z.FEST
		if z==Z.AUTO and zielt:waffe_nehmen("faust");fig.koerper.hand_zeigt=Vector3.ZERO
		zielt=false;_schlag_wunsch=0.0;kamera.zielen=false;velocity=Vector3(0,velocity.y,0)
	elif z==Z.FEST:z=Z.SCHWIMMEN if _nass else Z.FREI;_nass=false
	folge_ziel=Vector3.INF
## Fuer Zwischenszenen: zu einem Punkt gehen
func gehe_zu(p:Vector3,v:=1.5)->void:folge_ziel=p;folge_tempo=v;folge_fertig=false
func _richtung()->Vector3:
	var e:=Eingabe.lauf();if e.length()<.05:return Vector3.ZERO
	var g:=kamera.gier;return Basis(Vector3.UP,g)*Vector3(e.x,0,e.y)
func _physics_process(dt:float)->void:
	if z==Z.FEST and _nass:velocity=Vector3.ZERO;fig.zustand("schwimm_ruhe",.4);fig.fern=1.0;return
	if z!=Z.SCHWIMMEN:luft=_luft_max()
	if z!=Z.SCHWIMMEN and (taucht or _tauch_n!=0.0):_auftauchen();_tauch_n=0.0;fig.transform=Transform3D.IDENTITY
	fig.koerper.fuss_menge=0.0;fig.koerper.fuss_halt=0.0;fig.koerper.in_luft=false;fig.koerper.hocke=0.0
	if fig==null:return
	unverwundbar=maxf(0.0,unverwundbar-dt);_heil+=dt;_abzug-=dt;_schlag_wunsch-=dt;lade_takt(dt);schlag_takt(dt,2|4);_kombi_t-=dt
	if _kombi_t<=0.0:_kombi=0
	match z:
		Z.FREI,Z.LUFT:_frei(dt)
		Z.KLETTERN:_klettern(dt)
		Z.DECKUNG:_deckung(dt)
		Z.SCHWIMMEN:_schwimmen(dt)
		Z.ROLLE:_rollen(dt)
		Z.AUTO:_im_auto(dt)
		Z.EINSTIEG:_einstieg(dt)
		Z.FEST:_festgehalten(dt)
		Z.RAD:_radeln(dt)
	if z!=Z.KO and z!=Z.AUTO and z!=Z.EINSTIEG:
		_aufsammeln(dt)
		if _heil>7.0 and leben<leben_max*.5:leben=minf(leben_max*.5,leben+dt*4.0*koennen.erholung())
	if global_position.y<-30.0:zurueck_auf_boden()
	kamera.geduckt=geduckt>.5 or z==Z.KLETTERN;kamera.schnell=z in [Z.FREI,Z.RAD] and Vector2(velocity.x,velocity.z).length()>4.6;kamera.zielen=zielt
func zurueck_auf_boden()->void:global_position=letzter_boden+Vector3.UP*.4;velocity=Vector3.ZERO;reset_physics_interpolation()
# ---- Laufen --------------------------------------------------------------
func _frei(dt:float)->void:
	var ri:=_richtung();var st:=minf(ri.length(),1.0);var boden:=is_on_floor()
	if boden:_koyote=.12;_boden_t+=dt
	else:_koyote-=dt;_boden_t=0.0
	if boden and _boden_t>.5 and global_position.y>-.4:letzter_boden=global_position
	_zielen_pruefen(dt)
	# Ducken und Rennen
	if Eingabe.eben("ducken"):_duck_toggle=not _duck_toggle
	if Eingabe.eben("rennen") and Eingabe.controller:rennt=not rennt
	if not Eingabe.controller:rennt=Eingabe.gedrueckt("rennen")
	if st<.3 or zielt or (_schlag_t>0.0):rennt=false if Eingabe.controller else rennt and not zielt
	if rennt and st>.3:_duck_toggle=false
	var d:=1.0 if _duck_toggle or (geduckt>.4 and not kopffrei()) else 0.0;hoehe_setzen(move_toward(geduckt,d,dt*5.0))
	# Zieltempo
	var v:=0.0
	if st>.05:
		if Eingabe.controller:v=remap(clampf(st,.2,1.0),.2,1.0,.75,3.35)
		else:v=3.35
		if rennt:v=5.9*koennen.tempo();uebe("ausdauer",dt*1.0)
		if geduckt>.5:v=minf(v,1.6)
		if zielt:v=minf(v,1.7)
		if lade_t>0.0:v=minf(v,2.6)
	if _schlag_t>.12:v=0.0
	if _taumel>0.0:v*=.35
	var soll:=(ri.normalized()*v) if v>0.0 else Vector3.ZERO;var h:=Vector3(velocity.x,0,velocity.z);var be:=(13.5 if v>0.0 else 19.0) if boden else 4.5
	h=h.move_toward(soll,be*dt);velocity.x=h.x;velocity.z=h.z
	# Drehung
	if zielt:ziel_blick=kamera.gier;dreh_tempo=20.0
	elif _schlag_t>.05:dreh_tempo=16.0
	elif v>0.0:ziel_blick=atan2(-ri.x,-ri.z);dreh_tempo=12.5 if h.length()>2.0 else 10.0
	var alt:=rotation.y;dreh(dt)
	fig.koerper.neigung=lerpf(fig.koerper.neigung,clampf(wrapf(rotation.y-alt,-PI,PI)/dt*.028*h.length()/6.0,-.16,.16),1.0-exp(-dt*7.0))
	var vv:=h.dot(vorn());fig.koerper.neigung_vor=lerpf(fig.koerper.neigung_vor,clampf((vv-_vv)/maxf(dt,.001)*.011,-.13,.17)+(.05 if rennt else 0.0),1.0-exp(-dt*7.0));_vv=vv
	# Springen, Klettern, Rolle
	if Eingabe.eben("springen"):
		if _klettern_pruefen(h.length()>3.0):return
		if _koyote>0.0 and geduckt<.5:
			# Aus dem Lauf wird ein Satz: Der Schritt bleibt in der Luft stehen. Aus dem Stand zieht die Figur die Knie an
			velocity.y=4.75;_koyote=0.0;z=Z.LUFT;_luft=0.0;_satz=h.length()>2.0;fig.koerper.uebergang(.24);Ton.stimme(self,"sprung")
			if not _satz:fig.zustand("sprung_luft",.14);fig.koerper._fed_v+=1.2
		elif geduckt>.5:_duck_toggle=false
	if Eingabe.eben("rolle") and boden and _taumel<=.2:_rolle_start(ri);return
	if Eingabe.eben("deckung") and boden and _deckung_suchen(ri):return
	# Schwerkraft
	if not boden:
		velocity.y-=SCHWERE*dt;_luft+=dt;_fall_v=minf(_fall_v,velocity.y)
		if z==Z.FREI and _luft>.28 and _hoehe_unten()>.9:z=Z.LUFT;_satz=false;fig.zustand("sprung_luft",.3)
		if z==Z.LUFT and _satz and (_luft>.62 or velocity.y<-4.2 and _hoehe_unten()>1.1):_satz=false;fig.zustand("sprung_luft",.34)
	bewege(dt)
	if is_on_floor():
		if z==Z.LUFT:
			z=Z.FREI;var a:=-_fall_v;fig.zustand("",.18);fig.koerper.uebergang(.26);fig.koerper.federe(a);_satz=false;gelandet.emit(a);kamera.sacke(a)
			if a>6.5:fig.tu("sprung_ende",1.5,true,.18,.3);kamera.ruck(clampf((a-6.0)*.06,0.0,.5));velocity.x*=.3;velocity.z*=.3
			if a>12.0:schaden((a-11.0)*9.0,null,"sturz")
			Ton.schritt(global_position,Welt.aktuell.bodenart(global_position.x,global_position.z),false,.9)
		_luft=0.0;_fall_v=0.0
	if global_position.y<-.95 and Welt.aktuell.hoehe(global_position.x,global_position.z)<-.9:_ins_wasser();return
	_kaempfen();_anim(dt,h);schritte(dt,h.length())
	if h.length()>4.6:laerm_schritt(dt,14.0)
	elif h.length()>2.2 and geduckt<.5:laerm_schritt(dt,7.0)
	if Eingabe.eben("kaffee"):staerken()
	_atem-=dt
	if _atem<=0.0:
		_atem=1.5 if h.length()>4.0 else 3.4
		if (Zeit.stunde<8.5 or Zeit.stunde>21.0 or Zeit.nebel>.3) and Welt.aktuell.raum_bei(global_position).is_empty():Wirkung.atem(kopf()+vorn()*.16,vorn())
	if Eingabe.eben("licht"):lampe=not lampe;_lampe.visible=lampe;Ton.spiele("klick",-8.0)
	if lampe:_lampe.light_energy=.05*Zeit.vor
var _lt:=0.0
var _atem:=2.0;var _satz:=false;var _fuss_q:PhysicsRayQueryParameters3D;var _vv:=0.0
func laerm_schritt(dt:float,w:float)->void:
	_lt-=dt
	if _lt<=0.0:_lt=.4;laerm(w)
func _hoehe_unten()->float:
	var q:=PhysicsRayQueryParameters3D.create(global_position+Vector3.UP*.2,global_position+Vector3.DOWN*6.0,1,[get_rid()]);var h:=get_world_3d().direct_space_state.intersect_ray(q);return 6.0 if h.is_empty() else global_position.y-float(h.position.y)
## Hoehe des Bodens unter jedem Fuss, damit die Beine auf Stufen, Bordsteinen und Hang richtig stehen
func _fuss_boden(v:float)->void:
	var k:=fig.koerper
	if z==Z.LUFT:   # Knie anziehen, vor dem Aufkommen wieder strecken
		var an:=smoothstep(0.0,.14,_luft)*(1.0-smoothstep(-1.0,-4.4,velocity.y));k.fuss_menge=1.0;k.fuss_l=(.10 if _satz else .26)*an;k.fuss_r=(.05 if _satz else .17)*an;return
	k.fuss_menge=clampf(1.25-v/6.0,0.0,1.0) if is_on_floor() and z==Z.FREI else 0.0
	if k.fuss_menge<=0.0 or k.fuss_l_ort==Vector3.INF:return
	if _fuss_q==null:_fuss_q=PhysicsRayQueryParameters3D.new();_fuss_q.collision_mask=1;_fuss_q.exclude=[get_rid()]
	var sp:=get_world_3d().direct_space_state;var y:=fig.global_position.y
	for i in 2:
		var o:=k.fuss_l_ort if i==0 else k.fuss_r_ort;_fuss_q.from=Vector3(o.x,y+.45,o.z);_fuss_q.to=Vector3(o.x,y-.45,o.z);var e:=sp.intersect_ray(_fuss_q);var h:=0.0
		if not e.is_empty() and (e.normal as Vector3).y>.6:h=float(e.position.y)-y
		if i==0:k.fuss_l=h
		else:k.fuss_r=h
func _anim(dt:float,h:Vector3)->void:
	var v:=h.length();var rueck:=1.0;var dreh_unten:=0.0
	var k:=fig.koerper;k.in_luft=z==Z.LUFT;fig.luft_takt=move_toward(fig.luft_takt,.16 if z==Z.LUFT else 1.0,dt*7.0);k.steht=v<.15 and z==Z.FREI and geduckt<.3 and not zielt;k.puste=move_toward(k.puste,1.0 if v>5.0 else 0.0,dt*(.16 if v>5.0 else .10));k.fuss_halt=clampf((6.4-v)/2.2,0.0,1.0) if z==Z.FREI else 0.0
	if v>.45 and z!=Z.LUFT:   # Die Beine laufen dorthin, wohin sich der Koerper wirklich bewegt
		var l:=global_basis.inverse()*h;var w:=atan2(-l.x,-l.z)
		if zielt or z==Z.DECKUNG:
			if absf(w)>PI*.56:rueck=-1.0;w=wrapf(w+PI,-PI,PI)
			dreh_unten=clampf(w,-1.35,1.35)
		elif absf(w)<2.2:dreh_unten=clampf(w,-.9,.9)
	k.tempo=v;_fuss_boden(v)
	_unten=lerp_angle(_unten,dreh_unten,1.0-exp(-dt*9.0));fig.koerper.unten=_unten;k.hocke=geduckt if not (z==Z.DECKUNG and v<.3) else 0.0;fig.tempo_setzen(v,0.0 if k.hocke>0.0 else geduckt,rueck);fig.fern=1.0
	_ziel_menge=move_toward(_ziel_menge,1.0 if zielt and schusswaffe() else 0.0,dt*6.0);fig.ziele(_ziel_menge,clampf(kamera.neig/1.1,-1,1)*.92)
	fig.koerper.ziel_menge=_ziel_menge;fig.koerper.ziel_ri=(ziel_punkt-muendung()).normalized() if zielt else vorn()
	k.anschlag=1.0 if waffe=="flinte" and lade_t<=0.0 else 0.0
	if zielt and _mesh and lade_t<=0.0 and _ziel_menge>.35:k.hand_bezug=_mesh;k.nur_hand("L",Vector3(-.012,-.03,.20) if waffe=="flinte" else Vector3(-.028,-.055,.012));k.hand_menge=_ziel_menge
	elif k._einzeln=="L":k.hand_menge=0.0
	# Blick: beim Stehen schaut die Figur in Kamerarichtung oder zum naechsten Gespraechspartner
	if naechstes.has("node") and is_instance_valid(naechstes.node) and naechstes.get("blick",false):fig.koerper.blick_ziel=(naechstes.node as Node3D).global_position+Vector3.UP*1.6
	elif zielt:fig.koerper.blick_ziel=Vector3.INF
	else:
		var f:=kamera.vorn();fig.koerper.blick_ziel=kopf()+f*8.0 if f.dot(vorn())>-.2 else Vector3.INF
	if v<.1 and z==Z.FREI:
		_ruhe_t+=dt
		if _ruhe_t>22.0 and not zielt and waffe=="faust":_ruhe_t=randf_range(-14.0,2.0);fig.tu(["umsehen","strecken","tippen"][randi()%3],1.0,true,0.0,.5)
	else:
		if _ruhe_t>22.0 or _ruhe_t<0.0:fig.brich_ab(true)
		_ruhe_t=0.0
# ---- Zielen und Kaempfen -------------------------------------------------
func _zielen_pruefen(dt:float)->void:
	var w:=Eingabe.gedrueckt("zielen") and schusswaffe() and _taumel<=.1
	if w and not zielt:_zielhilfe()
	zielt=w
	var v:=Vector2(velocity.x,velocity.z).length();streuung=lerpf(streuung,(.006+.012*v/1.7+(.0 if geduckt>.5 else .003))*ruhe_hand(),1.0-exp(-dt*5.0))
	if zielt:_zielpunkt()
func _zielpunkt()->void:
	var c:=kamera.c;var von:=c.global_position;var ri:=-c.global_basis.z;var q:=PhysicsRayQueryParameters3D.create(von+ri*.8,von+ri*90.0,1|2|4|8,_ausnahmen());var h:=get_world_3d().direct_space_state.intersect_ray(q)
	ziel_punkt=h.position if not h.is_empty() else von+ri*90.0;ziel_objekt=h.collider if not h.is_empty() else null
## Zieht die Kamera beim Anlegen sanft auf den naechsten Gegner in der Bildmitte
func _zielhilfe()->void:
	if not Einstellungen.hilfe_zielen or not Eingabe.controller:return
	var best:Mensch=null;var bw:=.30
	for g in get_tree().get_nodes_in_group("gegner"):
		if g.ko or g.global_position.distance_to(global_position)>(70.0 if auto else 45.0):continue
		var d:Vector3=(g.brust()-kamera.c.global_position).normalized();var w:=d.angle_to(kamera.vorn())
		if w<bw and sicht(g):bw=w;best=g
	if best:
		var d:=best.brust()-(global_position+Vector3.UP*1.55);var t:=create_tween().set_parallel();var zg:=atan2(-d.x,-d.z);t.tween_property(kamera,"gier",kamera.gier+wrapf(zg-kamera.gier,-PI,PI),.12);t.tween_property(kamera,"neig",atan2(d.y,Vector2(d.x,d.z).length()),.12)
func sicht(m:Node3D)->bool:
	var p:Vector3=m.brust() if m.has_method("brust") else m.global_position+Vector3.UP;var q:=PhysicsRayQueryParameters3D.create(global_position+Vector3.UP*1.5,p,1);return get_world_3d().direct_space_state.intersect_ray(q).is_empty()
func _gegner_vorn(w:float)->Mensch:
	var best:Mensch=null;var bd:=w;var e:=_richtung();var f:=e.normalized() if e.length()>.2 else vorn()
	for g in get_tree().get_nodes_in_group("gegner"):
		if g.ko:continue
		var d:Vector3=g.global_position-global_position;if absf(d.y)>1.6:continue
		d.y=0;var l:=d.length();var k:=l*(1.6-d.normalized().dot(f)*.6)
		if l<w and k<bd*1.6:bd=k/1.6;best=g
	return best
func _kaempfen()->void:
	if Eingabe.eben("waffe"):waffe_weiter()
	for i in 3:if Eingabe.eben("waffe%d"%(i+1)) and i<besitz.size():waffe_nehmen(besitz[i])
	if Eingabe.eben("laden"):lade()
	# Etwas zu frueh gedrueckt zaehlt auch: Der Schlag folgt, sobald der vorige zu Ende ist
	if Eingabe.eben("schlagen") or (Eingabe.eben("schiessen") and not zielt):_schlag_wunsch=SCHLAG_PUFFER
	if zielt:
		_schlag_wunsch=0.0
		if Eingabe.eben("schiessen"):_abzug=.2
		if _abzug>0.0 and _schuss_t<=0.0 and lade_t<=0.0:
			_abzug=0.0
			if mag()<=0:
				Ton.spiele("leer",-6.0);_schuss_t=.25;lade();return
			_zielpunkt();var h:=schuss(ziel_punkt,streuung,1|2|4|8);var ru:=float(WAFFEN[waffe].stoss)*(.67 if hat_teil(waffe,"griff") else 1.0);streuung=minf(streuung+.022*ruhe_hand(),.07);kamera.neig+=.012*ru;kamera.gier+=randf_range(-.006,.006)*ru;kamera.ruck(minf(.12*ru,.4));Eingabe.ruettle(.3,.5,.10);Spiel.schuss_gefallen.emit(global_position)
			if h.get("mensch",false):Spiel.hud.treffer(h.get("kopf",false));uebe("schuetze",12.0 if h.get("kopf",false) else 5.0)
		return
	if _schlag_wunsch>0.0 and _schlag_t<=.14 and _taumel<=.1:
		_schlag_wunsch=0.0
		var g:=_gegner_vorn(3.1);var s:=1.0
		if g:
			schau(g.global_position);rotation.y=lerp_angle(rotation.y,ziel_blick,.75);var d:=g.global_position-global_position;d.y=0
			if d.length()>.98:velocity+=d.normalized()*minf(6.0,(d.length()-.90)*6.5)
			if g.has_method("konter_moeglich") and g.konter_moeglich():s=2.2*koennen.konter();unverwundbar=.5;Ton.spiele("konter",-4.0);Spiel.zeitlupe(.35,.28*koennen.konter())
			elif g.has_method("ahnungslos") and g.ahnungslos():s=9.0;uebe("leise",22.0)
		s*=koennen.schlag()
		if waffe in ["brecheisen","schlagholz"]:schlage("hieb",WAFFEN[waffe].schaden*s,WAFFEN[waffe].weite,g)
		else:
			_kombi+=1;schlage("tritt" if _kombi%3==0 and is_on_floor() else ("schlag2" if _kombi%3==2 else "schlag1"),WAFFEN.faust.schaden*s*(1.5 if _kombi%3==0 else 1.0),WAFFEN.faust.weite,g)
		_kombi_t=1.1;laerm(6.0)
## Je schwerer der Treffer, desto laenger haelt das Bild an
func schlag_traf()->void:
	var schwer:=waffe in ["brecheisen","schlagholz"] or _kombi%3==0;uebe("kraft",6.0)
	if waffe=="schlagholz" and _opfer is Mensch and is_instance_valid(_opfer):(_opfer as Mensch).velocity+=vorn()*4.2
	kamera.ruck(.3 if schwer else .16);Eingabe.ruettle(.4,.9 if schwer else .7,.16 if schwer else .12);Spiel.anhalten(.07 if schwer else .045);Spiel.hud.treffer(false);Spiel.leute.gaffen(global_position)
func waffe_weiter()->void:var i:=besitz.find(waffe);waffe_nehmen(besitz[(i+1)%besitz.size()]);Ton.spiele("klick",-10.0)
func gib(n:String,mun:=0)->void:
	if not n in besitz:besitz.append(n)
	if WAFFEN[n].has("magazin"):patronen_dazu(String(WAFFEN[n].mun),mun)
func hat_waffe(n:String)->bool:return n in besitz
func staerken()->void:benutze(rucksack.schnell())
## Etwas aus dem Rucksack verbrauchen. Bei vollem Leben bleibt es, wo es ist.
func benutze(id:String)->bool:
	if ko or not z in [Z.FREI,Z.LUFT,Z.DECKUNG] or leben>=leben_max or not rucksack.verbrauche(id):return false
	var d:Dictionary=Rucksack.DINGE[id];leben=minf(leben_max,leben+float(d.heilt)*(koennen.heilung() if id!="verband" else 2.0));Ton.spiele(d.ton,-4.0);fig.tu("aufheben",1.1);Spiel.hud.hinweis(d.satz,2.5);return true
func schaden(m:float,durch:Node3D,art:="schlag",ort:=Vector3.ZERO)->void:
	if ko or unverwundbar>0.0 or z==Z.FEST or z==Z.ROLLE:return
	_heil=0.0;kamera.ruck(clampf(m*.018,.12,.6));Eingabe.ruettle(.5,.9,.18)
	if z==Z.AUTO:m*=.45
	if z==Z.RAD and m>4.0:absitzen(true)
	if z==Z.KLETTERN:m*=.5
	m*=Einstellungen.haerte()
	if ruestung>0.0 and art in ["schlag","schuss","explosion","auto"]:   # Die Weste faengt 70 Prozent, bis sie durch ist
		var ab:=minf(ruestung,m*.7);ruestung-=ab;m-=ab
		if ruestung<=0.0:Spiel.hud.hinweis("Die Weste ist hin.",2.5)
	super.schaden(m,durch,art,ort);Spiel.hud.schmerz(m,durch)
	if z==Z.AUTO:_taumel=0.0
func umfallen(d:Node3D,a:String)->void:
	if z==Z.EINSTIEG:_einstieg_ende(true)
	if z==Z.AUTO:aussteigen(true)
	if z==Z.RAD:absitzen(true)
	super.umfallen(d,a);z=Z.KO;zielt=false;Spiel.spieler_ko(a)
func aufstehen(p:Vector3,blick:float)->void:
	var pu:=Puppe.von(fig);if pu:pu.aufstehen(true)
	ko=false;leben=leben_max;collision_layer=2;z=Z.FREI;fig.zustand("",.01);versetze(p,blick);_duck_toggle=false;hoehe_setzen(0.0);rennt=false;velocity=Vector3.ZERO
func versetze(p:Vector3,blick:float)->void:
	if z==Z.EINSTIEG:_einstieg_ende(true);fig.zustand("",.1)
	if z==Z.AUTO:aussteigen(true)
	if z==Z.RAD:absitzen()
	if z in [Z.KLETTERN,Z.DECKUNG,Z.SCHWIMMEN,Z.LUFT,Z.ROLLE]:z=Z.FREI;fig.zustand("",.01)
	_nass=false;_auftauchen();_hand_los();global_position=p;rotation.y=blick;ziel_blick=blick;velocity=Vector3.ZERO;letzter_boden=p;_sy=0.0;reset_physics_interpolation();kamera.setze(self,blick)
	if Navi.aktuell:Navi.aktuell.gleich()
# ---- Rolle ---------------------------------------------------------------
func _rolle_start(ri:Vector3)->void:
	_rolle_ri=ri.normalized() if ri.length()>.2 else -vorn()*-1.0;ziel_blick=atan2(-_rolle_ri.x,-_rolle_ri.z);rotation.y=ziel_blick;_rolle_t=.78;z=Z.ROLLE;_hand_los();zielt=false;_schlag={};unverwundbar=.45;fig.tu("rolle",1.75,true,.16,.25);hoehe_setzen(1.0);Ton.spiele3d("wusch",brust(),-8.0,.8)
func _rollen(dt:float)->void:
	_rolle_t-=dt;var v:=5.4 if _rolle_t>.3 else 3.0;velocity.x=_rolle_ri.x*v;velocity.z=_rolle_ri.z*v;velocity.y-=SCHWERE*dt;bewege(dt);dreh(dt);fig.ziele(0,0);fig.koerper.ziel_menge=0.0
	if _rolle_t<=0.0:z=Z.FREI;_duck_toggle=not kopffrei();hoehe_setzen(1.0 if _duck_toggle else .3)
# ---- Klettern ------------------------------------------------------------
func _klettern_pruefen(schwung:bool)->bool:
	var sp:=get_world_3d().direct_space_state;var f:=vorn();var e:=_richtung();if e.length()>.3:f=e.normalized()
	var max_h:=2.35 if z!=Z.SCHWIMMEN else 4.45;var gef:={} # aus dem Wasser an Kaimauer und Mole hinauf
	var seit:=f.cross(Vector3.UP).normalized()
	for se:float in ([0.0] if z!=Z.SCHWIMMEN else [0.0,.55,-.55,1.1,-1.1]):   # aus dem Wasser auch halb neben einem Poller oder Pfahl hinauf
		for d:float in ([.42,.62,.85] if z!=Z.SCHWIMMEN else [.42,.62,.85,1.15]):
			var o:=global_position+f*d+seit*se;var q:=PhysicsRayQueryParameters3D.create(o+Vector3.UP*(max_h+.15),o+Vector3.UP*.36,1,[get_rid()]);var h:=sp.intersect_ray(q)
			if not h.is_empty() and h.normal.y>.7 and h.position.y-global_position.y<max_h and _platz_oben(sp,h.position+f*.28):gef=h;gef["d"]=d;gef["s"]=se;break
		if not gef.is_empty():break
	if gef.is_empty():return false
	var kante:Vector3=gef.position;var hh:=kante.y-global_position.y
	if hh<.4:return false
	var oben:=kante+f*.28
	# Schmal genug zum Drueberspringen?
	var ende:=oben;var drueber:=false
	if hh<1.3:
		for d:float in [.75,1.05,1.35]:
			var o:=global_position+f*(float(gef.d)+d)+seit*float(gef.s);var h:=sp.intersect_ray(PhysicsRayQueryParameters3D.create(o+Vector3.UP*(hh+.5),o+Vector3.DOWN*1.2,1,[get_rid()]))
			if not h.is_empty() and h.position.y<kante.y-.35:
				if _platz_oben(sp,h.position+Vector3.UP*.08):ende=h.position;drueber=true;break
	var quer:=f.cross(Vector3.UP).normalized();_kl={"t":0.0,"dauer":(.42 if drueber and schwung else .52)+hh*.22,"von":global_position,"kante":kante,"ende":ende,"drueber":drueber,"f":f,"l":kante-quer*.20-f*.02,"r":kante+quer*.20-f*.02,"v":Vector2(velocity.x,velocity.z).length()}
	z=Z.KLETTERN;velocity=Vector3.ZERO;ziel_blick=atan2(-f.x,-f.z);fig.zustand("duck_ruhe" if hh<.95 else "sprung_luft",.14);fig.koerper.hand_l=_kl.l;fig.koerper.hand_r=_kl.r;fig.koerper.hand_menge=1.0;zielt=false;_schlag={};Ton.stimme(self,"sprung");_duck_toggle=false;return true
## Passt die Figur geduckt an diese Stelle? Vom Wasser aus zaehlt so auch das Kajuetendach, wenn das Deck zu schmal ist
func _platz_oben(sp:PhysicsDirectSpaceState3D,p:Vector3)->bool:
	var k:=CapsuleShape3D.new();k.radius=.24;k.height=1.1;var q:=PhysicsShapeQueryParameters3D.new();q.shape=k;q.collision_mask=1;q.transform=Transform3D(Basis(),p+Vector3.UP*.62);return sp.intersect_shape(q,1).is_empty()
func _klettern(dt:float)->void:
	_kl.t+=dt/float(_kl.dauer);var t:float=minf(_kl.t,1.0);dreh(dt);var von:Vector3=_kl.von;var ka:Vector3=_kl.kante;var en:Vector3=_kl.ende
	var y:=lerpf(von.y,ka.y+(.12 if _kl.drueber else .02),smoothstep(0.0,.62,t));if t>.62:y=lerpf(ka.y+(.12 if _kl.drueber else .02),en.y,smoothstep(.62,1.0,t))
	var u:=smoothstep(.28,1.0,t);global_position=Vector3(lerpf(von.x,en.x,u),y,lerpf(von.z,en.z,u))
	fig.koerper.hand_menge=1.0 if t<.68 else 0.0
	if _kl.t>=1.0:z=Z.FREI;fig.zustand("",.22);velocity=(_kl.f as Vector3)*minf(float(_kl.v),4.5);hoehe_setzen(0.0);fig.koerper.hand_menge=0.0;Ton.schritt(global_position,2,false,.6)
# ---- Schwimmen und Tauchen ------------------------------------------------
const LUFT_MAX:=42.0
var _tauch_tipp:=false
var taucht:=false;var luft:=LUFT_MAX;var _tauch_n:=0.0;var _blas:=0.0
func _luft_max()->float:return LUFT_MAX*(1.0+.12*koennen.stufe("ausdauer"))
func _tauchen(dt:float)->void:
	var x:=Input.get_vector("links","rechts","zurueck","vor") if not Eingabe.gesperrt else Vector2.ZERO;var kb:=kamera.vorn();var ri:=kb*x.y+kamera.c.global_basis.x*x.x
	var hoch:=(1.0 if Eingabe.gedrueckt("springen") else 0.0)-(1.0 if Eingabe.gedrueckt("ducken") else 0.0);var v:=2.9 if Eingabe.gedrueckt("rennen") or rennt else 2.1
	luft-=dt*(1.35 if v>2.5 and ri.length()>.2 else 1.0);if luft<=0.0:hoch=1.0;ri*=.3
	var soll:=ri.limit_length(1.0)*v+Vector3.UP*hoch*1.7;velocity=velocity.move_toward(soll,6.0*dt)
	var fl:=Vector3(velocity.x,0,velocity.z).length();if fl>.35:ziel_blick=atan2(-velocity.x,-velocity.z)
	dreh_tempo=4.5;dreh(dt)
	var grund:=Welt.aktuell.hoehe(global_position.x,global_position.z);if global_position.y<grund-.45 and velocity.y<0.0:velocity.y=0.0
	move_and_slide();fig.zustand("schwimmen" if velocity.length()>.5 else "schwimm_ruhe",.4);fig.fern=1.0
	_tauch_neige(atan2(velocity.y,maxf(fl,.6))*clampf(velocity.length(),0.0,1.0),dt)
	Spiel.hud.fortschritt_name="Luft";Spiel.hud.fortschritt_=clampf(luft/_luft_max(),0.0,1.0);_blas-=dt
	if _blas<=0.0:_blas=randf_range(.9,2.2) if luft>9.0 else .5;Wirkung.blasen(kopf_ort()+vorn()*.15);Ton.spiele3d("plaetschern",kopf_ort(),-16.0,randf_range(.45,.6))
	if luft<=0.0:
		_ohne_luft+=dt;if _ohne_luft>1.0:_ohne_luft=0.0;schaden(9.0,null,"wasser",global_position)
	if global_position.y>-1.25 and velocity.y>-.2:_auftauchen()
var _ohne_luft:=0.0
func _exit_tree()->void:if taucht:Ton.unter_wasser(false)
func kopf_ort()->Vector3:return fig.sk.global_transform*fig.sk.get_bone_global_pose(fig.koerper.ih).origin if fig and fig.koerper.ih>=0 else kopf()
## Koerper um seine Mitte neigen, der Schwimmrichtung nach
func _tauch_neige(w:float,dt:float)->void:_tauch_n=lerpf(_tauch_n,w,1.0-exp(-dt*5.0));var b:=Basis(Vector3.RIGHT,_tauch_n);var m:=Vector3(0,1.0,0);fig.transform=Transform3D(b,m-b*m)
func _abtauchen()->void:taucht=true;velocity.y=-2.2;Ton.spiele3d("platsch",global_position+Vector3.UP,-6.0,.8);Wirkung.spritzer(Vector3(global_position.x,.05,global_position.z),.8);Ton.unter_wasser(true);Spiel.hud.hinweis("{ducken} tiefer   {springen} auftauchen",4.0)
func _auftauchen()->void:
	if not taucht:return
	taucht=false;Ton.unter_wasser(false);Spiel.hud.fortschritt_=-1.0;Ton.spiele3d("platsch",global_position+Vector3.UP,-8.0,1.2);Wirkung.spritzer(Vector3(global_position.x,.05,global_position.z),.7)
func _ins_wasser()->void:
	z=Z.SCHWIMMEN;_hand_los();fig.zustand("schwimm_ruhe",.3);zielt=false;fig.ziele(0,0);fig.koerper.ziel_menge=0.0;Ton.spiele3d("platsch",global_position+Vector3.UP,0.0);Wirkung.spritzer(Vector3(global_position.x,.05,global_position.z),1.0);velocity.y*=.25;hoehe_setzen(0.0);_duck_toggle=false;waffe_nehmen("faust")
func _schwimmen(dt:float)->void:
	if taucht:_tauchen(dt);return
	luft=minf(luft+dt*9.0,_luft_max())
	if absf(_tauch_n)>.002:_tauch_neige(0.0,dt)
	if Eingabe.eben("ducken") and Welt.aktuell.hoehe(global_position.x,global_position.z)<-2.4:_abtauchen();return
	if luft>=_luft_max() and not _tauch_tipp and Welt.aktuell.hoehe(global_position.x,global_position.z)<-3.0:_tauch_tipp=true;Spiel.hud.hinweis("{ducken} abtauchen",4.0)
	if velocity.length()>1.0:uebe("ausdauer",dt*1.6)
	var ri:=_richtung();var st:=minf(ri.length(),1.0);var v:=0.0
	if not Eingabe.controller:rennt=Eingabe.gedrueckt("rennen")
	elif Eingabe.eben("rennen"):rennt=not rennt
	if st>.1:v=2.6 if rennt else 1.7;ziel_blick=atan2(-ri.x,-ri.z)
	dreh_tempo=4.0;dreh(dt);var h:=Vector3(velocity.x,0,velocity.z).move_toward(ri.normalized()*v if v>0.0 else Vector3.ZERO,5.0*dt);velocity.x=h.x;velocity.z=h.z
	var ty:=lerpf(-1.44,-1.0,clampf(h.length()/1.2,0,1))+sin(Time.get_ticks_msec()*.0017)*.04;velocity.y=(ty-global_position.y)*4.0
	fig.zustand("schwimmen" if h.length()>.5 else "schwimm_ruhe",.4);move_and_slide();fig.fern=1.0;_sauf-=dt*maxf(.4,h.length())
	if _sauf<=0.0:_sauf=1.7;Ton.spiele3d("plaetschern",global_position+Vector3.UP,-8.0,randf_range(.9,1.1));Wirkung.spritzer(Vector3(global_position.x,.04,global_position.z)+vorn()*.5,.35)
	if Eingabe.eben("springen") and _klettern_pruefen(false):return
	if Engine.get_physics_frames()%20==0:
		var f:=vorn();var w:=get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(global_position+Vector3.UP*1.7,global_position+Vector3.UP*1.7+f*1.3,1,[get_rid()]))
		if not w.is_empty() and absf(w.normal.y)<.5:Spiel.hud.hinweis("{springen} an der Mauer hochklettern",.6)
	if is_on_floor() and Welt.aktuell.hoehe(global_position.x,global_position.z)>-.98:z=Z.FREI;fig.zustand("",.35)
# ---- Deckung -------------------------------------------------------------
func _deckung_suchen(ri:Vector3)->bool:
	var sp:=get_world_3d().direct_space_state;var best:={};var bw:=9.0;var bev:=ri.normalized() if ri.length()>.2 else kamera.flach()
	for i in 16:
		var d:=Vector3(cos(i*TAU/16),0,sin(i*TAU/16));var h:=sp.intersect_ray(PhysicsRayQueryParameters3D.create(global_position+Vector3.UP*.5,global_position+Vector3.UP*.5+d*1.7,1,[get_rid()]))
		if h.is_empty() or absf(h.normal.y)>.3:continue
		var w:float=(h.position-global_position).length()*(1.5-d.dot(bev)*.5);if w<bw:bw=w;best=h
	if best.is_empty():return false
	var n:Vector3=best.normal;n.y=0;n=n.normalized();var hoch:=not sp.intersect_ray(PhysicsRayQueryParameters3D.create(global_position+Vector3.UP*1.5,global_position+Vector3.UP*1.5-n*2.0,1,[get_rid()])).is_empty()
	_deck={"n":n,"hoch":hoch};z=Z.DECKUNG;_deck_weg=0.0;velocity=Vector3.ZERO;Ton.schritt(global_position,2,false,.5)
	var ziel:Vector3=best.position+n*.36;ziel.y=global_position.y;var t:=create_tween();t.tween_property(self,"global_position",ziel,.16);return true
func _deck_ende()->void:_deck={};z=Z.FREI;_duck_toggle=false
func _deckung(dt:float)->void:
	var n:Vector3=_deck.n;var ri:=_richtung();var tan:=n.cross(Vector3.UP).normalized();var sp:=get_world_3d().direct_space_state
	_zielen_pruefen(dt)
	if zielt:
		# hinter niedriger Deckung aufstehen, an der Hauskante seitlich heraustreten
		hoehe_setzen(move_toward(geduckt,0.0,dt*6.0));ziel_blick=kamera.gier;dreh_tempo=18.0;dreh(dt);velocity=Vector3.ZERO
		if _deck.hoch:
			var f:=kamera.flach();var s:=1.0 if f.dot(tan)>0.0 else -1.0
			if not _deck.has("aus"):
				for k:float in [.5,.8,1.1]:
					var o:Vector3=global_position+Vector3.UP*1.3+tan*s*k
					if sp.intersect_ray(PhysicsRayQueryParameters3D.create(o,o-n*1.2,1,[get_rid()])).is_empty():_deck["aus"]=tan*s*minf(k+.1,1.0);_deck["heim"]=global_position;break
			if _deck.has("aus"):var zi:Vector3=_deck.heim+_deck.aus;velocity=(zi-global_position)*9.0;velocity.y=0
		velocity.y-=SCHWERE*dt;bewege(dt)
	else:
		if _deck.has("aus"):
			velocity=(_deck.heim-global_position)*9.0;velocity.y=0
			if global_position.distance_to(_deck.heim)<.08:_deck.erase("aus");_deck.erase("heim")
			bewege(dt)
		else:
			hoehe_setzen(move_toward(geduckt,0.0 if _deck.hoch else 1.0,dt*6.0));var s:=ri.dot(tan);var v:=Vector3.ZERO
			if ri.length()>.25 and ri.normalized().dot(n)>.72:
				_deck_weg+=dt;if _deck_weg>.22:_deck_ende();return
			else:_deck_weg=0.0
			if absf(s)>.25:
				var o:=global_position+tan*signf(s)*.42
				if not sp.intersect_ray(PhysicsRayQueryParameters3D.create(o+Vector3.UP*.5,o+Vector3.UP*.5-n*.9,1,[get_rid()])).is_empty():v=tan*signf(s)*1.7*minf(absf(s)*1.3,1.0)
				ziel_blick=atan2(-tan.x*signf(s),-tan.z*signf(s))
			else:ziel_blick=atan2(-n.x,-n.z) if _deck.hoch else atan2(n.x,n.z)
			dreh_tempo=9.0;dreh(dt);velocity=v+Vector3.UP*(velocity.y-SCHWERE*dt);bewege(dt)
	if Eingabe.eben("deckung") or Eingabe.eben("springen"):
		if Input.is_action_just_pressed("springen") and _klettern_pruefen(false):_deck={};return
		_deck_ende();return
	if Eingabe.eben("rolle"):_deck={};_rolle_start(ri);return
	_kaempfen();_anim(dt,Vector3(velocity.x,0,velocity.z));schritte(dt,Vector2(velocity.x,velocity.z).length());if Eingabe.eben("kaffee"):staerken()
# ---- Fahrzeug ------------------------------------------------------------
## Einsteigen mit allem, was dazugehoert: hingehen, Griff, Tuer auf, hinsetzen, Tuer zu
var _ein:={}
func kann_tuer(f:Fahrzeug)->bool:return z==Z.FREI and is_on_floor() and f.linear_velocity.length()<1.6 and f.hat_tueren() and f.global_basis.y.y>.8 and _frei_bis(f.tuer_platz(0),f)
func steige_ein(f:Fahrzeug,opfer:=false)->void:
	if z!=Z.FREI or not is_on_floor() or f.linear_velocity.length()>1.6 or not f.hat_tueren() or f.global_basis.y.y<.8 or global_position.distance_to(f.global_position)>6.0:einsteigen(f);return
	var l:=f.global_transform.affine_inverse()*global_position;var seite:=0 if l.x<=0.0 or opfer else 1;var pl:=f.tuer_platz(seite)
	if not _frei_bis(pl,f):seite=1-seite;pl=f.tuer_platz(seite)
	if not _frei_bis(pl,f):einsteigen(f);return
	_ein={"f":f,"seite":seite,"t":0.0,"ph":0,"von":global_position,"rot":rotation.y,"dauer":clampf(Vector2(pl.x-global_position.x,pl.z-global_position.z).length()/3.4,.06,.95),"raus":false,"opfer":opfer}
	z=Z.EINSTIEG;_hand_los();zielt=false;waffe_nehmen("faust");fig.ziele(0,0);fig.koerper.ziel_menge=0.0;_unten=0.0;fig.koerper.unten=0.0;rennt=false;_duck_toggle=false;kaps.disabled=true;velocity=Vector3.ZERO
func _frei_bis(p:Vector3,f:Fahrzeug)->bool:
	var by:=Spiel.welt.boden_y(p.x,p.z);if absf(by-p.y)>.9:return false   # Kaikante, Boeschung, Wasser
	var q:=PhysicsShapeQueryParameters3D.new();var c:=CapsuleShape3D.new();c.radius=.22;c.height=1.4;q.shape=c;q.transform=Transform3D(Basis(),Vector3(p.x,Spiel.welt.boden_y(p.x,p.z)+1.0,p.z));q.collision_mask=1|4;q.exclude=[get_rid(),f.get_rid()];return get_world_3d().direct_space_state.intersect_shape(q,1).is_empty()
func steige_aus()->void:
	var f:=auto;if f==null:return
	if f.linear_velocity.length()>2.5 or not f.hat_tueren() or f.global_basis.y.y<.8:aussteigen();return
	var seite:=0 if _frei_bis(f.tuer_platz(0),f) else 1
	if seite==1 and not _frei_bis(f.tuer_platz(1),f):aussteigen();return
	f.steuern(0,0,true);aussteigen(true);z=Z.EINSTIEG;kaps.disabled=true;fig.zustand("fahren",.01);_ein={"f":f,"seite":seite,"t":0.0,"ph":0,"raus":true};f.tuer(seite,true);_sitz_lage(f,0);kamera.ziel=self;kamera.modus=Kamera.M.FOLGEN
func _sitz_lage(f:Fahrzeug,seite:int)->void:var t:=f.sitz_platz(fig,seite);global_transform=t;reset_physics_interpolation()
func _einstieg_ende(gut:bool,fertig:=false)->void:
	# Abgebrochen: Tueren zu, und wer schon halb im Wagen steckt, steht wieder daneben
	var wa:Variant=_ein.get("f");if not fertig and wa!=null and is_instance_valid(wa):
		var fw:=wa as Fahrzeug;for i in 2:fw.tuer(i,false)
		if int(_ein.get("ph",0))>=2 or _ein.get("raus",false):global_position=fw.ausstieg();letzter_boden=global_position;reset_physics_interpolation()
	fig.koerper.hand_menge=0.0;fig.koerper.hand_bezug=null;fig.koerper.neigung_vor=0.0;kaps.disabled=false;_ein={};z=Z.FREI;fig.position.y=0.0;rotation=Vector3(0,rotation.y,0)
	if not gut:fig.zustand("",.2);versetze(letzter_boden+Vector3.UP*.05,rotation.y)
func _einstieg(dt:float)->void:
	var wf:Variant=_ein.get("f");if wf==null or not is_instance_valid(wf) or ko:_einstieg_ende(false);return
	var f:=wf as Fahrzeug;if f.leben<=0.0 or f.ausgebrannt:_einstieg_ende(true);fig.zustand("",.2);return
	_ein.t+=dt;var t:float=_ein.t;var s:int=_ein.seite;var pl:=f.tuer_platz(s);pl.y=Spiel.welt.boden_y(pl.x,pl.z) if absf(Spiel.welt.boden_y(pl.x,pl.z)-pl.y)<.6 else pl.y;var g:=atan2(f.global_basis.z.x,f.global_basis.z.z);var zur:=g+(-PI*.5 if s==0 else PI*.5);var k:=fig.koerper;fig.fern=1.0
	if _ein.raus:_ausstieg_takt(f,s,pl,g,dt);return
	match int(_ein.ph):
		0:   # bis zur Tuer
			var u:=clampf(t/float(_ein.dauer),0.0,1.0);var l0:=f.global_transform.affine_inverse()*(_ein.von as Vector3);var l1:=f.global_transform.affine_inverse()*pl;var mitte:=(l0+l1)*.5;var rand:=(float(f.d.W)+.75)*(-1.0 if s==0 else 1.0);if absf(l0.z-l1.z)>.8:mitte.x=rand if absf(l0.x)<absf(rand) else mitte.x
			var q:=l0.lerp(mitte,u).lerp(mitte.lerp(l1,u),u);var p:=f.global_transform*q;p.y=lerpf((_ein.von as Vector3).y,pl.y,u);var d:=p-global_position;d.y=0;var v:=d.length()/maxf(dt,.001);global_position=p;fig.tempo_setzen(minf(v,3.6),0.0)
			rotation.y=lerp_angle(rotation.y,atan2(-d.x,-d.z) if v>.6 and u<.75 else zur,1.0-exp(-dt*14.0))
			if u>=1.0:_ein.ph=1;_ein.t=0.0
		1:   # Hand an den Griff, Tuer auf
			global_position=global_position.lerp(pl,1.0-exp(-dt*12.0));rotation.y=lerp_angle(rotation.y,zur,1.0-exp(-dt*16.0));fig.tempo_setzen(0.0,0.0);var gr:=f.tuer_griff(s);k.hand_bezug=null
			if s==0:k.nur_hand("R",gr)
			else:k.nur_hand("L",gr)
			k.hand_menge=1.0
			if t>.20 and not _ein.has("auf"):_ein["auf"]=true;f.tuer(s,true)
			if _ein.opfer:   # am Kragen packen und herausziehen
				if t>.42 and f.insasse!=null:Spiel.verkehr.raube(f);fig.tu("greifen",2.4,false,.35,.25);k.hand_menge=0.0
				if t<1.05:return
			if t>.40:_ein.ph=2;_ein.t=0.0;_ein["p0"]=global_position;_ein["r0"]=rotation.y;k.hand_menge=0.0;fig.zustand("fahren",.42);Ton.spiele3d("wusch",brust(),-16.0,.7)
		2:   # hinsetzen: erst das Becken, der Kopf duckt sich unter die Dachkante
			var u:=clampf(t/.58,0.0,1.0);var e:=u*u*(3.0-2.0*u);var zi:=f.sitz_platz(fig,s);var p:=(_ein.p0 as Vector3).lerp(zi.origin,e);p.y+=sin(u*PI)*.03;global_position=p;rotation.y=lerp_angle(float(_ein.r0),g,smoothstep(.15,.95,u));k.neigung_vor=sin(u*PI)*.42;k.neigung=sin(u*PI)*(.22 if s==0 else -.22)
			if u>=1.0:
				if s==1:_ein.ph=3;_ein.t=0.0
				else:_fertig_drin(f,s)
		3:   # vom Beifahrersitz hinueberrutschen
			if t>.05 and _ein.has("auf"):_ein.erase("auf");f.tuer(1,false)
			var u:=smoothstep(0.0,.42,t);global_position=f.sitz_platz(fig,1).origin.lerp(f.sitz_platz(fig,0).origin,u)+Vector3.UP*sin(u*PI)*.05;rotation.y=g;k.neigung=sin(u*PI)*.3
			if t>.42:_fertig_drin(f,0)
	if absf(f.linear_velocity.length())>3.5 and int(_ein.get("ph",0))<2:_einstieg_ende(true)
func _fertig_drin(f:Fahrzeug,s:int)->void:_einstieg_ende(true,true);einsteigen(f);f.tuer(s,false)
func _ausstieg_takt(f:Fahrzeug,s:int,pl:Vector3,g:float,_dt:float)->void:
	var t:float=_ein.t;var k:=fig.koerper;var raus:=g+(PI*.5 if s==0 else -PI*.5)
	if t<.22:global_position=f.sitz_platz(fig,s if t>.12 else 0).origin;rotation.y=g;return
	var u:=clampf((t-.22)/.52,0.0,1.0);var e:=u*u*(3.0-2.0*u);if not _ein.has("hoch"):_ein["hoch"]=true;fig.zustand("",.40)
	global_position=f.sitz_platz(fig,s).origin.lerp(pl,e)+Vector3.UP*sin(u*PI)*.04;rotation.y=lerp_angle(g,raus,smoothstep(.0,.8,u));ziel_blick=raus;k.neigung_vor=sin(u*PI)*.40;k.neigung=sin(u*PI)*(.18 if s==0 else -.18);fig.tempo_setzen(1.2*u,0.0)
	if u>=1.0:
		if not _ein.has("zu"):_ein["zu"]=true;f.tuer(s,false)
		_einstieg_ende(true,true);global_position=pl+Vector3.UP*.03;velocity=Vector3.ZERO;letzter_boden=pl;naechstes={};_interakt_t=.25;reset_physics_interpolation()
func einsteigen(f:Fahrzeug)->void:
	if z==Z.EINSTIEG:_einstieg_ende(true)
	if z==Z.AUTO or f==null:return
	if z==Z.DECKUNG:_deck_ende()
	z=Z.AUTO;auto=f;zielt=false;waffe_nehmen("faust");fig.ziele(0,0);fig.koerper.ziel_menge=0.0;fig.koerper.unten=0.0;_unten=0.0;hoehe_setzen(0.0);collision_layer=0;kaps.disabled=true;fig.zustand("fahren",.2);f.fahrer_rein(self);kamera.ziel=f;kamera.modus=Kamera.M.AUTO;kamera.gier=atan2(f.global_basis.z.x,f.global_basis.z.z);lampe=false;_lampe.visible=false
func aussteigen(sofort:=false)->void:
	if auto==null:return
	var f:=auto;auto=null;f.fahrer_raus();fig.koerper.hand_menge=0.0;fig.koerper.hand_bezug=null;fig.koerper.hand_zeigt=Vector3.ZERO;fig.koerper.neigung=0.0;if zielt:zielt=false;waffe_nehmen("faust")
	collision_layer=2;kaps.disabled=false
	naechstes={};_interakt_t=.3   # sonst steigt derselbe Knopfdruck gleich wieder ein
	var p:=f.ausstieg();global_position=p;var g:=atan2(f.global_basis.z.x,f.global_basis.z.z);rotation=Vector3(0,g,0);ziel_blick=g;z=Z.FREI;fig.zustand("",.25);velocity=f.linear_velocity*(.0 if sofort else .25);velocity.y=0;reset_physics_interpolation();kamera.ziel=self;kamera.modus=Kamera.M.FOLGEN
# ---- Fahrrad ---------------------------------------------------------------
var rad:Fahrrad;var _rad_bild:Node3D;var rad_v:=0.0;var _rad_dreh:=0.0;var _rad_neig:=0.0;var _klingel:=0.0;var _rad_t:=0.0;var rad_kraft:=1.0
func aufsitzen(f:Fahrrad)->void:
	if z!=Z.FREI or f.benutzt:return
	rad=f;rad_kraft=f.tempo;f.benutzt=true;f.visible=false;z=Z.RAD;zielt=false;waffe_nehmen("faust");hoehe_setzen(0.0);_duck_toggle=false;rennt=false;fig.ziele(0,0);fig.brich_ab();fig.koerper.ziel_menge=0.0;fig.koerper.unten=0.0;_unten=0.0;global_position=Vector3(f.global_position.x,maxf(f.global_position.y,global_position.y),f.global_position.z);rotation.y=f.global_rotation.y;ziel_blick=rotation.y;rad_v=0.0;_rad_t=0.0
	_rad_bild=Radler.rad_bauen(f.farbe);fig.add_child(_rad_bild);fig.zustand("rad_steh",.25);velocity=Vector3.ZERO;_interakt_t=.4;naechstes={};Spiel.hud.angebot({});Spiel.hud.hinweis("{rennen} tritt schneller in die Pedale. {aktion} steigt ab.",4.0) if not Spiel.stand.get("rad_gelernt",false) else null;Spiel.stand["rad_gelernt"]=true
func absitzen(sturz:=false)->void:
	if z!=Z.RAD:return
	z=Z.FREI;var t:=global_transform;var r:=t.basis.x;t.origin+=r*(.0 if sturz else -.0);if _rad_bild:_rad_bild.queue_free();_rad_bild=null
	fig.rotation=Vector3.ZERO;fig.zustand("",.2);rad.ab(t,sturz);rad=null;_interakt_t=.35;rennt=false
	var seite:=r*.62;if test_move(global_transform,seite):seite=-seite
	if not test_move(global_transform,seite):global_position+=seite
	velocity=vorn()*rad_v*(.35 if sturz else .2);rad_v=0.0
	if sturz:fig.tu("treffer2",.8);Ton.spiele3d("eisen",global_position,-6.0,1.4);kamera.ruck(.35);Eingabe.ruettle(.5,.8,.2)
func _radeln(dt:float)->void:
	var ri:=_richtung();var st:=minf(ri.length(),1.0);_klingel-=dt;_rad_t+=dt
	if Eingabe.controller:
		if Eingabe.eben("rennen"):rennt=not rennt
	else:rennt=Eingabe.gedrueckt("rennen")
	if st<.3:rennt=false if Eingabe.controller else rennt
	var soll:=0.0;var alt:=rotation.y
	if st>.1:
		var u:=angle_difference(rotation.y,atan2(-ri.x,-ri.z));var rate:=lerpf(3.4,1.75,clampf(rad_v/10.0,0.0,1.0));rotation.y+=clampf(u*4.5,-rate,rate)*dt*(1.0 if rad_v>.4 else .8);soll=(9.6*rad_kraft if rennt else 5.6)*st*clampf(1.35-absf(u)*.75,.22,1.0)
		if absf(u)>2.3 and rad_v>2.0:soll=0.0
	if Eingabe.gedrueckt("springen"):soll=0.0;rad_v=move_toward(rad_v,0.0,dt*5.0)
	var steig:=clampf(-get_floor_normal().dot(vorn()) if is_on_floor() else 0.0,-.4,.4);soll*=1.0-steig*1.1
	rad_v=move_toward(rad_v,soll,dt*((2.9 if rennt else 2.3) if soll>rad_v else (1.3 if st<.1 else 4.2)));ziel_blick=rotation.y;var f:=vorn();velocity.x=f.x*rad_v;velocity.z=f.z*rad_v
	if not is_on_floor():velocity.y-=SCHWERE*dt;_fall_v=minf(_fall_v,velocity.y)
	var vor_:=rad_v;bewege(dt);var ist:=Vector2(get_real_velocity().x,get_real_velocity().z).length();if _rad_t>.3 and is_on_wall():rad_v=minf(rad_v,ist+.4)
	if is_on_floor():
		letzter_boden=global_position if absf(get_floor_normal().y)>.9 else letzter_boden
		if _fall_v<-9.0:_fall_v=0.0;rad_v=vor_;absitzen(true);schaden(8.0,null,"sturz");return
		_fall_v=0.0
	if vor_>6.4 and rad_v<vor_*.35 and st>.0:rad_v=vor_;absitzen(true);schaden(5.0,null,"sturz");Spiel.hud.hinweis("Aua. Räder haben Bremsen: {springen}.",2.5);return
	if global_position.y<-.95 and Welt.aktuell.hoehe(global_position.x,global_position.z)<-.9:absitzen();_ins_wasser();return
	# Bild: Raeder, Kurbel, Neigung
	_rad_dreh=fmod(_rad_dreh+rad_v*dt/Radler.RADIUS,TAU);_rad_neig=lerpf(_rad_neig,clampf(angle_difference(alt,rotation.y)/dt*rad_v*.05,-.32,.32),1.0-exp(-dt*6.0));fig.rotation.z=_rad_neig;fig.fern=1.0;var tritt:=rad_v>.5 and soll>rad_v*.8
	if rad_v>.45:fig.zustand("rad",.25);fig.zustand_takt(clampf(rad_v/4.6,.4,1.7) if tritt else 0.0)
	else:fig.zustand("rad_steh",.3)
	if _rad_bild:
		_rad_bild.get_node("V").rotation.x=-_rad_dreh;_rad_bild.get_node("H").rotation.x=-_rad_dreh
		if fig._zustand=="rad":_rad_bild.get_node("K").rotation.x=-TAU*fig.zustand_stelle()
	fig.koerper.blick_ziel=Vector3.INF
	# Wer im Weg steht, geht zur Seite
	if rad_v>1.5 and Engine.get_physics_frames()%6==0:
		for l in Spiel.leute.nahe(global_position+f*3.0,4.0):
			if not is_instance_valid(l) or l.ko or l is Radler:continue
			var d:Vector3=l.global_position-global_position;var x:=d.dot(f);var q:=d.dot(f.cross(Vector3.UP))
			if x>.2 and x<2.0+rad_v*.75 and absf(q)<.85:
				l.platz(f.cross(Vector3.UP)*(1.0 if q>=0.0 else -1.0)*(1.05-absf(q)));if _klingel<=0.0:_klingel=3.0;Ton.spiele3d("klingel",global_position+Vector3.UP,-8.0,1.0,40.0)
	if Eingabe.eben("hupe") and _klingel<2.6:_klingel=3.0;Ton.spiele3d("klingel",global_position+Vector3.UP,-4.0,1.0,45.0)
	if Eingabe.eben("licht"):lampe=not lampe;_lampe.visible=lampe
	if lampe:_lampe.light_energy=.05*Zeit.vor
	if Eingabe.eben("aktion") and (naechstes.is_empty() or rad_v>=2.2) and _rad_t>.4:absitzen()
var _klemmt:=0.0
## Setzt ein festgefahrenes Auto auf die naechste freie Stelle der Fahrbahn
func _auto_richten()->void:
	var e:=Spiel.netz.naechste_spur(auto.global_position,-auto.global_basis.z);var q:PackedVector3Array=Spiel.netz.spuren[e[0]].p;var l:=0.0;for i in range(1,q.size()):l+=q[i].distance_to(q[i-1])
	for d in [0.0,7.0,-7.0,14.0,-14.0,21.0,-21.0]:
		var o:=clampf(float(e[1])+d,1.0,maxf(l-2.0,1.0));var p:=Verkehr.punkt(q,o);var frei:=true
		for a in Spiel.verkehr.autos:if is_instance_valid(a) and a!=auto and a.global_position.distance_to(p)<5.5:frei=false
		if not frei:continue
		var r:=Verkehr.punkt(q,o+1.5)-p;auto.global_transform=Transform3D(Basis(Vector3.UP,atan2(-r.x,-r.z)),p+Vector3.UP*.35);auto.linear_velocity=Vector3.ZERO;auto.angular_velocity=Vector3.ZERO;auto.reset_physics_interpolation();_klemmt=0.0;return
func _ausnahmen()->Array[RID]:
	var l:Array[RID]=[get_rid()];if auto:l.append(auto.get_rid())
	return l
## Aus dem fahrenden Auto zielen und schiessen. Maus: rechts zielen, links schiessen. Controller: L halten, Y schiesst (ZL und ZR sind Bremse und Gas)
func _auto_waffe(dt:float)->void:
	var sw:=schusswaffe_dabei();var will:=sw!="" and (Eingabe.gedrueckt("ducken") if Eingabe.controller else Eingabe.gedrueckt("zielen")) and auto.global_basis.y.y>.5
	if will!=zielt:
		zielt=will;waffe_nehmen(sw if will else "faust");fig.koerper.hand_zeigt=Vector3.ZERO;_abzug=0.0
		if will:_zielhilfe()
	if not zielt:return
	_zielpunkt();var k:=fig.koerper;var schulter:=global_transform*Vector3(.06,1.02,.02);var ri:=(ziel_punkt-schulter).normalized();var l:=auto.global_basis.inverse()*ri
	# Der Arm geht durchs Seitenfenster, nach vorn an der Scheibe vorbei
	k.hand_bezug=null;k.hand_menge=1.0;k.hand_l=auto.global_transform*auto.lenkrad(-1.0);k.hand_r=schulter+(ri+auto.global_basis*Vector3(-.55 if l.x<.35 else .15,.10,0)).normalized()*.50;k.hand_zeigt=ri;k.blick_ziel=ziel_punkt
	streuung=lerpf(streuung,.010+.0008*auto.linear_velocity.length(),1.0-exp(-dt*5.0))
	if Eingabe.eben("laden") and _klemmt<2.0:_auto_laden()
	if Eingabe.eben("schlagen") or (not Eingabe.controller and Eingabe.eben("schiessen")):_abzug=.2
	if _abzug<=0.0 or _schuss_t>0.0 or lade_t>0.0:return
	_abzug=0.0
	if mag()<=0:Ton.spiele("leer",-6.0);_schuss_t=.25;_auto_laden();return
	var h:=schuss(ziel_punkt,streuung,1|2|4|8);streuung=minf(streuung+.018,.07);kamera.ruck(.10);Eingabe.ruettle(.3,.5,.10);Spiel.schuss_gefallen.emit(global_position)
	if h.get("mensch",false):Spiel.hud.treffer(h.get("kopf",false));uebe("schuetze",7.0)
	elif h.get("collider") is Fahrzeug:Spiel.hud.treffer(false)
func _auto_laden()->void:
	if lade_t>0.0 or mag()>=mag_max() or vorrat()<=0:return
	lade_t=1.6*ladezeit();Ton.spiele("laden",-6.0)
func _im_auto(dt:float)->void:
	if not is_instance_valid(auto):aussteigen(true);return
	var t:=auto.sitz();global_transform=t;fig.fern=1.0;Fahrzeug.fuesse_hoch(fig.koerper);kamera.auto_v=auto.linear_velocity.length()
	if auto.linear_velocity.length()>11.0:uebe("fahren",dt*.7)
	_auto_waffe(dt);auto.steuern(Eingabe.staerke("gas")-Eingabe.staerke("bremse"),Eingabe.lauf().x,Eingabe.gedrueckt("handbremse"))
	if Eingabe.eben("hupe"):auto.hupen()
	_klemmt=_klemmt+dt if maxf(Eingabe.staerke("gas"),Eingabe.staerke("bremse"))>.5 and auto.linear_velocity.length()<.7 else maxf(0.0,_klemmt-dt*1.5)
	if _klemmt>2.6:
		_klemmt=minf(_klemmt,4.0);Spiel.hud.hinweis(Eingabe.text("Festgefahren? {laden} setzt das Auto auf die Straße."),1.0)
		if Eingabe.eben("laden"):_auto_richten()
	if Eingabe.eben("licht"):auto.licht_an=not auto.licht_an;Ton.spiele("schalter",-10.0)
	if Eingabe.eben("waffe") and Spiel.radio:Spiel.radio.weiter()
	if Eingabe.eben("aktion") and auto.linear_velocity.length()<6.0 and not Spiel.auto_gesperrt:steige_aus()
	_ruhe_t=0.0
	if not zielt:fig.koerper.blick_ziel=Vector3.INF
# ---- festgehalten (Gespraech, Zwischenszene) ------------------------------
func _festgehalten(dt:float)->void:
	var v:=Vector3.ZERO
	if folge_ziel!=Vector3.INF:
		var d:=folge_ziel-global_position;d.y=0
		if d.length()<.12:folge_ziel=Vector3.INF;folge_fertig=true
		else:v=d.normalized()*minf(folge_tempo,d.length()*4.0);ziel_blick=atan2(-d.x,-d.z)
	hoehe_setzen(move_toward(geduckt,0.0,dt*4.0));var h:=Vector3(velocity.x,0,velocity.z).move_toward(v,10.0*dt);velocity=Vector3(h.x,velocity.y-SCHWERE*dt if not is_on_floor() else 0.0,h.z);dreh_tempo=7.0;dreh(dt);bewege(dt)
	fig.koerper.unten=0.0;fig.tempo_setzen(h.length(),geduckt);fig.ziele(0,0);fig.koerper.ziel_menge=0.0;fig.fern=1.0;schritte(dt,h.length())
# ---- Umgang mit Dingen ---------------------------------------------------
func _aufsammeln(dt:float)->void:
	_interakt_t-=dt
	if _interakt_t<=0.0:
		_interakt_t=.1;naechstes=Spiel.naechster_punkt(self) if (z==Z.FREI or z==Z.SCHWIMMEN or (z==Z.RAD and rad_v<2.2)) and not Eingabe.gesperrt else {};Spiel.hud.angebot(naechstes)
	if z in [Z.FREI,Z.RAD,Z.SCHWIMMEN] and not naechstes.is_empty() and Eingabe.eben("aktion"):
		if z==Z.RAD:absitzen()
		var n:=naechstes;naechstes={};Spiel.hud.angebot({});var cb:Callable=n.tu;if n.has("node") and is_instance_valid(n.node):schau((n.node as Node3D).global_position)
		cb.call()
