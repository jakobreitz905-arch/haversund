class_name Uebergang extends Node
## Weiche Wechsel statt Aufploppen: Haeuser, Baeume und alle Kleinteile loesen sich beim Erscheinen, Verschwinden und beim Wechsel
## der Detailstufe in einer halben Sekunde gerastert ineinander auf. Die Grenzen stehen in stadt/stufen.json (werkzeuge/stufen.gd).
const DAUER:=.55;const EINHEIT:=1.25/1920.0;const FERN:=172.0
static var _mat:={};static var _netze:={}
var teile:Array[GeometryInstance3D]=[];var lo:PackedVector3Array=[];var hi:PackedVector3Array=[];var reich:PackedFloat32Array=[];var e1:PackedFloat32Array=[];var e2:PackedFloat32Array=[];var stufe:PackedInt32Array=[];var kachel:PackedInt32Array=[];var schlicht:PackedByteArray=[]
var fern:Array=[]       # je Kachel: [Mitte, Fernfassung, ist fern]
var laeuft:={}          # Teil -> [Fortschritt 0..1, Doppelgaenger oder null, neue Stufe]
var sicht:=1.0;var fein:=1.0;var _i:=0;var _c:=Vector3.INF;var _px:=1.0;var _rand:Array[Plane]=[]
## Fassung eines Materials, die sich aufloesen kann
static func material(m:Material)->Material:
	if not m is ShaderMaterial:return m
	if _mat.has(m):return _mat[m]
	var sm:=m as ShaderMaterial;var k:="s"+sm.shader.resource_path;var s:Shader=_mat.get(k)
	if s==null:s=Shader.new();s.code=sm.shader.code.replace("shader_type spatial;","shader_type spatial;\n#define BLENDE");_mat[k]=s
	var o:=sm.duplicate() as ShaderMaterial;o.shader=s;_mat[m]=o;_mat[o]=o;return o   # auch die Fassung selbst merken, sonst wird sie ein zweites Mal umgewandelt
static func netz(m:Mesh)->Mesh:
	if _netze.has(m):return _netze[m]
	var o:Mesh=ResourceLoader.load(m.resource_path,"",ResourceLoader.CACHE_MODE_IGNORE)
	for s in o.get_surface_count():o.surface_set_material(s,material(m.surface_get_material(s)))
	_netze[m]=o;return o
## Loest sich dicht vor der Kamera auf, wie die Figur, die es traegt
static func kamera_nah(m:GeometryInstance3D)->void:raster(m,true);m.set_instance_shader_parameter("blende",2.0)
static func nah_menge(m:GeometryInstance3D,a:float)->void:m.set_instance_shader_parameter("blende",2.0 if a>=1.0 else a)
static func raster(m:GeometryInstance3D,an:bool)->void:
	if m is MeshInstance3D:
		var mi:=m as MeshInstance3D
		for s in mi.mesh.get_surface_count():
			if an:
				if not mi.has_meta("mat%d"%s):mi.set_meta("mat%d"%s,[mi.get_surface_override_material(s)])
				mi.set_surface_override_material(s,material(mi.get_active_material(s)))
			elif mi.has_meta("mat%d"%s):mi.set_surface_override_material(s,mi.get_meta("mat%d"%s)[0]);mi.remove_meta("mat%d"%s)
	elif m is MultiMeshInstance3D:
		var mm:MultiMesh=(m as MultiMeshInstance3D).multimesh
		if an and not m.has_meta("netz"):m.set_meta("netz",mm.mesh);mm.mesh=netz(mm.mesh)
		elif not an and m.has_meta("netz"):mm.mesh=m.get_meta("netz");m.remove_meta("netz")
func aufnehmen(regionen:Array[Node3D])->void:
	var st:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://stadt/stufen.json"));var nr:={}
	for r in regionen:
		var d:Dictionary=st.get(str(r.name),{})
		for m in r.get_children():if m is MeshInstance3D and str(m.name).begins_with("fern_"):nr[m]=fern.size();var a:AABB=m.global_transform*m.get_aabb();fern.append([a.get_center(),m,false]);m.visible=false
		for m in r.get_children():
			if not m is GeometryInstance3D:continue
			var g:=m as GeometryInstance3D;var a:=AABB()
			if g is MultiMeshInstance3D:
				var mm:MultiMesh=g.multimesh;a=mm.custom_aabb if mm.custom_aabb.size!=Vector3.ZERO else mm.get_aabb()
			else:a=g.get_aabb()
			a=g.global_transform*a;var k:=-1;var p:=g.get_node_or_null(g.visibility_parent) if g.visibility_parent!=NodePath() else null
			if p and nr.has(p):k=nr[p]
			g.visibility_parent=NodePath()
			var e:Array=d.get(str(g.name),[]);var w:=0.0 if nr.has(g) else g.visibility_range_end
			g.visibility_range_begin=0.0;g.visibility_range_end=0.0;g.visibility_range_begin_margin=0.0;g.visibility_range_end_margin=0.0
			if nr.has(g) or (w<=0.0 and e.is_empty() and k<0):continue
			teile.append(g);lo.append(a.position);hi.append(a.end);reich.append(w);e1.append(e[0] if e.size()>0 else 1e9);e2.append(e[1] if e.size()>1 else 1e9);stufe.append(-2);kachel.append(k);schlicht.append(1 if g.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY else 0)
	alles_sofort()
func weiten(s:float,f:float)->void:
	sicht=s;fein=f;alles_sofort()
func _kamera()->Vector3:
	var c:=get_viewport().get_camera_3d();if c==null:return Vector3.INF
	_px=c.get_camera_projection().get_lod_multiplier()*get_viewport().mesh_lod_threshold/maxf(get_window().size.x,1.0);_rand=c.get_frustum();return c.global_position
func alles_sofort()->void:
	for i in laeuft.keys():_fertig(i)
	var c:=_kamera();if c==Vector3.INF:c=_c if _c!=Vector3.INF else Vector3.ZERO
	_c=c;for k in fern.size():_kachel_pruefen(k,c,true)
	for i in teile.size():_pruefe(i,c,true)
func _kachel_pruefen(k:int,c:Vector3,sofort:bool)->void:
	var f:Array=fern[k];var d:float=(f[0] as Vector3).distance_to(c);var g:=FERN*maxf(sicht,1.0);var w:bool=d>g-4.0 if f[2] else d>g+4.0
	if w==f[2] and not sofort:return
	f[2]=w;var m:GeometryInstance3D=f[1]
	if sofort or not is_inside_tree():m.visible=w
	elif w:ein(m)
	else:aus(m)
func _pruefe(i:int,c:Vector3,sofort:bool)->void:
	var d:=c.distance_to(c.clamp(lo[i],hi[i]));var alt:=stufe[i];var neu:=0;var h:=1.0;var r:=reich[i]*sicht
	if kachel[i]>=0 and fern[kachel[i]][2]:neu=-1
	elif r>0.0 and d>(r*1.03 if alt>=0 else r):neu=-1
	else:
		# etwas Spielraum, damit nichts an der Grenze hin und her springt
		if d>e1[i]*fein*(1.0 if alt<1 else .94):neu=1
		if d>e2[i]*fein*(1.0 if alt<2 else .94):neu=2
	if neu==alt:
		if alt==1 and e2[i]<1e8:teile[i].lod_bias=_bias(1,e2[i],d)
		return
	if not sofort and (schlicht[i]==1 or not _im_bild(lo[i],hi[i]) or laeuft.size()>90):sofort=true
	stufe[i]=neu;if laeuft.has(i):_fertig(i)
	var g:=teile[i]
	if neu>=0:g.lod_bias=_bias(neu,e2[i],d)
	if sofort or alt==-2:g.visible=neu>=0;return
	var z:GeometryInstance3D=null
	raster(g,true)
	if alt>=0 and neu>=0:
		if g is MeshInstance3D:
			var q:=MeshInstance3D.new();q.mesh=(g as MeshInstance3D).mesh;z=q
			for s in q.mesh.get_surface_count():q.set_surface_override_material(s,(g as MeshInstance3D).get_surface_override_material(s))
		else:var q:=MultiMeshInstance3D.new();q.multimesh=(g as MultiMeshInstance3D).multimesh;z=q
		z.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;z.gi_mode=GeometryInstance3D.GI_MODE_DISABLED;z.physics_interpolation_mode=Node.PHYSICS_INTERPOLATION_MODE_OFF;z.lod_bias=_bias(alt,e2[i],d);z.set_instance_shader_parameter("blende",-.001);g.get_parent().add_child(z);z.transform=g.transform
	g.visible=true;g.set_instance_shader_parameter("blende",.001 if neu>=0 else -.001);laeuft[i]=[0.0,z,neu]
## Detailstufe festlegen: Godot waehlt sie nach lod_bias und Entfernung laengs der Blickrichtung
func _bias(s:int,k2:float,d:float)->float:
	if s==0:return 10000.0
	return maxf(1.06*_px*d/(k2*EINHEIT),.0001) if s==1 and k2<1e8 else .00001
func _im_bild(a:Vector3,b:Vector3)->bool:
	var m:=(a+b)*.5;var r:=a.distance_to(b)*.5
	for p in _rand:if p.distance_to(m)>r:return false
	return true
func _fertig(i:int)->void:
	var l:Array=laeuft[i];laeuft.erase(i);var g:=teile[i];if l[1]:l[1].queue_free()
	raster(g,false);g.visible=l[2]>=0
func _process(dt:float)->void:
	if teile.is_empty():return
	var c:=_kamera();if c==Vector3.INF:return
	if c.distance_to(_c)>25.0:alles_sofort();return
	_c=c
	for i in laeuft.keys():
		var l:Array=laeuft[i];l[0]+=dt/DAUER
		if l[0]>=1.0:_fertig(i);continue
		var t:=maxf(l[0],.001);teile[i].set_instance_shader_parameter("blende",t if l[2]>=0 else -t);if l[1]:l[1].set_instance_shader_parameter("blende",-t)
	for m in _frei.keys():
		var l:Array=_frei[m];if not is_instance_valid(m):_frei.erase(m);continue
		l[0]+=dt/l[2];var t:=clampf(l[0],.001,1.0);m.set_instance_shader_parameter("blende",t if l[1] else -t)
		if l[0]>=1.0:_frei.erase(m);raster(m,false);m.visible=l[1]
	_i=(_i+1)%8;for k in range(_i,fern.size(),8):_kachel_pruefen(k,c,false)
	for i in range(_i,teile.size(),8):_pruefe(i,c,false)
## Einzelne Netze ausserhalb der Stadtteile (Autos, Gegenstaende)
var _frei:={}
func ein(m:GeometryInstance3D,dauer:=DAUER)->void:raster(m,true);m.visible=true;m.set_instance_shader_parameter("blende",.001);_frei[m]=[0.0,true,dauer]
func aus(m:GeometryInstance3D,dauer:=DAUER)->void:raster(m,true);m.set_instance_shader_parameter("blende",-.001);_frei[m]=[0.0,false,dauer]
# ---- Leute, Tiere und Autos: nichts erscheint oder verschwindet vor den Augen des Spielers ohne Ueberblendung ----
## Sieht die Kamera diesen Ort wirklich, oder steht ein Haus davor?
static func sieht(p:Vector3,weit:float)->bool:
	var c:=Spiel.get_viewport().get_camera_3d();if c==null or not c.is_position_in_frustum(p+Vector3.UP):return false
	var o:=c.global_position;if o.distance_to(p)>weit:return false
	var w:=c.get_world_3d().direct_space_state
	for h in [1.7,.5]:if w.intersect_ray(PhysicsRayQueryParameters3D.create(o,p+Vector3.UP*h,1)).is_empty():return true
	return false
static func _frisch()->bool:return not Spiel.laeuft or Spiel.leute==null or Spiel.leute._fuell>-.6
static func neu(x:Node3D)->void:
	if not is_instance_valid(x) or not x.is_inside_tree() or _frisch():return
	var c:=x.get_viewport().get_camera_3d();if c==null or c.global_position.distance_to(x.global_position)<5.0:return
	# Auch wer noch knapp ausserhalb des Bildes oder hinter einer Ecke steht, blendet ein: Im naechsten Augenblick kann die Kamera dort sein
	var ri:=x.global_position-c.global_position;if ri.length()>260.0 or ri.normalized().dot(-c.global_basis.z)<.35:return
	if x is Passant and (x as Passant).fig._ton.a>=1.0:(x as Passant).erscheine(1.0)
	if x is Tier:(x as Tier).deckung(0.0);x.create_tween().tween_method((x as Tier).deckung,0.0,1.0,1.0)
	else:for m in netze_von(x):if m.visible:Spiel.welt.uebergang.ein(m,.9)
static func netze_von(x:Node)->Array:
	var l:=x.find_children("*","MeshInstance3D",true,false).filter(func(m):return m.mesh!=null and not m.get_parent() is Skeleton3D and m.mesh.resource_path.begins_with("res://stadt/"));if x is MeshInstance3D:l.append(x)
	return l
static func entferne(x:Node,dauer:=.9)->void:
	if x==null or not is_instance_valid(x) or x.is_queued_for_deletion() or x.has_meta("fort"):return
	if x is Passant and x.hund and is_instance_valid(x.hund):entferne(x.hund,dauer)
	if not x is Node3D or not x.is_inside_tree() or _frisch() or not sieht(x.global_position,260.0):x.queue_free();return
	x.set_meta("fort",true);var w:=x.create_tween()
	if x is Passant:
		var p:=x as Passant;p.rolle="weg";p.ansprechbar=false;p.collision_layer=0;p.remove_from_group("leute");w.tween_method(p.fig.deckung,1.0,0.0,dauer)
		for m in netze_von(x):if m.visible:Spiel.welt.uebergang.aus(m,dauer)
	elif x is Tier:w.tween_method((x as Tier).deckung,1.0,0.0,dauer)
	else:
		if x is Fahrzeug:x.collision_layer=0
		for m in netze_von(x):if m.visible and Spiel.welt.uebergang:Spiel.welt.uebergang.aus(m,dauer)
		w.tween_interval(dauer)
	w.tween_callback(x.queue_free)
