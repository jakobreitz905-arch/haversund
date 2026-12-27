class_name Fahrzeug extends RigidBody3D
## Einfaches, griffiges Fahrmodell: vier Radstrahlen mit Federung, Seitenhalt und Handbremse.
## Verkehrsautos folgen starr ihrer Spur (frei=false), bis sie angestossen oder gestohlen werden.
signal rammt(o:Object,v:float)
const LACK:=[Color(.23,.022,.018),Color(.022,.065,.16),Color(.035,.12,.09),Color(.42,.39,.33),Color(.035,.035,.04),Color(.34,.20,.04),Color(.15,.18,.20),Color(.50,.48,.44),Color(.12,.025,.032),Color(.075,.17,.23)]
static var typen:={}
var art:="kombi";var d:Dictionary;var modell:Node3D;var karosse:MeshInstance3D;var raeder:Array[MeshInstance3D]=[]
var gas:=0.0;var lenk:=0.0;var hand:=false;var _lw:=0.0;var fahrer:Node3D=null;var licht_an:=false;var _brems:=false
## Grundwerte je Modell: [Kraft, Hoechsttempo, Griff]
const TYP:={"klein":[5000.0,28.0,1.0],"limousine":[6100.0,34.0,1.02],"lieferwagen":[6000.0,27.0,.95],"flitzer":[8300.0,45.0,1.16],"gelaende":[7300.0,31.0,1.10],"oldtimer":[5300.0,29.0,.94]}
var griff:=1.0;var bremse_f:=1.0
var leben:=100.0;var robust:=1.0;var frei:=true;var boden_raeder:=0;var v_max:=31.0;var kraft:=5600.0;var sirene:=false;var blaulicht:=false
var _rad_dreh:=0.0;var _feder:=[0.0,0.0,0.0,0.0];var _alt_v:=Vector3.ZERO;var _t:=0.0;var _motor:AudioStreamPlayer3D;var _quietsch:AudioStreamPlayer3D;var _sir:AudioStreamPlayer3D;var _strahl:Array[SpotLight3D]=[];var _quer:=0.0
var gehoert_spieler:=false;var verkehr:Dictionary={};var blinker:=0;var _rauch_t:=0.0;var insasse:Figur;var gestohlen:=false;var _krach:=0.0;var ruhig:=0.0
static func neu(a:String,farbe:=-1)->Fahrzeug:
	if typen.is_empty():
		for t in Welt.aktuell.daten.fahrzeuge:typen[t.name]=t
	var f:=Fahrzeug.new();f.art=a;f.d=typen[a];f._bauen(farbe);return f
func _bauen(farbe:int)->void:
	name="Auto_"+art;mass=1650.0 if art in ["lieferwagen","rolvering","rettung","feuerwehr"] else 1200.0;collision_layer=4;collision_mask=1|2|4|8;center_of_mass_mode=RigidBody3D.CENTER_OF_MASS_MODE_CUSTOM;center_of_mass=Vector3(0,.42,0);gravity_scale=1.35;linear_damp=.03;angular_damp=.9;contact_monitor=true;max_contacts_reported=4;can_sleep=true
	if TYP.has(art):kraft=TYP[art][0];v_max=TYP[art][1];griff=TYP[art][2]
	var pm:=PhysicsMaterial.new();pm.friction=.25;pm.bounce=.12;physics_material_override=pm
	var W:=float(d.W);var L:=float(d.L);var h:=float(d.h);var k:=CollisionShape3D.new();k.shape=_huelle(W,L);k.position=Vector3(0,.62,0);add_child(k)
	var k2:=CollisionShape3D.new();var b2:=BoxShape3D.new();b2.size=Vector3(W*1.6,h-.9,L*(.86 if h>1.8 else .52));k2.shape=b2;k2.position=Vector3(0,.9+(h-.9)*.5,(.0 if h>1.8 else .22));add_child(k2)
	modell=Node3D.new();modell.name="Modell";modell.rotation.y=PI;add_child(modell);karosse=MeshInstance3D.new();karosse.mesh=load("res://stadt/vorlagen/auto_%s.res"%art);karosse.visibility_range_end=320.0;modell.add_child(karosse)
	var c:Color=LACK[(farbe if farbe>=0 else randi())%LACK.size()]
	if art=="taxi":c=Color(.46,.29,.025)
	elif art=="wache":c=Color(.02,.05,.13)
	elif art=="rettung":c=Color(.62,.60,.54)
	elif art=="feuerwehr":c=Color(.36,.018,.014)
	elif art=="rolvering":c=Color(.03,.10,.12)
	karosse.set_instance_shader_parameter("lack",c.linear_to_srgb());karosse.set_instance_shader_parameter("schmutz",randf_range(.05,.45));karosse.set_instance_shader_parameter("lichter",Vector4.ZERO)
	for i in 4:
		var m:=MeshInstance3D.new();m.mesh=load("res://stadt/vorlagen/autorad.res");m.scale=Vector3.ONE*(float(d.rr)/.32);m.visibility_range_end=90.0;modell.add_child(m);raeder.append(m);m.position=Vector3((W-.10)*(1.0 if i%2==0 else -1.0),float(d.rr),float(d.radV) if i<2 else float(d.radH));if i%2==1:m.rotation.y=PI
	body_entered.connect(_beruehrt);karosse.lod_bias=1.8;tree_entered.connect(Uebergang.neu.bind(self),CONNECT_ONE_SHOT|CONNECT_DEFERRED)
func _ready()->void:_rad_bilder(0.0)
# ---- Insassen ------------------------------------------------------------
var mitfahrer:Array[Figur]=[]
# ---- Vordertueren: eigenes Netz nur, solange eine Tuer offen ist --------------------
var _tueren:Array[MeshInstance3D]=[];var _tz:=[0.0,0.0];var _tw:=[0.0,0.0]
static var _tuernetze:={}
func hat_tueren()->bool:return ResourceLoader.exists("res://stadt/vorlagen/auto_%s_o.res"%art)
## seite: 0 Fahrer (links), 1 Beifahrer
func tuer(seite:int,auf:bool)->void:
	if not hat_tueren():return
	_tz[seite]=1.0 if auf else 0.0
	if _tueren.is_empty():
		if not auf:return
		if not _tuernetze.has(art):_tuernetze[art]=[karosse.mesh,load("res://stadt/vorlagen/auto_%s_o.res"%art),load("res://stadt/vorlagen/auto_%s_tl.res"%art),load("res://stadt/vorlagen/auto_%s_tr.res"%art)]
		karosse.mesh=_tuernetze[art][1]
		for i in 2:
			var m:=MeshInstance3D.new();m.mesh=_tuernetze[art][2+i];modell.add_child(m);_tueren.append(m)
			for n in ["lack","schmutz","bruch"]+BEULE:var w:Variant=karosse.get_instance_shader_parameter(n);if w!=null:m.set_instance_shader_parameter(n,w)
	Ton.spiele3d("autotuer",global_position+Vector3.UP,-3.0 if auf else -1.0,1.12 if auf else .92)
func _tueren_takt(dt:float)->void:
	if _tueren.is_empty():return
	var zu:=true
	for i in 2:
		_tw[i]=lerpf(_tw[i],_tz[i],1.0-exp(-dt*(9.0 if _tz[i]>0.0 else 13.0)));if _tw[i]<.012 and _tz[i]<=0.0:_tw[i]=0.0
		if _tw[i]>0.0 or _tz[i]>0.0:zu=false
		var s:=1.0 if i==0 else -1.0;var a:=Vector3(s*float(d.W)*.95,0,float((d.tuer as Array)[0]));var b:=Basis(Vector3.UP,-s*_tw[i]*1.12);_tueren[i].transform=Transform3D(b,a-b*a)
	if zu:
		for m in _tueren:m.queue_free()
		_tueren.clear();karosse.mesh=_tuernetze[art][0]
## Stelle neben der Tuer, an der man einsteigt, und der Griff (Welt)
func tuer_platz(seite:int)->Vector3:var z:=float((d.tuer as Array)[1])-.05;return global_transform*Vector3((-1.0 if seite==0 else 1.0)*(float(d.W)+.50),0,-z)
func tuer_griff(seite:int)->Vector3:var z:=float((d.tuer as Array)[1])+.17;return global_transform*Vector3((-1.0 if seite==0 else 1.0)*(float(d.W)+.03),.86,-z)
func sitz_platz(fg:Figur,seite:int)->Transform3D:return global_transform*Transform3D(Basis(),platz(fg,seite))
func _process(dt:float)->void:_tueren_takt(dt)
func _rad_z()->float:return float((d.sitz as Array)[2])+(.79 if float(d.h)>1.8 else .52)
## Platz einer Figur im Auto (0 Fahrer, 1 Beifahrer, 2 und 3 hinten): Arme erreichen das Lenkrad, der Kopf bleibt unter dem Dach
func platz(f:Figur,i:=0)->Vector3:
	var kopf:=(1.15 if f.frau else 1.21)+(.05 if f.modell.begins_with("Police") else 0.0);var z:=_rad_z()-.345 if i<2 else float((d.sitz as Array)[2])-.82
	return Vector3(-.38 if i%2==0 else .38,minf(.06,float(d.h)-.285-kopf),-z)
func sitz()->Transform3D:
	var t:=get_global_transform_interpolated() if Engine.is_in_physics_frame()==false else global_transform
	return t*Transform3D(Basis(),platz(fahrer.fig if fahrer is Mensch else insasse))
## Griffpunkt der Hand am Lenkrad (-1 links, 1 rechts), im Raum des Autos
func lenkrad(s:float)->Vector3:
	var w:=clampf(-_lw*2.4,-1.0,1.0)+(PI*.14 if s>0 else PI*.86);return Vector3(-.375,.86,-_rad_z())+Vector3(cos(w)*.165,sin(w)*.155+.015,-sin(w)*.07+.075)
func _haende()->void:
	var f:Figur=(fahrer as Mensch).fig if fahrer is Mensch else insasse
	if f and is_instance_valid(f) and f.fern<45.0 and not (fahrer is Spieler and (fahrer as Spieler).zielt):var k:=f.koerper;k.hand_bezug=self;k.hand_l=lenkrad(-1.0);k.hand_r=lenkrad(1.0);k.hand_menge=1.0;k.neigung=lerpf(k.neigung,clampf(_lw*absf(_alt_v.length())*.012,-.10,.10),.1)
## Fuesse ueber dem Wagenboden halten
static func fuesse_hoch(k:Koerperspiel)->void:k.in_luft=true;k.fuss_menge=1.0;k.fuss_l=.15;k.fuss_r=.15
func setz_hinein(f:Figur,i:int)->void:
	fuesse_hoch(f.koerper)
	f.position=platz(f,i);add_child(f);f.spiele("fahren",0.0,1.0,randf());f.netz.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if i==0:insasse=f;_haende();return
	mitfahrer.append(f);var k:=f.koerper;var p:=f.position;k.hand_bezug=self;k.hand_l=p+Vector3(-.13,.67,-.27);k.hand_r=p+Vector3(.12,.67,-.29);k.hand_menge=1.0
## Mitfahrer der Geschichte: bleibt sitzen, auch wenn die Spielfigur ein- oder aussteigt
var gast:Figur
func fahrgast(modell:String)->void:gast=Figur.neu(modell);setz_hinein(gast,1)
func leeren(alle:=true)->void:
	if insasse and is_instance_valid(insasse):insasse.queue_free()
	insasse=null
	for m in mitfahrer:if is_instance_valid(m) and (alle or m!=gast):m.queue_free()
	mitfahrer.clear()
	if not alle and is_instance_valid(gast):mitfahrer.append(gast)
	else:gast=null
func ausstieg()->Vector3:
	var sp:=get_world_3d().direct_space_state;var W:=float(d.W)
	for p:Vector3 in [Vector3(-W-.55,0,-.2),Vector3(W+.55,0,-.2),Vector3(-W-.55,0,1.2),Vector3(W+.55,0,1.2),Vector3(0,0,-float(d.L)*.5-.6),Vector3(0,0,float(d.L)*.5+.6)]:
		var w:=global_transform*p;w.y=global_position.y
		var h:=sp.intersect_ray(PhysicsRayQueryParameters3D.create(w+Vector3.UP*1.6,w+Vector3.DOWN*1.2,1))
		if h.is_empty():continue
		var q:=PhysicsShapeQueryParameters3D.new();var c:=CapsuleShape3D.new();c.radius=.26;c.height=1.6;q.shape=c;q.transform=Transform3D(Basis(),h.position+Vector3.UP*.92);q.collision_mask=1|4;q.exclude=[get_rid()]
		if sp.intersect_shape(q,1).is_empty():return h.position+Vector3.UP*.03
	return global_position+Vector3.UP*(float(d.h)+.1)
## Unterteil mit abgeschraegten Ecken: das Auto gleitet an Laternen und Mauerkanten ab, statt haengenzubleiben
static func _huelle(W:float,L:float)->ConvexPolygonShape3D:
	var pk:PackedVector3Array=[]
	for y in [-.31,.31]:
		for z in [-1.0,1.0]:
			for x in [-1.0,1.0]:pk.append(Vector3(x*(W-.42),y,z*L*.5));pk.append(Vector3(x*(W-.14),y,z*(L*.5-.30)));pk.append(Vector3(x*W,y,z*(L*.5-.85)))
	var c:=ConvexPolygonShape3D.new();c.points=pk;return c
# ---- Schaeden ------------------------------------------------------------
## Vier Beulen je Auto; der Shader drueckt das Blech dort ein und zerkratzt den Lack (shader/beulen.gdshaderinc)
const BEULE:=["beule_a","beule_b","beule_c","beule_d"]
var beulen:Array[Vector4]=[];var bruch:=0.0;var platt:=[false,false,false,false];var _brand:=-1.0;var _flammen:Array[Node3D]=[];var ausgebrannt:=false
func beule(ort:Vector3,tiefe:float)->void:
	var p:=karosse.global_transform.affine_inverse()*ort;p=p.clamp(Vector3(-float(d.W),.25,-float(d.L)*.5),Vector3(float(d.W),float(d.h),float(d.L)*.5));var n:=-1
	for i in beulen.size():if Vector3(beulen[i].x,beulen[i].y,beulen[i].z).distance_to(p)<.6:n=i
	if n>=0:beulen[n].w=minf(beulen[n].w+tiefe*.6,.34)
	elif beulen.size()<4:n=beulen.size();beulen.append(Vector4(p.x,p.y,p.z,minf(tiefe,.34)))
	else:
		n=0;for i in 4:if beulen[i].w<beulen[n].w:n=i
		if beulen[n].w>tiefe:return
		beulen[n]=Vector4(p.x,p.y,p.z,minf(tiefe,.34))
	karosse.set_instance_shader_parameter(BEULE[n],beulen[n])
func glas(m:float)->void:
	if bruch<.95 and bruch+m>=.95:Ton.spiele3d("glasbruch",global_position+Vector3.UP,-2.0,randf_range(.95,1.1),60.0);Wirkung.splitter(global_position+Vector3.UP*1.1)
	bruch=minf(1.0,bruch+m);karosse.set_instance_shader_parameter("bruch",bruch)
## Stelle der Karosserie, die in Richtung ri (Welt) zeigt
func _seite_bei(ri:Vector3)->Vector3:
	var l:=global_basis.inverse()*ri;l.y=0;if l.length()<.01:return global_position+Vector3.UP*.7
	l=l.normalized();var t:=minf(float(d.W)/maxf(absf(l.x),.001),float(d.L)*.5/maxf(absf(l.z),.001));return global_transform*(l*t+Vector3.UP*randf_range(.5,.85))
func reparieren()->void:
	leben=100.0;beulen.clear();bruch=0.0;platt=[false,false,false,false];_brand=-1.0;_flammen_weg();karosse.set_instance_shader_parameter("bruch",0.0)
	for b in BEULE:karosse.set_instance_shader_parameter(b,Vector4.ZERO)
func _flammen_weg()->void:
	for f in _flammen:if is_instance_valid(f):f.queue_free()
	_flammen.clear()
## Bei null Leben brennt der Motor, nach ein paar Sekunden verpufft der Tank
func _brennen(dt:float)->void:
	if _nass_t>0.0:_flammen_weg();_brand=-1.0;return
	if _brand<0.0:
		_brand=5.0;Ton.spiele3d("krach",global_position,-6.0,.6,60.0)
		for x in [-.3,.3]:var f:=Szenen.flamme(.8);add_child(f);f.position=Vector3(x,.92,-float(d.L)*.36);_flammen.append(f)
		if fahrer is Spieler:Spiel.hud.hinweis("Der Wagen brennt! {aktion} zum Aussteigen!",3.5)
		if insasse and not has_meta("auftrag"):Spiel.verkehr.raus(self,true)
		Spiel.leute.schreck(global_position,14.0)
	if has_meta("auftrag"):return   # Was mit Autos der Auftraege geschieht, bestimmt die Geschichte
	_brand-=dt
	if _brand<=0.0:_verpuffen()
var _aus_t:=0.0
func _verpuffen()->void:
	ausgebrannt=true;_aus_t=_t+25.0;remove_meta("fest");var selbst:Node=fahrer;_flammen_weg();var o:=global_position+Vector3.UP*.7
	if fahrer is Spieler:var s:=fahrer as Spieler;s.aussteigen(true);s.schaden(70.0,self,"explosion",o)
	Ton.spiele3d("donner",o,6.0,1.5,200.0);Ton.spiele3d("krach",o,4.0,.55,160.0);Wirkung.explosion(o);Spiel.laerm.emit(o,60.0,self);frei=true;freeze=false;sleeping=false;verkehr={}
	apply_central_impulse(Vector3.UP*mass*5.2);apply_torque_impulse(Vector3(randf_range(-1,1),0,randf_range(-1,1))*mass*1.6)
	karosse.set_instance_shader_parameter("lack",Color(.02,.018,.016));karosse.set_instance_shader_parameter("schmutz",1.0);bruch=.9;glas(1.0);licht_an=false;blaulicht=false;sirene_an(false)
	for i in 4:platt[i]=true;beule(global_transform*Vector3((-1.0 if i%2==0 else 1.0)*float(d.W),.7,(-1.0 if i<2 else 1.0)*float(d.L)*.4),.3)
	for g:String in ["leute","gegner","spieler"]:
		for m in get_tree().get_nodes_in_group(g):
			if m==selbst:continue
			var e:float=(m as Node3D).global_position.distance_to(o);if e<6.5 and m.has_method("schaden"):m.schaden(95.0*(1.0-e/6.5)+8.0,self,"explosion",o)
	for a in Spiel.verkehr.autos:
		if a==self or not is_instance_valid(a):continue
		var e:=(a as Fahrzeug).global_position-global_position;if e.length()<6.5:a.befreien();a.schaden(110.0,self,"explosion",o);a.apply_central_impulse((e.normalized()+Vector3.UP*.4)*a.mass*3.0)
	var k:=Spiel.kamera;if k and k.c.global_position.distance_to(o)<45.0:k.ruck(clampf(1.1-k.c.global_position.distance_to(o)/45.0,.2,.9))
func befreien()->void:
	if frei:return
	frei=true;freeze=false;verkehr={};var v:=_alt_v;linear_velocity=v;sleeping=false
func starr()->void:frei=false;freeze_mode=RigidBody3D.FREEZE_MODE_KINEMATIC;freeze=true
func fahrer_rein(s:Node3D)->void:
	fahrer=s;befreien();gehoert_spieler=true;ruhig=0.0
	leeren(false);licht_an=Zeit.lampen>.02;_toene();Ton.spiele3d("autotuer",global_position,-3.0)
	if _strahl.is_empty():
		for s2 in [-1.0,1.0]:var l:=SpotLight3D.new();l.position=Vector3(s2*.6,.66,-float(d.L)*.5+.1);l.rotation.x=-.07;l.spot_range=34.0;l.spot_angle=32.0;l.spot_attenuation=1.2;l.light_color=Color(1,.92,.76);l.light_energy=.07;l.shadow_enabled=false;add_child(l);_strahl.append(l)
func fahrer_raus()->void:
	fahrer=null;gas=0.0;hand=false;lenk=0.0;licht_an=false;Ton.spiele3d("autotuer",global_position,-3.0)
	if _motor:_motor.stop()
	if _quietsch:_quietsch.stop()
func _toene()->void:
	if _motor==null and Ton.hat("motor"):_motor=Ton.schleife("motor",self,-8.0,70.0);_quietsch=Ton.schleife("reifen",self,-60.0,50.0)
	if _motor and not _motor.playing:_motor.play();_quietsch.play()
func hupen()->void:Ton.spiele3d("hupe",global_position+Vector3.UP,0.0,1.0 if art!="lieferwagen" else .8,80.0);Spiel.laerm.emit(global_position,25.0,self)
func sirene_an(ja:bool)->void:
	blaulicht=ja;sirene=ja
	if ja and _sir==null:_sir=Ton.schleife("sirene",self,-4.0,160.0)
	if _sir:
		if ja and not _sir.playing:_sir.play()
		elif not ja:_sir.stop()
func steuern(g:float,l:float,h:bool)->void:gas=g if leben>0.0 else 0.0;lenk=l;hand=h
func tacho()->float:return absf(linear_velocity.dot(-global_basis.z))*3.6
func _physics_process(dt:float)->void:
	_t+=dt;_krach=maxf(0.0,_krach-dt)
	if not frei:return
	# Eingeklemmte Autos wuerde die Physik herausschleudern: kein Stoss beschleunigt in einem Schritt staerker als ein Zusammenprall
	var gz:=minf(_alt_v.length()+12.0,44.0);if linear_velocity.length()>gz:linear_velocity=linear_velocity.normalized()*gz
	if angular_velocity.length()>7.0:angular_velocity=angular_velocity.normalized()*7.0
	var t:=global_transform;var up:=t.basis.y;var vor:=-t.basis.z;var re:=t.basis.x;var v:=linear_velocity;var vf:=v.dot(vor);var sp:=get_world_3d().direct_space_state
	if fahrer==null and verkehr.is_empty():
		hand=true;gas=0.0
		if v.length()<.15 and angular_velocity.length()<.1:ruhig+=dt
		else:ruhig=0.0
		if ruhig>1.5 and (leben>0.0 or ausgebrannt):sleeping=true;_rad_bilder(dt);return
	var max_l:=lerpf(.62,.13,clampf(absf(vf)/28.0,0.0,1.0));_lw=lerpf(_lw,lenk*max_l,1.0-exp(-dt*(7.0 if absf(lenk)>.05 else 10.0)))
	var rr:=float(d.rr);var W:=float(d.W)-.12;var feder_l:=.30;boden_raeder=0;_quer=0.0;var last:=mass*9.8*1.35*.25;var rueck:=gas<-.05 and vf<.6;var bremse:=(gas<-.05 and vf>.6) or (gas>.05 and vf<-.6);_brems=bremse or (hand and absf(vf)>.5)
	var fk:Faehigkeiten=(fahrer as Spieler).koennen if fahrer is Spieler else null;var nass:=(1.0-.16*Zeit.nass)*griff*(fk.griff() if fk else 1.0);var zug:=0.0
	if not bremse and not hand:
		if gas>0.05:zug=gas*kraft*(fk.zug() if fk else 1.0)*clampf(1.12-vf/v_max,0.0,1.0)
		elif rueck:zug=gas*kraft*.7*clampf(1.0+vf/9.0,0.0,1.0)
	for i in 4:
		var lp:=Vector3(W*(-1.0 if i%2==0 else 1.0),rr+.2032,-float(d.radV) if i<2 else -float(d.radH));var p:=t*lp;var laenge:=feder_l+rr
		var q:=PhysicsRayQueryParameters3D.create(p,p-up*(laenge+.06),1,[get_rid()]);var h:=sp.intersect_ray(q)
		if h.is_empty():_feder[i]=lerpf(_feder[i],-.05,.2);continue
		boden_raeder+=1;var dl:float=(p-(h.position as Vector3)).dot(up);var druck:=clampf((laenge-dl)/feder_l,0.0,1.4);var arm:Vector3=h.position-t.origin;var pv:=v+angular_velocity.cross(arm);var n:Vector3=h.normal
		_feder[i]=lerpf(_feder[i],druck*feder_l,.5)
		var fn:=clampf(druck*last*3.1-pv.dot(up)*mass*1.9,0.0,last*4.2);apply_force(up*fn,arm)
		var rv:=vor;var rs:=re
		if i<2:rv=vor.rotated(up,-_lw);rs=re.rotated(up,-_lw)
		rv=(rv-n*rv.dot(n)).normalized();rs=(rs-n*rs.dot(n)).normalized();var vs:=pv.dot(rs);var vl:=pv.dot(rv)
		var mu:=1.32*(.55 if platt[i] else 1.0)*nass*(.42 if hand and i>=2 else 1.0)*(1.06 if i>=2 else .98);var fs:=clampf(-vs*mass*.25/dt*.55,-mu*maxf(fn,last*.4),mu*maxf(fn,last*.4));_quer=maxf(_quer,absf(vs))
		var fl:=0.0
		if zug!=0.0:fl=zug*(.5 if i>=2 else .0)
		if bremse:fl-=signf(vl)*minf(absf(vl)*mass*.25/dt*.5,2600.0*absf(gas)*nass*bremse_f)
		if hand and i>=2:fl-=signf(vl)*minf(absf(vl)*mass*.25/dt*.5,2400.0)
		if zug==0.0 and not bremse:fl-=vl*(38.0 if fahrer!=null or not verkehr.is_empty() else 260.0)
		# Angriffspunkt leicht angehoben: das Auto wankt, kippt aber nicht
		var an:=arm+up*(.30)
		apply_force(rs*fs+rv*fl,an)
	if boden_raeder==0:
		apply_torque(Vector3(0,-lenk*mass*1.2,0)+re*(gas*mass*-.6))
		if up.y<.4 and v.length()<1.5:_umdrehen(dt)
	else:
		apply_central_force(-up*absf(vf)*22.0)
		if up.y<.5 and v.length()<1.0:_umdrehen(dt)
	if global_position.y<-.2:_im_wasser(dt)
	if fahrer is Spieler and absf(gas)>.1 and absf(vf)<3.0:_weg_da(vor*signf(gas))
	if vf>6.0 and (fahrer is Spieler or verkehr.has("ki")):_spring_da(vor,vf,dt)
	_rad_dreh+=vf*dt/rr;_rad_bilder(dt);_ton(dt,vf);_alt_v=v
	if leben<=0.0 and not ausgebrannt:_brennen(dt)
	if leben<45.0 and (not ausgebrannt or _t<_aus_t):
		_rauch_t-=dt
		if _rauch_t<=0.0:_rauch_t=.25+leben*.012;Wirkung.rauch(global_position+vor*(float(d.L)*.40)+up*.95)
var _weg_t:=0.0
## Leute dicht vor dem anfahrenden Auto bitten, zur Seite zu gehen (sonst stuenden sie wie eine Wand)
func _weg_da(vor:Vector3)->void:
	_weg_t-=get_physics_process_delta_time()
	if _weg_t>0.0:return
	_weg_t=.1;var o:=global_position+vor*(float(d.L)*.5+.7)
	for l in get_tree().get_nodes_in_group("leute"):
		if l.has_method("weiche") and absf(l.global_position.y-global_position.y)<1.5 and Vector2(l.global_position.x-o.x,l.global_position.z-o.z).length()<float(d.W)+.9:l.weiche(self,vor)
## Wer in der Bahn eines schnellen Wagens steht, hechtet zur Seite, solange noch Zeit ist
func _spring_da(vor:Vector3,vf:float,dt:float)->void:
	_weg_t-=dt
	if _weg_t>0.0:return
	_weg_t=.08;var inv:=global_transform.affine_inverse();var weit:=float(d.L)*.5+minf(vf*1.05,24.0);var W:=float(d.W)+.55
	for l in get_tree().get_nodes_in_group("leute"):
		if not l.has_method("springe") or absf(l.global_position.y-global_position.y)>2.0:continue
		var p:Vector3=inv*l.global_position;var zu:=clampf((-p.z-float(d.L)*.5)/vf,0.0,1.2);var quer:=p.x-lenk*zu*zu*vf*.35
		if -p.z>0.0 and -p.z<weit and absf(quer)<W:l.springe(self,vor,zu)
var _um:=0.0
func _umdrehen(dt:float)->void:
	_um+=dt
	if _um>1.6:_um=0.0;var g:=atan2(global_basis.z.x,global_basis.z.z);global_transform=Transform3D(Basis(Vector3.UP,g),global_position+Vector3.UP*.9);linear_velocity=Vector3.ZERO;angular_velocity=Vector3.ZERO;reset_physics_interpolation()
func _im_wasser(dt:float)->void:
	if _nass_t==0.0:Ton.spiele3d("platsch",global_position,4.0,.7);Wirkung.spritzer(Vector3(global_position.x,.1,global_position.z),1.0)
	_nass_t+=dt;apply_central_force(Vector3.UP*mass*9.0*clampf(1.0-_nass_t*.22,0.0,1.0)-linear_velocity*mass*.8);leben=0.0
	if _nass_t>1.2 and fahrer is Spieler:(fahrer as Spieler).aussteigen(true)
var _nass_t:=0.0
func _rad_bilder(_dt:float)->void:
	var rr:=float(d.rr);var W:=float(d.W)-.10
	for i in 4:
		var m:=raeder[i];var y:=clampf(rr+_feder[i]-.0968,rr-.09,rr+.12) if frei else rr;if platt[i]:y-=.055
		m.position=Vector3(W*(1.0 if i%2==0 else -1.0),y,float(d.radV) if i<2 else float(d.radH))
		var b:=Basis(Vector3.UP,(-_lw if i<2 else 0.0))*Basis(Vector3.RIGHT,_rad_dreh);if i%2==1:b=b*Basis(Vector3.UP,PI)
		m.basis=b.scaled_local(Vector3.ONE*(rr/.32))
	var blink:=1.0 if blinker!=0 and fmod(_t,.8)<.42 else 0.0;karosse.set_instance_shader_parameter("lichter",Vector4(1.0 if licht_an else 0.0,1.0 if _brems else 0.0,blink,1.0 if blaulicht else 0.0))
	for l in _strahl:l.visible=licht_an and fahrer!=null;l.light_energy=.07*Zeit.vor
	modell.position=Vector3(0,0,0);_haende()
func _ton(dt:float,vf:float)->void:
	if _motor==null or not _motor.playing:return
	var a:=absf(vf);var gang:=0.0;var g:=[0.0,6.5,12.5,19.5,40.0]
	for i in 4:if a>=g[i] and a<g[i+1]:gang=(a-g[i])/(g[i+1]-g[i])*.62+(.30 if i>0 else .0)
	_motor.pitch_scale=lerpf(_motor.pitch_scale,.72+gang*.95+absf(gas)*.12,1.0-exp(-dt*7.0));_motor.volume_db=lerpf(_motor.volume_db,-13.0+absf(gas)*6.0+gang*2.0,1.0-exp(-dt*6.0))
	var s:=clampf((_quer-2.4)/5.0,0.0,1.0) if boden_raeder>1 else 0.0;if hand and a>5.0 and boden_raeder>1:s=maxf(s,.6)
	_quietsch.volume_db=lerpf(_quietsch.volume_db,linear_to_db(maxf(s*.7,.0008)),1.0-exp(-dt*12.0));_quietsch.pitch_scale=.9+s*.25
	if s>.5 and fmod(_t,.12)<dt:Wirkung.staub(global_position+global_basis.z*float(d.L)*.32+Vector3.UP*.1)
func _beruehrt(o:Node)->void:
	var rel:=_alt_v.length() if _alt_v.length()>linear_velocity.length() else linear_velocity.length()
	if o is Fahrzeug:
		if not o.frei:o.befreien();o.linear_velocity=_alt_v*.35
		if not frei:befreien()
		rel=(_alt_v-(o as Fahrzeug)._alt_v).length()
	if o.has_method("schaden") and not (o is Fahrzeug):
		var v:=_alt_v.length();if v>2.6:o.schaden(v*7.5,self,"auto",global_position);rammt.emit(o,v);if fahrer is Spieler and not (o.is_in_group("gegner") and not o.is_in_group("wache")):Spiel.vergehen("ueberfahren",global_position)
		return
	# Gegen feste Dinge zaehlt nur, was der Aufprall wirklich abbremst: Streifen an Laterne oder Hauswand ist kein Frontalaufprall
	if not o is Fahrzeug:
		var ganz:=rel;rel=minf(_alt_v.length()*1.1,(_alt_v-linear_velocity).length()*1.25)
		if rel<=3.5 and ganz>6.0 and _krach<=0.0:_krach=.35;Ton.spiele3d("blech",global_position,-9.0,randf_range(.7,.85),50.0);Wirkung.funken(global_position+Vector3.UP*.7,Vector3.UP)
	if rel>3.5 and _krach<=0.0:
		_krach=.35;Ton.spiele3d("krach",global_position,clampf(rel-10.0,-10.0,4.0),randf_range(.85,1.1),90.0);leben=maxf(0.0,leben-maxf(0.0,rel-5.0)*(.8 if fahrer is Spieler else 1.5)/robust);rammt.emit(o,rel)
		var wo:=_seite_bei((o as Node3D).global_position-global_position if o is Fahrzeug else _alt_v-linear_velocity);beule(wo,clampf((rel-3.0)*.017,.03,.30));Wirkung.funken(wo,Vector3.UP);if rel>8.0:glas(rel*.035);Wirkung.splitter(wo)
		if o is Fahrzeug:
			var b:=o as Fahrzeug;b.beule(b._seite_bei(global_position-b.global_position),clampf((rel-3.0)*.017,.03,.30));if rel>8.0:b.glas(rel*.03)
			if b._krach<=0.0:b._krach=.35;b.leben=maxf(0.0,b.leben-maxf(0.0,rel-5.0)*1.2/b.robust)
			if fahrer is Spieler and b.insasse and not b.has_meta("fest"):Spiel.verkehr.unfall(b,rel)
			elif b.fahrer is Spieler and insasse and not has_meta("fest"):Spiel.verkehr.unfall(self,rel)   # beide Autos melden den Stoss, die Reihenfolge ist offen
		if fahrer is Spieler and rel>13.0:Spiel.anhalten(.06)
		if fahrer is Spieler:(fahrer as Spieler).kamera.ruck(clampf(rel*.035,.1,.7));Eingabe.ruettle(.5,.9,clampf(rel*.02,.08,.3))
func schaden(m:float,durch:Node3D,art_:="",ort:=Vector3.ZERO)->void:
	if ausgebrannt:return
	var o:=ort if ort!=Vector3.ZERO else global_position+Vector3.UP;leben=maxf(0.0,leben-m*(.2*Einstellungen.haerte() if fahrer is Spieler else .35)/robust);Ton.spiele3d("blech",o,-2.0,randf_range(.9,1.1));Wirkung.funken(o,Vector3.UP);beule(o,.028 if art_=="schuss" else .05)
	if art_=="schuss":
		var l:=global_transform.affine_inverse()*o
		if l.y>.88:
			glas(.34);if insasse and absf(l.x+.38)<.42 and randf()<.5:Spiel.verkehr.fahrer_ko(self)
		for i in 4:if not platt[i] and Vector3(raeder[i].position.x*-1.0,raeder[i].position.y,raeder[i].position.z*-1.0).distance_to(l)<.46:platt[i]=true;Ton.spiele3d("leer",o,4.0,.5,50.0);Wirkung.staub(o)
	elif m>30.0:glas(.3)
	if durch is Spieler and not gehoert_spieler and frei==false:befreien();verkehr={}
	if leben<30.0 and insasse and not has_meta("fest"):Spiel.verkehr.raus(self,true)
