extends SceneTree
# Rechnet je Eckpunkt aller Figuren vor, wie frei er liegt (Kinn, Kragen, Achseln, Augenhoehlen), und markiert Augen und Lippen.
# Eckfarbe: Kopf r = Auge, g = Lippe, b = Mundraum; Koerper rgb = 1 (Kleidermaske, siehe kleidung.gd); Haar r = Abstand von der Kopfhaut; a = Freiheit
# Aufruf: godot --headless --path . -s werkzeuge/figuren_schatten.gd [-- Name ...]
const STRAHLEN:=40;const WEIT:=.30
func _init()->void:
	var l:=OS.get_cmdline_user_args()
	if l.is_empty():
		for f in DirAccess.get_files_at("res://figuren"):if f.ends_with(".scn") and f[0]==f[0].to_upper():l.append(f.get_basename())
	for n in l:_figur(n)
	quit()
## Zeichnung in der Haarflaeche der Kopftextur: glatte Flaechen sind Glatze, Kopftuch oder Muetze
var _hell:=.06
func _haarfeld(b:Image)->float:
	var g:=b.duplicate() as Image;g.convert(Image.FORMAT_RGB8);g.resize(512,512,Image.INTERPOLATE_LANCZOS);var l:=[];var su:=0.0
	for y in range(30,100,10):
		for x in range(0,200,10):
			var x0:=50+x if x<100 else 262+x;var s:=0.0;var q:=0.0
			for j in 10:for i in 10:var v:=g.get_pixel(x0+i,y+j).get_luminance();s+=v;q+=v*v;su+=g.get_pixel(x0+i,y+j).srgb_to_linear().get_luminance()
			var mi:=s/100.0;l.append(sqrt(maxf(0.0,q/100.0-mi*mi))/(mi+.024))
	_hell=su/14000.0;l.sort();return 1.0 if l[l.size()/2]>.045 else 0.0
func _netz(a:Array)->TriangleMesh:
	var fl:PackedVector3Array=[];for i in a.size():
		var v:PackedVector3Array=a[i][Mesh.ARRAY_VERTEX];for j:int in a[i][Mesh.ARRAY_INDEX]:fl.append(v[j])
	var t:=TriangleMesh.new();t.create_from_faces(fl);return t
func _figur(n:String)->void:
	var pf:="res://figuren/%s.scn"%n;var w:Node3D=(load(pf) as PackedScene).instantiate();var nm:MeshInstance3D=w.get_node("Skelett/Koerper");var m:ArrayMesh=nm.mesh;var fest:=[];var haar:=[];var alle:=[]
	for i in m.get_surface_count():
		var a:=m.surface_get_arrays(i);alle.append(a)
		if m.surface_get_name(i)=="haar":haar.append(a)
		elif m.surface_get_name(i)!="brille":fest.append(a)
	var tf:=_netz(fest);var th:TriangleMesh=_netz(haar) if not haar.is_empty() else null;var ri:PackedVector3Array=[]
	for i in STRAHLEN:   # gleichmaessig auf der Halbkugel, zur Senkrechten hin dichter
		var u:=(i+.5)/STRAHLEN;var r:=sqrt(u);var p:=i*2.399963;ri.append(Vector3(cos(p)*r,sqrt(1.0-u),sin(p)*r))
	var im:=ImporterMesh.new();var mi:=1.0;var sk0:Skeleton3D=w.get_node("Skelett");var mk:=sk0.get_bone_global_rest(sk0.find_bone("Bip01 Head")).origin+Vector3(0,.09,.01)
	for i in alle.size():
		var a:Array=alle[i];var v:PackedVector3Array=a[Mesh.ARRAY_VERTEX];var no:PackedVector3Array=a[Mesh.ARRAY_NORMAL];var bo:PackedInt32Array=a[Mesh.ARRAY_BONES];var ge:PackedFloat32Array=a[Mesh.ARRAY_WEIGHTS];var k:=bo.size()/v.size();var c:PackedColorArray=[];c.resize(v.size());var te:=m.surface_get_name(i)
		for j in v.size():
			var nn:=no[j].normalized();var b:=Basis(Quaternion(Vector3.UP,nn)) if absf(nn.y)<.9999 else (Basis() if nn.y>0.0 else Basis(Vector3.RIGHT,PI));var o:=v[j]+nn*.004;var s:=0.0
			for x in ri:
				var d:=b*x;var t1:=1.0;var h:=tf.intersect_ray(o,d);if not h.is_empty():t1=minf(1.0,o.distance_to(h.position)/WEIT)
				if th and te!="haar":var h2:=th.intersect_ray(o,d);if not h2.is_empty():t1=minf(t1,.45+.55*minf(1.0,o.distance_to(h2.position)/WEIT))
				s+=t1*t1*(3.0-2.0*t1)
			var ao:=s/STRAHLEN;mi=minf(mi,ao);var col:=Color(1,1,1,ao)
			if te=="kopf":
				col=Color(0,0,0,ao);for q in k:
					var g:=ge[j*k+q];if g<=0.0:continue
					var bn:=String(nm.skin.get_bind_name(bo[j*k+q]))
					if bn.ends_with(" LEye") or bn.ends_with(" REye"):col.r+=g
					elif "Lip" in bn:col.g+=g
					elif "Tongue" in bn:col.b+=g
			elif te=="haar":
				var h3:=tf.intersect_ray(v[j]+nn*.12,-nn);col=Color(clampf(((v[j]+nn*.12).distance_to(h3.position)-.12)/.05,0,1) if not h3.is_empty() else 1.0,atan2(v[j].x-mk.x,-(v[j].z-mk.z))/TAU+.5,clampf((v[j].y-mk.y+.30)/.55,0.0,1.0),ao)
			c[j]=col
		a[Mesh.ARRAY_COLOR]=c;im.add_surface(Mesh.PRIMITIVE_TRIANGLES,a,[],{},m.surface_get_material(i),te,k/8*Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS)
	# Hautton des Gesichts: Mittelwert ueber die Eckpunkte, die nach vorn zeigen und zwischen Kinn und Brauen liegen
	for i in alle.size():
		if m.surface_get_name(i)=="haar":
			var hb:=Image.load_from_file(ProjectSettings.globalize_path("res://figuren/tex/%s_haar_f.webp"%n));hb.resize(128,128);var hs:=0.0;var hz:=0.0
			for y in 128:for x in 128:var co:=hb.get_pixel(x,y);if co.a>.6 and co.v>.012:hs+=co.srgb_to_linear().get_luminance();hz+=1.0
			var hell:=hs/maxf(hz,1.0);(m.surface_get_material(i) as ShaderMaterial).set_shader_parameter("dunkel",smoothstep(.022,.008,hell));(m.surface_get_material(i) as ShaderMaterial).set_shader_parameter("hell",hell);print("   Haar hell %.4f"%hell)
		if m.surface_get_name(i)!="kopf":continue
		var bild:=Image.load_from_file(ProjectSettings.globalize_path("res://figuren/tex/%s_kopf_f.webp"%n));if bild==null:continue
		var sk:Skeleton3D=w.get_node("Skelett");var ko:=sk.get_bone_global_rest(sk.find_bone("Bip01 Head")).origin;var a:Array=alle[i];var su:=Vector3.ZERO;var za:=0.0;var li:=[]
		for j in (a[0] as PackedVector3Array).size():
			var p:Vector3=a[0][j]-ko;var nn:Vector3=a[1][j];if nn.z>-.45 or absf(p.x)>.055 or p.y<-.02 or p.y>.13 or a[Mesh.ARRAY_COLOR][j].r>.1 or a[Mesh.ARRAY_COLOR][j].b>.1:continue
			var u:Vector2=a[Mesh.ARRAY_TEX_UV][j];var co:=bild.get_pixel(int(fposmod(u.x,1.0)*(bild.get_width()-1)),int(fposmod(u.y,1.0)*(bild.get_height()-1))).srgb_to_linear();li.append([co.get_luminance(),co])
		li.sort_custom(func(x,y):return x[0]<y[0]);for j in range(li.size()*2/5,li.size()*4/5):var co:Color=li[j][1];su+=Vector3(co.r,co.g,co.b);za+=1.0
		if za>0.0:
			for k2 in alle.size():if m.surface_get_name(k2) in ["kopf","koerper"]:(m.surface_get_material(k2) as ShaderMaterial).set_shader_parameter("kopfhaut",su/za)
		(m.surface_get_material(i) as ShaderMaterial).set_shader_parameter("haarfeld",_haarfeld(bild));(m.surface_get_material(i) as ShaderMaterial).set_shader_parameter("haarhell",maxf(_hell,.006));print("   Hautton ",(su/za).snapped(Vector3.ONE*.001)," aus ",za)
	im.generate_lods(60.0,25.0,[]);var am:=im.get_mesh();am.custom_aabb=m.custom_aabb;nm.mesh=am
	var ps:=PackedScene.new();ps.pack(w);ResourceSaver.save(ps,pf,ResourceSaver.FLAG_COMPRESS);print("%s dunkelste Stelle %.2f"%[n,mi]);w.free()
