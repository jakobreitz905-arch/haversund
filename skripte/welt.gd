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
	add_child(Gras.new());sichtweite(float(Einstellungen.wert("sicht")));bereit=true;fortschritt.emit(1.0)
## Sichtweite aller Einzelteile je nach Grafikstufe; Nah- und Fernfassung der Haeuser wechseln an derselben Stelle
var _sicht:=1.0
func sichtweite(f:float)->void:
	if is_equal_approx(f,_sicht):return
	for r in regionen:
		for m in r.get_children():
			if not m is GeometryInstance3D:continue
			var g:=m as GeometryInstance3D
			if not g.has_meta("sicht"):g.set_meta("sicht",Vector2(g.visibility_range_begin,g.visibility_range_end))
			var a:Vector2=g.get_meta("sicht")
			if a.x>0.0:g.visibility_range_begin=a.x*maxf(f,1.0)
			if a.y>0.0:g.visibility_range_end=a.y*f
	if not regionen.is_empty():_sicht=f
func _wasser()->void:
	var m:=MeshInstance3D.new();var p:=PlaneMesh.new();p.size=Vector2(5200,2600);p.subdivide_width=40;p.subdivide_depth=20;m.mesh=p;m.position=Vector3(0,0,2600/2.0+168);m.material_override=load(S+"m_wasser.tres");m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;m.name="Meer";add_child(m)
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
	_lt-=dt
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
