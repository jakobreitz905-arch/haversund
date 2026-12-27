class_name Figur extends Node3D
## Sichtbare Figur: Modell, Bewegungen, Blick, Blinzeln und Sprechen.
## Einfache Figuren (Passanten) nutzen nur den AnimationPlayer, Spieler und Gegner den Bewegungsbaum.
const Z:="res://figuren/"
const FRAUEN:=["Business_Female_01","Business_Female_02","Business_Female_03","Business_Female_04","Medical_Female_02","Medical_Female_03","Pilot_Female_01","Chef_Female_01","Construction_Female_01","Security_Female_01","Police_Female_02","Sports_Female_02"]
const OBEN:=["Bip01 Spine1","Bip01 Spine2","Bip01 Neck","Bip01 Head"]
static var _bib:={}
static var info:={}
static var _szenen:={}
var modell:="";var frau:=false;var bein:=.8
var sk:Skeleton3D;var netz:MeshInstance3D;var ap:AnimationPlayer;var baum:AnimationTree;var koerper:Koerperspiel
var fern:=1.0          # Entfernung zur Kamera, steuert die Haeufigkeit der Berechnung
var _rest:=0.0;var _n:=0;var _haende:={};var _lauf_v:PackedFloat32Array=[];var _lauf_t:PackedFloat32Array=[];var _raum_t:=0.0
var aktion_ende:=0.0
var _schatten:=true
static func vorbereiten()->void:
	if _bib.size()>0:return
	for k in ["m","f","k"]:
		_bib[k]=load(Z+"bewegung_%s.res"%k);info[k]=JSON.parse_string(FileAccess.get_file_as_string(Z+"bewegung_%s.json"%k))
static func szene(n:String)->PackedScene:
	if not _szenen.has(n):_szenen[n]=load(Z+n+".scn")
	return _szenen[n]
## Modelle im Hintergrund laden, damit es beim Erscheinen neuer Leute nicht ruckelt
static func vorladen(l:Array,baum_:SceneTree)->void:
	vorbereiten()
	# eins nach dem anderen: mehrere Ladefaeden koennen sich an gemeinsamen Shadern verklemmen
	for n in l:
		if _szenen.has(n) or not ResourceLoader.exists(Z+n+".scn"):continue
		if ResourceLoader.load_threaded_request(Z+n+".scn")!=OK:continue
		while ResourceLoader.load_threaded_get_status(Z+n+".scn")==ResourceLoader.THREAD_LOAD_IN_PROGRESS:await baum_.process_frame
		if ResourceLoader.load_threaded_get_status(Z+n+".scn")==ResourceLoader.THREAD_LOAD_LOADED:_szenen[n]=ResourceLoader.load_threaded_get(Z+n+".scn")
static func neu(n:String,mit_baum:=false)->Figur:
	var f:=Figur.new();f.lade(n,mit_baum);return f
func lade(n:String,mit_baum:=false)->void:
	vorbereiten();modell=n;frau=n.begins_with("Female") or n in FRAUEN;name=n
	var w:=szene(n).instantiate();sk=w.get_node("Skelett");w.remove_child(sk);sk.owner=null;w.free();add_child(sk);netz=sk.get_node("Koerper");bein=sk.motion_scale
	netz.visibility_range_end=170.0;netz.lod_bias=1.4;netz.layers=3 # Ebene 2 empfaengt das Filmlicht der Gespraeche
	ap=AnimationPlayer.new();ap.name="Spieler";ap.callback_mode_process=AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL;add_child(ap);ap.root_node=NodePath("..");ap.add_animation_library("g",_bib.f if frau else _bib.m);ap.add_animation_library("k",_bib.k)
	koerper=Koerperspiel.new();koerper.name="Koerperspiel";sk.add_child(koerper);koerper.einrichten(self)
	# sofort eine Haltung einnehmen: ohne laufende Bewegung stuende das Modell mit ausgebreiteten Armen da
	if mit_baum:_baum_bauen();baum.advance(.02)
	else:ap.play(voll(["stehen1","stehen2","stehen3"][randi()%3]));ap.advance(randf()*2.5)
## Alte Leute bekommen graues Haar
const ALT:={"Levke":.95,"Opa Tönnies":.9,"Kapitän Wobbe":.7}
func ergraue(name_:String)->void:
	if not ALT.has(name_) or has_meta("grau"):return
	set_meta("grau",true)
	for i in netz.mesh.get_surface_count():
		var n:=(netz.mesh as ArrayMesh).surface_get_name(i);if n!="kopf" and n!="haar":continue
		var m:=(netz.get_active_material(i) as ShaderMaterial).duplicate() as ShaderMaterial;if n=="kopf":m.set_shader_parameter("grau",ALT[name_])
		else:m.set_shader_parameter("haarfarbe",Vector4(.42,.41,.40,1.0));m.set_shader_parameter("dunkel",0.0)
		netz.set_surface_override_material(i,m)
func voll(n:String)->String:
	if (info.f if frau else info.m).has(n):return "g/"+n
	return ("k/"+n) if info.k.has(n) else "g/stehen2"
func inf(n:String)->Dictionary:
	var g:Dictionary=info.f if frau else info.m
	return g[n] if g.has(n) else info.k.get(n,{})
func laenge(n:String)->float:return float(inf(n).get("l",1.0))
# ---- einfacher Weg -------------------------------------------------------
func spiele(n:String,blend:=.25,tempo:=1.0,versatz:=-1.0)->void:
	var q:=voll(n)
	if ap.current_animation==q and inf(n).get("schleife",false):ap.speed_scale=tempo;return
	ap.speed_scale=tempo;ap.play(q,blend)
	if versatz>=0.0:ap.seek(versatz*laenge(n),true)
func geht(v:float,art:="gehen2",blend:=.3)->void:
	var i:=inf(art);spiele(art,blend,float(i.takt)*v/maxf(float(i.tempo)*bein,.1))
func fertig()->bool:return not ap.is_playing()
func _process(dt:float)->void:
	_rest+=dt;_n+=1
	var alle:=1 if fern<30.0 else (2 if fern<60.0 else (3 if fern<95.0 else 6))
	if (_n+int(get_instance_id()&7))%alle!=0:return
	var s:=_rest;_rest=0.0
	# Leute in der Ferne werfen keinen eigenen Schatten mehr: spart viele Zeichenaufrufe auf vollen Plaetzen
	var sw:=fern<float(Einstellungen.wert("weite"))*(.46 if _schatten else .42)
	if sw!=_schatten:_schatten=sw;netz.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON if sw else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if baum:_gang(s);baum.advance(s)
	else:ap.advance(s)
	if aktion_ende>0.0:aktion_ende=maxf(0.0,aktion_ende-s)
	_raum_t-=s
	if _raum_t<=0.0 and Welt.aktuell:_raum_t=.35;netz.set_instance_shader_parameter("raumlicht",Welt.aktuell.raumlicht(global_position+Vector3.UP))
var _ton:=Color.WHITE
func toenen(c:Color)->void:_ton=Color(c.r,c.g,c.b,_ton.a);netz.set_instance_shader_parameter("toenung",_ton)
## 0 = unsichtbar, 1 = ganz da (gerastert, damit Schatten und Licht stimmen)
func deckung(a:float)->void:
	_ton.a=a;netz.set_instance_shader_parameter("toenung",_ton)
## Nur ein Hauch: Dass ein Treffer sitzt, zeigen Koerper, Kamera und Klang
func blitz()->void:
	var t:=create_tween();t.tween_method(func(v):netz.set_instance_shader_parameter("treffer",v*.012/maxf(Zeit.belichtung*Zeit.anpassung,.5)),1.0,0.0,.3)
func hand(seite:="R",knochen:="Hand")->Node3D:
	var k:="Bip01 %s %s"%[seite,knochen] if knochen=="Hand" else knochen
	if _haende.has(k):return _haende[k]
	var a:=BoneAttachment3D.new();a.name=k.replace(" ","_");sk.add_child(a);a.bone_name=k
	var i:=Node3D.new();i.name="Griff";a.add_child(i)
	if knochen=="Hand":
		# Griff-Koordinaten: -Z zeigt in Fingerrichtung (Lauf), +Y zur Daumenseite
		var h:=sk.find_bone(k);var g:=sk.get_bone_global_rest(h);var o:=func(n:String)->Vector3:return sk.get_bone_global_rest(sk.find_bone("Bip01 %s %s"%[seite,n])).origin
		var vor:Vector3=(o.call("Finger2")-g.origin).normalized();var hoch:Vector3=(o.call("Finger1")-o.call("Finger4")).normalized();var b:=Basis.looking_at(vor,hoch)
		i.transform=Transform3D(g.basis.inverse()*b,g.basis.inverse()*(vor*.085+b.x*0.0-Vector3.UP*.02))
	_haende[k]=i;return i
# ---- Bewegungsbaum -------------------------------------------------------
func _anim(n:String)->AnimationNodeAnimation:
	var a:=AnimationNodeAnimation.new();a.animation=voll(n);return a
func _oben_filter(k:AnimationNode)->void:
	k.filter_enabled=true
	for b in sk.get_bone_count():
		var n:=sk.get_bone_name(b);var p:=b;var oben:=false
		while p>=0:
			if sk.get_bone_name(p)=="Bip01 Spine1":oben=true
			p=sk.get_bone_parent(p)
		if oben:k.set_filter_path(NodePath("Skelett:"+n),true)
func _baum_bauen()->void:
	var b:=AnimationNodeBlendTree.new();baum=AnimationTree.new();baum.name="Baum"
	var lauf:=AnimationNodeBlendSpace1D.new();lauf.min_space=0.0;lauf.max_space=8.0;lauf.sync_mode=AnimationNodeBlendSpace1D.SYNC_MODE_INDEPENDENT
	lauf.add_blend_point(_anim("stehen1"),0.0,-1,&"stehen");_lauf_v=[0.0];_lauf_t=[1.0]
	for n in ["langsam","gehen2","joggen","laufen","sprint"]:
		var i:=inf(n);var v:=float(i.tempo)*bein;lauf.add_blend_point(_anim(n),v,-1,StringName(n));_lauf_v.append(v);_lauf_t.append(float(i.takt))
	b.add_node("lauf",lauf);b.add_node("lauf_takt",AnimationNodeTimeScale.new());b.connect_node("lauf_takt",0,"lauf")
	var duck:=AnimationNodeBlendSpace1D.new();duck.min_space=0.0;duck.max_space=1.0;duck.sync_mode=AnimationNodeBlendSpace1D.SYNC_MODE_INDEPENDENT;duck.add_blend_point(_anim("duck_ruhe"),0.0,-1,&"ruhe");duck.add_blend_point(_anim("duck_geh"),1.0,-1,&"geh")
	b.add_node("duck",duck);b.add_node("duck_takt",AnimationNodeTimeScale.new());b.connect_node("duck_takt",0,"duck")
	b.add_node("haltung",AnimationNodeBlend2.new());b.connect_node("haltung",0,"lauf_takt");b.connect_node("haltung",1,"duck_takt")
	var ziel:=AnimationNodeBlendSpace1D.new();ziel.min_space=-1.0;ziel.max_space=1.0;ziel.add_blend_point(_anim("pistole_tief"),-1.0,-1,&"tief");ziel.add_blend_point(_anim("pistole_ziel"),0.0,-1,&"mitte");ziel.add_blend_point(_anim("pistole_hoch"),1.0,-1,&"hoch")
	b.add_node("ziel",ziel);var wf:=AnimationNodeBlend2.new();_oben_filter(wf);b.add_node("waffe",wf);b.connect_node("waffe",0,"haltung");b.connect_node("waffe",1,"ziel")
	b.add_node("tun_anim",_anim("schlag1"));b.add_node("tun_takt",AnimationNodeTimeScale.new());b.connect_node("tun_takt",0,"tun_anim");var tun:=AnimationNodeOneShot.new();_oben_filter(tun);tun.fadein_time=.10;tun.fadeout_time=.22;b.add_node("tun",tun);b.connect_node("tun",0,"waffe");b.connect_node("tun",1,"tun_takt")
	var zu:=AnimationNodeTransition.new();zu.xfade_time=.25;zu.input_count=2;b.add_node("zustand",zu);zu.set_input_name(0,"normal");zu.set_input_name(1,"a");zu.add_input("b");zu.set_input_reset(1,true);zu.set_input_reset(2,true);zu.set_input_reset(0,false)
	b.add_node("a_anim",_anim("sprung_luft"));b.add_node("b_anim",_anim("schwimmen"));b.connect_node("zustand",0,"tun");b.add_node("a_takt",AnimationNodeTimeScale.new());b.add_node("b_takt",AnimationNodeTimeScale.new());b.connect_node("a_takt",0,"a_anim");b.connect_node("b_takt",0,"b_anim");b.connect_node("zustand",1,"a_takt");b.connect_node("zustand",2,"b_takt")
	b.add_node("ganz_anim",_anim("rolle"));b.add_node("ganz_takt",AnimationNodeTimeScale.new());b.connect_node("ganz_takt",0,"ganz_anim");var ganz:=AnimationNodeOneShot.new();ganz.fadein_time=.10;ganz.fadeout_time=.25;b.add_node("ganz",ganz);b.connect_node("ganz",0,"zustand");b.connect_node("ganz",1,"ganz_takt")
	b.connect_node("output",0,"ganz")
	baum.tree_root=b;add_child(baum);baum.anim_player=NodePath("../Spieler");baum.root_node=NodePath("..");baum.callback_mode_process=AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL;baum.active=true
var _zustand:="normal";var _z_slot:="a"
## Ganzkoerper-Zustand (Schwimmen, Fahren, Fallen, Sitzen, Tod); "" = normal
func zustand(n:String,blend:=.25)->void:
	if n=="":n="normal"
	if n==_zustand:return
	_zustand=n;var t:AnimationNodeTransition=(baum.tree_root as AnimationNodeBlendTree).get_node("zustand");t.xfade_time=0.0;koerper.uebergang(blend+.12)   # hart umschalten, die Traegheit im Koerper glaettet
	if n=="normal":baum.set("parameters/zustand/transition_request","normal");return
	_z_slot="b" if _z_slot=="a" else "a";((baum.tree_root as AnimationNodeBlendTree).get_node(_z_slot+"_anim") as AnimationNodeAnimation).animation=voll(n);baum.set("parameters/%s_takt/scale"%_z_slot,1.0);baum.set("parameters/zustand/transition_request",_z_slot)
func zustand_takt(s:float)->void:baum.set("parameters/%s_takt/scale"%_z_slot,s)
## Stelle in der laufenden Ganzkoerper-Bewegung (0..1)
func zustand_stelle()->float:var p=baum.get("parameters/%s_anim/current_position"%_z_slot);return fposmod(float(p),laenge(_zustand))/maxf(laenge(_zustand),.01) if p!=null else 0.0
## Tempo, Hocke und Laufrichtung der Beine. Die Werte laufen weich nach (_gang), damit Losgehen und Anhalten nicht umspringen
var _vz:=0.0;var _va:=0.0;var _gz:=0.0;var _ga:=0.0;var _rueck:=1.0;var luft_takt:=1.0
func tempo_setzen(v:float,geduckt:float,rueck:=1.0)->void:_vz=v;_gz=geduckt;_rueck=rueck
func _gang(dt:float)->void:
	_va=lerpf(_va,_vz,1.0-exp(-dt*(14.0 if _vz>_va else 9.0)));if absf(_va-_vz)<.02:_va=_vz
	_ga=move_toward(lerpf(_ga,_gz,1.0-exp(-dt*7.0)),_gz,dt*.4);var v:=_va
	baum.set("parameters/lauf/blend_position",v);var t:=1.0
	for i in _lauf_v.size()-1:
		if v>=_lauf_v[i] and (v<_lauf_v[i+1] or i==_lauf_v.size()-2):
			var f:=clampf((v-_lauf_v[i])/(_lauf_v[i+1]-_lauf_v[i]),0.0,1.0);t=lerpf(_lauf_t[i],_lauf_t[i+1],f)
			if i==0:t=lerpf(1.0,_lauf_t[1],f)
			if i==_lauf_v.size()-2 and v>_lauf_v[i+1]:t*=v/_lauf_v[i+1]
	if _va>.35 and _vz>.35:t*=clampf(_vz/_va,.6,1.8)   # Schrittfolge nach dem echten Tempo, nicht nach dem nachlaufenden
	baum.set("parameters/lauf_takt/scale",t*_rueck*luft_takt);baum.set("parameters/haltung/blend_amount",_ga);baum.set("parameters/duck/blend_position",clampf(v/.7,0.0,1.0));baum.set("parameters/duck_takt/scale",(clampf(v/.95,.35,1.9) if v>.2 else 1.0)*_rueck)
func ziele(menge:float,neig:float)->void:
	baum.set("parameters/waffe/blend_amount",menge);baum.set("parameters/ziel/blend_position",clampf(neig,-1.0,1.0))
## Einmalige Aktion; ganz=true bewegt den ganzen Koerper, sonst nur den Oberkoerper
func tu(n:String,tempo:=1.0,ganz:=false,start:=0.0,aus:=.22)->float:
	var b:AnimationNodeBlendTree=baum.tree_root;var k:="ganz" if ganz else "tun";var a:AnimationNodeAnimation=b.get_node(k+"_anim");a.animation=voll(n);a.use_custom_timeline=start>0.0
	if start>0.0:a.start_offset=start;a.timeline_length=laenge(n)-start;a.loop_mode=Animation.LOOP_NONE
	(b.get_node(k) as AnimationNodeOneShot).fadeout_time=aus
	if ganz:koerper.uebergang(.22)
	baum.set("parameters/%s_takt/scale"%k,tempo);baum.set("parameters/%s/request"%k,AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE);aktion_ende=(laenge(n)-start)/tempo;return aktion_ende
func brich_ab(ganz:=false)->void:baum.set("parameters/%s/request"%("ganz" if ganz else "tun"),AnimationNodeOneShot.ONE_SHOT_REQUEST_FADE_OUT)
