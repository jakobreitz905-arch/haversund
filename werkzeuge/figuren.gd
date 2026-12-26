extends SceneTree
# Baut spielfertige Figuren und die gemeinsame Bewegungsbibliothek aus den Rocketbox-Dateien (MIT, Microsoft)
# und der Universal Animation Library (CC0, Quaternius).
# Aufruf: godot --headless --path spiel -s werkzeuge/figuren.gd -- figur <Name> [...]   |   -- bewegung
const R:="/home/user/lager/rocketbox/"
const UAL:="/home/user/lager/quaternius/UAL1_Standard.glb"
const Z:="res://figuren/"
const TEIL:={"body":"koerper","head":"kopf","opacity":"haar","helmet":"helm","tools":"werkzeug","equipment":"ausruestung","equpiment":"ausruestung","hat":"hut","glasses":"brille"}
var KN:Array[String]=[]
func finde(n:Node,k:String)->Array:
	var r:=[]
	if n.is_class(k):r.append(n)
	for c in n.get_children():r.append_array(finde(c,k))
	return r
func _init()->void:
	KN=["Bip01","Bip01 Pelvis","Bip01 Spine","Bip01 Spine1","Bip01 Spine2","Bip01 Neck","Bip01 Head"]
	for s in ["L","R"]:
		for b in ["Clavicle","UpperArm","Forearm","Hand"]:KN.append("Bip01 %s %s"%[s,b])
		for f in 5:for g in ["","1","2"]:KN.append("Bip01 %s Finger%d%s"%[s,f,g])
		for b in ["Thigh","Calf","Foot","Toe0"]:KN.append("Bip01 %s %s"%[s,b])
	var a:=OS.get_cmdline_user_args()
	if a.size()>1 and a[0]=="figur":
		for i in range(1,a.size()):figur(a[i])

	quit()
func welt_lage(n:Node3D,bis:Node)->Transform3D:
	var t:=n.transform;var p:=n.get_parent()
	while p and p!=bis:
		if p is Node3D:t=(p as Node3D).transform*t
		p=p.get_parent()
	return t
func hole_fbx(p:String)->Node:
	var d:=FBXDocument.new();var st:=FBXState.new();var e:=d.append_from_file(p,st)
	if e!=OK:push_error("FBX "+p);return null
	return d.generate_scene(st,30.0)
# Skelett in Spielausrichtung (Y oben, Blick nach -Z): globale Ruhelagen aus der Bindepose
func ruhelagen(sk:Skeleton3D,F:Transform3D,haut:Skin,ML:Transform3D)->Array[Transform3D]:
	var g:Array[Transform3D]=[];var bind:={}
	if haut:
		for i in haut.get_bind_count():
			var n:=haut.get_bind_name(i);var b:=sk.find_bone(n) if n!="" else haut.get_bind_bone(i);bind[b]=ML*haut.get_bind_pose(i).affine_inverse()
	for i in sk.get_bone_count():
		var t:Transform3D
		if bind.has(i):t=bind[i]
		else:
			var p:=sk.get_bone_parent(i);t=(g[p] if p>=0 else Transform3D.IDENTITY)*sk.get_bone_rest(i) if p>=0 and not F==Transform3D.IDENTITY else sk.get_bone_global_rest(i)
			if p>=0:t=g[p]*sk.get_bone_rest(i);g.append(t);continue
		var q:=F*t;g.append(Transform3D(q.basis.orthonormalized(),q.origin))
	return g
## Mitte des Schaedels: Kopfpunkte oberhalb des Kopfgelenks
func kopfmitte(m:Mesh,tr:Transform3D,ko:Vector3)->Vector3:
	var lo:=Vector3.INF;var hi:=-Vector3.INF
	for i in m.get_surface_count():
		if not String(m.surface_get_material(i).resource_name).ends_with("_head"):continue
		for q in (m.surface_get_arrays(i)[Mesh.ARRAY_VERTEX] as PackedVector3Array):
			var p:=tr*q
			if p.y>ko.y+.05:lo=lo.min(p);hi=hi.max(p)
	return (lo+hi)*.5 if lo.x<hi.x else ko+Vector3.UP*.1
## Haarstreifen sind flache Karten. Mit den Normalen einer Kapsel um Kopf und Hals wirken sie wie eine zusammenhaengende Frisur statt wie einzelne Platten
func haar_glatt(A:Array,kopf:Vector3,hals:Vector3)->void:
	var v:PackedVector3Array=A[Mesh.ARRAY_VERTEX];var n:PackedVector3Array=A[Mesh.ARRAY_NORMAL];var unten:=Vector3(kopf.x,hals.y-.22,kopf.z+.02)
	for k in v.size():
		var a:=Geometry3D.get_closest_point_to_segment(v[k],kopf,unten);var w:=(v[k]-a).normalized();var c:=n[k] if n[k].dot(w)>0.0 else -n[k];n[k]=(w*.80+c*.20).normalized()
	A[Mesh.ARRAY_NORMAL]=n
func figur(name:String)->void:
	var o:=R+"avatare/"+name+"/";var fbx:=""
	for f in DirAccess.get_files_at(o):if f.ends_with(".fbx"):fbx=o+f
	var s:=hole_fbx(fbx);var sk:Skeleton3D=finde(s,"Skeleton3D")[0];var mi:MeshInstance3D=finde(s,"MeshInstance3D")[0];var skin:=mi.skin
	var F:=Transform3D(Basis(Vector3.UP,PI),Vector3.ZERO)*welt_lage(sk,s)
	# Knochenmatrizen der Ruhelage: mesh -> Skelettraum
	var M:Array[Transform3D]=[];M.resize(skin.get_bind_count());var zu:PackedInt32Array=[];var abw:=0.0
	for i in skin.get_bind_count():
		var n:=skin.get_bind_name(i);var b:=sk.find_bone(n) if n!="" else skin.get_bind_bone(i);zu.append(b);M[i]=sk.get_bone_global_rest(b)*skin.get_bind_pose(i)
		abw=maxf(abw,(M[i].origin-M[0].origin).length()+(M[i].basis.x-M[0].basis.x).length())
	var MB:Transform3D=M[0] # Bindelage ist fuer alle Knochen gleich, wenn Ruhelage=Bindelage
	var nsk:=Skeleton3D.new();nsk.name="Skelett";var g:Array[Transform3D]=[]
	for i in sk.get_bone_count():
		var q:=F*sk.get_bone_global_rest(i);g.append(Transform3D(q.basis.orthonormalized(),q.origin))
	for i in sk.get_bone_count():
		nsk.add_bone(sk.get_bone_name(i));var p:=sk.get_bone_parent(i);if p>=0:nsk.set_bone_parent(i,p)
		var r:=(g[p].affine_inverse()*g[i]) if p>=0 else g[i];nsk.set_bone_rest(i,r);nsk.set_bone_pose(i,r)
	var nskin:=Skin.new();for i in skin.get_bind_count():nskin.add_named_bind(sk.get_bone_name(zu[i]),g[zu[i]].affine_inverse())
	var im:=ImporterMesh.new();var tr:=F*MB;var trn:=tr.basis.orthonormalized();var spiegel:=tr.basis.determinant()<0.0;var z:="";var tief:=1e9;var hoch:=-1e9
	for i in mi.mesh.get_surface_count():
		var mn:String=mi.mesh.surface_get_material(i).resource_name;var te:=mn.get_slice("_",mn.get_slice_count("_")-1)
		if not TEIL.has(te):z+=" (ohne %s)"%te;continue
		var A:Array=mi.mesh.surface_get_arrays(i);var v:PackedVector3Array=A[Mesh.ARRAY_VERTEX];var n:PackedVector3Array=A[Mesh.ARRAY_NORMAL]
		for k in v.size():v[k]=tr*v[k];n[k]=(trn*n[k]).normalized();tief=minf(tief,v[k].y);hoch=maxf(hoch,v[k].y)
		A[Mesh.ARRAY_VERTEX]=v;A[Mesh.ARRAY_NORMAL]=n
		var st:=SurfaceTool.new();A[Mesh.ARRAY_TANGENT]=null
		for k in [Mesh.ARRAY_COLOR,Mesh.ARRAY_TEX_UV2,Mesh.ARRAY_CUSTOM0,Mesh.ARRAY_CUSTOM1]:A[k]=null
		if spiegel:push_warning("gespiegelt")
		st.create_from_arrays(A);st.generate_tangents();A=st.commit_to_arrays()
		var t:String=TEIL[te];var m:=ShaderMaterial.new();var haar:=t in ["haar","brille"]
		if t=="haar":haar_glatt(A,kopfmitte(mi.mesh,tr,g[sk.find_bone("Bip01 Head")].origin),g[sk.find_bone("Bip01 Neck")].origin)
		m.shader=load("res://shader/%s.gdshader"%("haar" if haar else ("kopf" if t=="kopf" else "figur")));m.set_shader_parameter("farbe",load(Z+"tex/%s_%s_f.webp"%[name,t]))
		if not haar:
			var np:=Z+"tex/%s_%s_n.webp"%[name,t];m.set_shader_parameter("normale",load(np if ResourceLoader.exists(np) else Z+"tex/flach_n.webp"))
		im.add_surface(Mesh.PRIMITIVE_TRIANGLES,A,[],{},m,t,A[Mesh.ARRAY_BONES].size()/A[Mesh.ARRAY_VERTEX].size()/8*Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS);z+=" %s:%d"%[t,A[Mesh.ARRAY_INDEX].size()/3]
	im.generate_lods(60.0,25.0,[]);var am:=im.get_mesh();for i in am.get_surface_count():z+=" L%d"%im.get_surface_lod_count(i)
	am.custom_aabb=AABB(Vector3(-1.1,-.6,-1.1),Vector3(2.2,2.9,2.2))
	var w:=Node3D.new();w.name=name;w.add_child(nsk);nsk.owner=w;var nm:=MeshInstance3D.new();nm.name="Koerper";nm.mesh=am;nm.skin=nskin;nsk.add_child(nm);nm.owner=w;nm.skeleton=NodePath("..");nm.gi_mode=GeometryInstance3D.GI_MODE_DISABLED
	var bein:=(g[sk.find_bone("Bip01 L Thigh")].origin-g[sk.find_bone("Bip01 L Calf")].origin).length()+(g[sk.find_bone("Bip01 L Calf")].origin-g[sk.find_bone("Bip01 L Foot")].origin).length()
	nsk.motion_scale=bein;nsk.modifier_callback_mode_process=Skeleton3D.MODIFIER_CALLBACK_MODE_PROCESS_MANUAL if false else Skeleton3D.MODIFIER_CALLBACK_MODE_PROCESS_IDLE
	var ps:=PackedScene.new();ps.pack(w);ResourceSaver.save(ps,Z+name+".scn",ResourceSaver.FLAG_COMPRESS)
	print("%s: Bein %.3f, y %.2f..%.2f, Abweichung %.4f, Augen z %.2f, Vater Bein %s;%s"%[name,bein,tief,hoch,abw,g[sk.find_bone("Bip01 LEye")].origin.z if sk.find_bone("Bip01 LEye")>=0 else 9.9,sk.get_bone_name(sk.get_bone_parent(sk.find_bone("Bip01 L Thigh"))),z]);s.free();w.free()
