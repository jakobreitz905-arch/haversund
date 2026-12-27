class_name Welt extends Node3D
## Laedt die Stadt, richtet Licht, Kollision, Wasser und Raumlicht ein.
signal fortschritt(a:float)
const S:="res://stadt/"
var daten:Dictionary
var lampen_m:Array[ShaderMaterial]=[]
var lampen:Array=[] # [Ort, Farbe, Reichweite]
var himmel:Environment
var sonne:DirectionalLight3D
var kasten_zellen:={}
var boden:Image
var art:Image
var kamera_nah:Node3D
var _lt:=0.0
var bereit:=false
var _halten:Array=[]
var regionen:Array[Node3D]=[]
static var aktuell:Welt
static var _tex:={}
static func _raum3d(n:String,k:int)->ImageTexture3D:
	var b:Image=load(S+n+".res");var w:=b.get_width();var h:=b.get_height()/k;var a:Array[Image]=[]
	for i in k:a.append(b.get_region(Rect2i(0,i*h,w,h)))
	var t:=ImageTexture3D.new();t.create(b.get_format(),w,h,k,false,a);return t
func _enter_tree()->void:aktuell=self
func _ready()->void:
	daten=JSON.parse_string(FileAccess.get_file_as_string(S+"stadt.json"))
	boden=load(S+"boden_bild.res");art=load(S+"boden_art.res")
	if _tex.is_empty():
		_tex.licht_a=_raum3d("licht_a",8);_tex.licht_b=_raum3d("licht_b",8);_tex.himmel_lut=_raum3d("himmel_lut",44);_tex.boden_hoehe=ImageTexture.create_from_image(boden)
		for n in ["horizont_a","horizont_b"]:_tex[n]=ImageTexture.create_from_image(load(S+n+".res"))
	for n in _tex:RenderingServer.global_shader_parameter_set(n,_tex[n])
	_licht_einrichten()
func _licht_einrichten()->void:
	himmel=Environment.new();var sk:=Sky.new();var sm:=ShaderMaterial.new();sm.shader=load("res://shader/himmel.gdshader");sk.sky_material=sm;sk.process_mode=Sky.PROCESS_MODE_INCREMENTAL;sk.radiance_size=Sky.RADIANCE_SIZE_32
	himmel.background_mode=Environment.BG_SKY;himmel.sky=sk;himmel.ambient_light_source=Environment.AMBIENT_SOURCE_DISABLED;himmel.reflected_light_source=Environment.REFLECTION_SOURCE_DISABLED
	himmel.tonemap_mode=Environment.TONE_MAPPER_AGX;himmel.tonemap_white=9.0
	himmel.glow_enabled=true;himmel.glow_intensity=.55;himmel.glow_strength=1.0;himmel.glow_bloom=.02;himmel.glow_blend_mode=Environment.GLOW_BLEND_MODE_SCREEN;himmel.glow_hdr_threshold=2.1;himmel.glow_hdr_scale=2.2
	himmel.adjustment_enabled=true;himmel.adjustment_contrast=1.06;himmel.adjustment_saturation=1.14
	var we:=WorldEnvironment.new();we.environment=himmel;add_child(we)
	sonne=DirectionalLight3D.new();sonne.shadow_enabled=true;sonne.directional_shadow_max_distance=95.0;sonne.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS;sonne.directional_shadow_split_1=.07;sonne.directional_shadow_split_2=.2;sonne.directional_shadow_split_3=.46;sonne.directional_shadow_blend_splits=true
	sonne.shadow_bias=.035;sonne.shadow_normal_bias=1.1;sonne.directional_shadow_fade_start=.86;sonne.light_angular_distance=0.0;add_child(sonne);Zeit.licht=sonne;Zeit.umgebung=himmel;Zeit.aktualisiere()
func lade_alles(nur_nah:Vector3=Vector3.INF)->void:
	var namen:=[]
	for i in 16:
		var x:=(i%4)*256-512+128;var z:=(i/4)*256-512+128
		if nur_nah==Vector3.INF or (absf(nur_nah.x-x)<260 and absf(nur_nah.z-z)<260):namen.append("region_%d.scn"%i);namen.append("dinge_%d.scn"%i)
	# Erst gemeinsame Materialien und Vorlagen im Hauptfaden, dann eine Region nach der anderen.
	# (Mehrere Ladefaeden gleichzeitig koennen sich an gemeinsamen Shadern verklemmen.)
	for f in DirAccess.get_files_at(S):
		var g:=f.trim_suffix(".remap")
		if g.begins_with("m_") and g.ends_with(".tres"):_halten.append(load(S+g))
	await get_tree().process_frame;var i0:=0
	for f in DirAccess.get_files_at(S+"vorlagen"):
		_halten.append(load(S+"vorlagen/"+f.trim_suffix(".remap")));i0+=1
		if i0%24==0:fortschritt.emit(.12*i0/170.0);await get_tree().process_frame
	var k:=0
	for n in namen:
		ResourceLoader.load_threaded_request(S+n)
		while ResourceLoader.load_threaded_get_status(S+n)==ResourceLoader.THREAD_LOAD_IN_PROGRESS:await get_tree().process_frame
		var p:PackedScene=ResourceLoader.load_threaded_get(S+n)
		if p:var kn:=p.instantiate();add_child(kn);regionen.append(kn)
		k+=1;fortschritt.emit(.12+float(k)/namen.size()*.78);await get_tree().process_frame
	_wasser();_raeume();_kollision();fortschritt.emit(.95)
	var oc:=OccluderInstance3D.new();oc.occluder=load(S+"verdecker.res");add_child(oc)
	for m in ["welt","fahrzeug","wasser"]:lampen_m.append(load(S+"m_"+m+".tres"))
	for m in ["welt","fahrzeug"]:lampen_m.append(Uebergang.material(load(S+"m_"+m+".tres")))
	_umland();add_child(Gras.new());uebergang=Uebergang.new();add_child(uebergang);uebergang.aufnehmen(regionen);sichtweite(float(Einstellungen.wert("sicht")));bereit=true;fortschritt.emit(1.0)
## Sichtweite aller Einzelteile und Feinheit der Haeuser je nach Grafikstufe
var uebergang:Uebergang
func sichtweite(f:float)->void:
	if uebergang:uebergang.weiten(f,float(Einstellungen.wert("fein")))
func _wasser()->void:
	var m:=MeshInstance3D.new();var p:=PlaneMesh.new();p.size=Vector2(5200,2600);p.subdivide_width=40;p.subdivide_depth=20;m.mesh=p;m.position=Vector3(0,0,2600/2.0+168);m.material_override=load(S+"m_wasser.tres");m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;m.name="Meer";add_child(m)
	_grund=MeshInstance3D.new();var q:=PlaneMesh.new();q.size=Vector2(150,150);q.subdivide_width=74;q.subdivide_depth=74;_grund.mesh=q;var gm:=ShaderMaterial.new();gm.shader=load("res://shader/grund.gdshader");_grund.material_override=gm
	_grund.custom_aabb=AABB(Vector3(-75,-12,-75),Vector3(150,16,150));_grund.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;_grund.visible=false;_grund.name="Meeresgrund";add_child(_grund)
var _grund:MeshInstance3D
## Der Meeresgrund ist nur da, wenn die Kamera untergetaucht ist
func _grund_takt()->void:
	if _grund==null or kamera_nah==null:return
	var p:=kamera_nah.global_position;var u:=p.y<.4 and p.z>150.0;_grund.visible=u;if u:_grund.global_position=Vector3(snappedf(p.x,2.0),0.0,snappedf(p.z,2.0))
func _raeume()->void:
	for r in daten.raeume:
		for reg in regionen:
			var n:=reg.get_node_or_null(NodePath(r.teil)) as MeshInstance3D
			if n==null:continue
			var m:ShaderMaterial=(load(S+"m_raum.tres") as ShaderMaterial).duplicate();var a:=[];var b:=[]
			for l in r.lampen:
				if a.size()<14:a.append(Vector4(l[0],l[1],l[2],l[7]));b.append(Vector4(l[3],l[4],l[5],1.0)*l[6]*.62)
			m.set_shader_parameter("raum_zahl",a.size());m.set_shader_parameter("raum_lampe",a);m.set_shader_parameter("raum_farbe",b);r["mat"]=m
			for s in n.mesh.get_surface_count():
				if n.mesh.surface_get_material(s)==load(S+"m_raum.tres"):n.set_surface_override_material(s,m)
func _kollision()->void:
	var f:=FileAccess.open(S+"kasten.bin",FileAccess.READ);if f==null:return
	var n:=f.get_32();var d:=f.get_buffer(n*52);var z:={}
	for i in n:
		var o:=i*52;var c:=Vector3(d.decode_float(o),d.decode_float(o+4),d.decode_float(o+8));var key:=Vector2i(floori(c.x/64.0),floori(c.z/64.0))
		var b:RID
		if z.has(key):b=z[key]
		else:
			var sb:=StaticBody3D.new();sb.collision_layer=1;sb.collision_mask=0;add_child(sb);b=sb.get_rid();z[key]=b
		var h:=Vector3(d.decode_float(o+12),d.decode_float(o+16),d.decode_float(o+20));var x:=Vector3(d.decode_float(o+24),d.decode_float(o+28),d.decode_float(o+32));var y:=Vector3(d.decode_float(o+36),d.decode_float(o+40),d.decode_float(o+44))
		var sh:=PhysicsServer3D.box_shape_create();PhysicsServer3D.shape_set_data(sh,h.max(Vector3.ONE*.02));PhysicsServer3D.body_add_shape(b,sh,Transform3D(Basis(x,y,x.cross(y)),c));_formen.append(sh)
	# Hallenboeden und ein Sicherheitsnetz knapp unter dem Gelaende: niemand faellt durch die Welt
	for k in hallenboden():var sh:=PhysicsServer3D.box_shape_create();PhysicsServer3D.shape_set_data(sh,k[1]);var kb:=StaticBody3D.new();kb.collision_layer=1;kb.collision_mask=0;add_child(kb);PhysicsServer3D.body_add_shape(kb.get_rid(),sh,Transform3D(Basis(),k[0]));_formen.append(sh)
	var hm:=HeightMapShape3D.new();var hd:=PackedFloat32Array();hd.resize(1025*1025)
	for j in 1025:
		for i in 1025:hd[j*1025+i]=boden.get_pixel(mini(i,1023),mini(j,1023)).r-.10
	hm.map_width=1025;hm.map_depth=1025;hm.map_data=hd;var nb:=StaticBody3D.new();nb.collision_layer=1;nb.collision_mask=0;var nc:=CollisionShape3D.new();nc.shape=hm;nc.position=Vector3(.5,0,.5);nb.add_child(nc);add_child(nb)
## Das Huegelland hinter dem Stadtrand: fester Boden und ein Waldsaum, damit die Welt dort weitergeht. Die Baeume sind nur in Randnaehe sichtbar.
const WALD_TIEFE:=190.0;const WALD_SICHT:=430.0;const WALD_FELD:=128.0
func _umland()->void:
	var u:MeshInstance3D=null
	for r in regionen:if r.has_node("umland"):u=r.get_node("umland")
	if u==null:return
	u.position.y-=.9   # Das grobe Raster liegt an der Naht bis .85 m ueber der Stadt; tiefer gelegt verdeckt die Stadtkante die Naht
	var fl:=u.mesh.get_faces();var form:=ConcavePolygonShape3D.new();form.backface_collision=true;form.set_faces(fl)
	var k:=StaticBody3D.new();k.name="Umlandboden";k.collision_layer=1;k.collision_mask=0;var c:=CollisionShape3D.new();c.shape=form;k.add_child(c);add_child(k);k.global_transform=u.global_transform
	var z:=RandomNumberGenerator.new();z.seed=1874;var felder:={}
	for i in range(0,fl.size(),3):
		var a:=u.global_transform*fl[i];var b:=u.global_transform*fl[i+1];var d:=u.global_transform*fl[i+2];var m:=(a+b+d)/3.0;var n:=(b-a).cross(d-a);var fla:=n.length()*.5
		var ab:=maxf(absf(m.x),-m.z)-512.0
		if fla<.01 or ab>WALD_TIEFE+80.0 or absf(n.normalized().y)<.7:continue
		for j in int(fla/150.0+z.randf()):
			var s1:=sqrt(z.randf());var s2:=z.randf();var p:=a*(1.0-s1)+b*(s1*(1.0-s2))+d*(s1*s2);var weit:=maxf(absf(p.x),-p.z)-512.0
			# am Rand dicht, nach hinten lichter; Strand, Ufer und die drei Strassen bleiben frei
			if weit<5.0 or p.y<3.4 or z.randf()<weit/WALD_TIEFE or _strasse_nah(p):continue
			var art_:String=["fichte0","fichte1","fichte2","kiefer0","kiefer1","birke0"][z.randi()%6] if p.y>8.0 else ["birke0","kiefer1"][z.randi()%2];var key:=[art_,floori(p.x/WALD_FELD),floori(p.z/WALD_FELD)]
			if not felder.has(key):felder[key]=[]
			felder[key].append(Transform3D(Basis(Vector3.UP,z.randf()*TAU).scaled(Vector3.ONE*z.randf_range(.85,1.3)),p-Vector3.UP*.15))
	for key in felder:
		var l:Array=felder[key];var mm:=MultiMesh.new();mm.transform_format=MultiMesh.TRANSFORM_3D;mm.use_colors=true;mm.mesh=load(S+"vorlagen/%s.res"%key[0]);mm.instance_count=l.size()
		for i in l.size():mm.set_instance_transform(i,l[i]);mm.set_instance_color(i,Color.WHITE)
		var mi:=MultiMeshInstance3D.new();mi.multimesh=mm;mi.name="wald_%s_%d_%d"%key;mi.visibility_range_end=WALD_SICHT;mi.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;u.get_parent().add_child(mi)
func _strasse_nah(p:Vector3)->bool:
	for e:Array in Grenze.STRASSEN:
		if Geometry2D.get_closest_point_to_segment(Vector2(p.x,p.z),e[0],e[1]).distance_to(Vector2(p.x,p.z))<11.0:return true
	return false
## [Mitte, halbe Groesse] der Boeden in den grossen Hallen
func hallenboden()->Array:
	var l:=[]
	for r in daten.raeume:
		if r.n in ["fischhalle","halle7"]:var a:=Vector3(r.lo[0]-.3,1.65,r.lo[2]-.3);var b:=Vector3(r.hi[0]+.3,2.15,r.hi[2]+.3);l.append([(a+b)*.5,(b-a)*.5])
	return l
var _formen:Array[RID]=[]
func _exit_tree()->void:
	for s in _formen:PhysicsServer3D.free_rid(s)
	if aktuell==self:aktuell=null
func hoehe(x:float,z:float)->float:
	var u:=clampf(x+511.5,0,1022.0);var v:=clampf(z+511.5,0,1022.0);var i:=int(u);var j:=int(v);var a:=u-i;var b:=v-j
	return lerpf(lerpf(boden.get_pixel(i,j).r,boden.get_pixel(i+1,j).r,a),lerpf(boden.get_pixel(i,j+1).r,boden.get_pixel(i+1,j+1).r,a),b)
## Raum an einem Punkt (leeres Dictionary = draussen)
func raum_bei(p:Vector3)->Dictionary:
	for r in daten.raeume:
		if p.x>r.lo[0] and p.x<r.hi[0] and p.z>r.lo[2] and p.z<r.hi[2] and p.y>r.lo[1]-.4 and p.y<r.hi[1]+.2:return r
	return {}
## Licht der Raumlampen fuer Figuren und Gegenstaende (rgb, a=1 im Raum)
func raumlicht(p:Vector3)->Vector4:
	var r:=raum_bei(p);if r.is_empty():return Vector4.ZERO
	var c:=Vector3(.5,.42,.32)*.42*maxf(Zeit.lampen,.02)
	for l in r.lampen:
		var d2:=Vector3(l[0],l[1],l[2]).distance_squared_to(p);var ab:=maxf(1.0-d2/(l[7]*l[7]*2.2),0.0);c+=Vector3(l[3],l[4],l[5])*(l[6]*.62*ab*ab/(d2+.45))*.72
	return Vector4(c.x,c.y,c.z,1.0)
## Sichtbare Bodenhoehe ohne Physikabfrage (die Hoehenkarte enthaelt Gehwege und Plaetze schon mit ihrer Stufe)
func boden_y(x:float,z:float)->float:
	match bodenart(x,z):
		6:return 2.12
		12:return 2.62
	# Seebruecke und Stege stehen auf Pfaehlen im Wasser
	if z>236.0 and z<351.0 and absf(x+331.0)<(2.4 if z<340.0 else 5.5):return 3.1
	if z>192.0 and z<227.0:for i in 3:if absf(x+96.0-i*38.0)<1.3:return 1.35
	return hoehe(x,z)
## Bodenart: 0 Natur 1 Fahrbahn 2 Gehweg 3 Gasse 4 Markt 5 Hof 6 Kai 7 Wasser 8 Strand 9 Haus 10 Promenade 11 Weg 12 Mole 13 Park
func bodenart(x:float,z:float)->int:return int(round(art.get_pixel(clampi(int(x+512),0,1023),clampi(int(z+512),0,1023)).r*255.0))
func _process(dt:float)->void:
	_grund_takt();_lt-=dt
	if _lt<=0.0 and bereit and kamera_nah:_lt=.2;lampen_neu(kamera_nah.global_position)
var licht_nah:=0.0 # Summe des Lampenlichts am Ort der Kamera, fuer die Augenanpassung
func lampen_neu(p:Vector3)->void:
	var l:=[];var su:=0.0
	for q in daten.lampen:
		var o:=Vector3(q[0],q[1],q[2]);var d:=o.distance_squared_to(p);if d<4200.0:l.append([d/(q[6]+.2),o,q])
		if d<500.0:su+=q[6]/(d+1.0)
	licht_nah=su
	l.sort_custom(func(a,b):return a[0]<b[0]);var a:=[];var b:=[]
	for i in mini(16,l.size()):
		var q:Array=l[i][2];var e:float=q[6]*6.5;a.append(Vector4(q[0],q[1],q[2],pow(q[7]*2.2,2.0)));b.append(Vector4(q[3]*e,q[4]*e,q[5]*e,0))
	var n:=a.size()
	while a.size()<16:a.append(Vector4.ZERO);b.append(Vector4.ZERO)
	for m in lampen_m:m.set_shader_parameter("lampen_zahl",n);m.set_shader_parameter("lampen_ort",a);m.set_shader_parameter("lampen_farbe",b)
