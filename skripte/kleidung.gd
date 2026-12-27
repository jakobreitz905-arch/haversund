class_name Kleidung extends RefCounted
## Farben fuer Jacke, Hose, Schuhe und Haare der Spielfigur. Aus den Knochen wird einmal je Modell eine Maske in die Eckfarben gerechnet
## (r Oberteil, g Hose, b Schuhe), der Hautton aus daten/kleider.json haelt Haende und nackte Arme frei.
const FARBEN:=[["Original",""],["Schwarz","17181b"],["Marine","1d2f4f"],["Seeblau","2f6f8f"],["Tannengrün","1f4a36"],["Oliv","5a5a2c"],["Senf","b07a1c"],["Rost","9c3f1a"],["Signalrot","b01f1c"],["Bordeaux","5a1524"],["Flieder","7a5a93"],["Sand","b39a70"],["Creme","ddd2b8"],["Weiß","ecebe6"],["Grau","6c7075"]]
const HAARE:=[["Original",""],["Schwarz","14110f"],["Dunkelbraun","3a2417"],["Kastanie","6a3519"],["Rot","a8431a"],["Blond","c79a55"],["Silber","b9bbbd"],["Seegrün","2c7a6c"],["Pflaume","5b2a55"]]
const FIGUREN:=["Female_Adult_04","Male_Adult_20","Female_Adult_07","Male_Adult_04","Female_Adult_01","Male_Adult_01","Female_Adult_12","Male_Adult_12","Female_Adult_05","Male_Adult_07","Female_Adult_08","Male_Adult_14"]
static var _netze:={}
static var _mass:Dictionary={}
## Knochennummer im Skin -> 0 Haut, 1 oben, 2 unten, 3 Schuhe
static func gruppen(sk:Skeleton3D,skin:Skin)->PackedInt32Array:
	var o:PackedInt32Array=[]
	for i in skin.get_bind_count():
		var n:=String(skin.get_bind_name(i));if n=="":n=sk.get_bone_name(skin.get_bind_bone(i))
		var g:=1
		if "Hand" in n or "Finger" in n or "Head" in n or "Neck" in n or "Eye" in n or "Jaw" in n or "Lip" in n:g=0
		elif "Foot" in n or "Toe" in n:g=3
		elif "Thigh" in n or "Calf" in n or "Pelvis" in n or n=="Bip01":g=2
		o.append(g)
	return o
static func maske(a:Array,i:int,g:PackedInt32Array)->Color:
	var c:=Color(0,0,0,0);var bo:PackedInt32Array=a[Mesh.ARRAY_BONES];var ge:PackedFloat32Array=a[Mesh.ARRAY_WEIGHTS]
	for k in 4:
		var w:=ge[i*4+k];if w<=0.0:continue
		match g[bo[i*4+k]]:
			0:c.a+=w
			1:c.r+=w
			2:c.g+=w
			3:c.b+=w
	return c
static func _netz(f:Figur)->ArrayMesh:
	if _netze.has(f.modell):return _netze[f.modell]
	var alt:Mesh=f.netz.mesh;var g:=gruppen(f.sk,f.netz.skin);var neu:=ArrayMesh.new()
	for s in alt.get_surface_count():
		var a:=alt.surface_get_arrays(s)
		if s==0:
			var c:PackedColorArray=[];c.resize((a[0] as PackedVector3Array).size());var fr:PackedColorArray=a[Mesh.ARRAY_COLOR] if a[Mesh.ARRAY_COLOR]!=null else PackedColorArray()
			for i in c.size():var m:=maske(a,i,g);c[i]=Color(m.r,m.g,m.b,fr[i].a if i<fr.size() else 1.0)   # a: vorgerechnete Verschattung
			a[Mesh.ARRAY_COLOR]=c
		neu.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a);neu.surface_set_material(s,alt.surface_get_material(s));neu.surface_set_name(s,(alt as ArrayMesh).surface_get_name(s))
	if alt is ArrayMesh:neu.custom_aabb=(alt as ArrayMesh).custom_aabb   # gross genug fuer jede Haltung
	_netze[f.modell]=neu;return neu
static func _lin(h:String)->Color:return Color(h).srgb_to_linear()
static func farbig(l:Dictionary)->bool:
	for k in ["oben","unten","schuhe","haar"]:if String(l.get(k,""))!="":return true
	return false
static func anwenden(f:Figur,l:Dictionary)->void:
	if _mass.is_empty():_mass=JSON.parse_string(FileAccess.get_file_as_string("res://daten/kleider.json"))
	if not _mass.has(f.modell):return
	if not farbig(l):
		for s in f.netz.mesh.get_surface_count():f.netz.set_surface_override_material(s,null)
		return
	var d:Dictionary=_mass[f.modell];if f.netz.mesh!=_netz(f):f.netz.mesh=_netz(f)
	var m:ShaderMaterial=f.netz.mesh.surface_get_material(0).duplicate();m.set_shader_parameter("hautton",Vector3(d.haut[0],d.haut[1],d.haut[2]))
	for k in [["oben","kleid_o"],["unten","kleid_u"],["schuhe","kleid_s"]]:
		var h:=String(l.get(k[0],""));if h=="":continue
		var c:=_lin(h);var q:Array=d[k[0]];var hell:=maxf(.02,float(q[0])*.3+float(q[1])*.59+float(q[2])*.11);m.set_shader_parameter(k[1],Vector4(c.r,c.g,c.b,hell))
	f.netz.set_surface_override_material(0,m)
	var h:=String(l.get("haar",""))
	for i in f.netz.mesh.get_surface_count():
		var n:=(f.netz.mesh as ArrayMesh).surface_get_name(i);if n!="haar" and n!="kopf":continue
		if h=="":f.netz.set_surface_override_material(i,null);continue
		var hm:=f.netz.mesh.surface_get_material(i).duplicate() as ShaderMaterial;var c:=_lin(h)
		if n=="haar":hm.set_shader_parameter("haarfarbe",Vector4(c.r,c.g,c.b,1.0));hm.set_shader_parameter("dunkel",0.0)
		else:hm.set_shader_parameter("haarton",Vector4(c.r,c.g,c.b,float(hm.get_shader_parameter("haarhell")) if hm.get_shader_parameter("haarhell")!=null else .06))
		f.netz.set_surface_override_material(i,hm)
## Laesst sich das Haar faerben? Eigene Haarkarten oder auf den Kopf gemaltes Haar
static func hat_haar(f:Figur)->bool:
	for i in f.netz.mesh.get_surface_count():
		var n:=(f.netz.mesh as ArrayMesh).surface_get_name(i);if n=="haar":return true
		var q:Variant=(f.netz.mesh.surface_get_material(i) as ShaderMaterial).get_shader_parameter("haarfeld");if n=="kopf" and q!=null and float(q)>0.0:return true
	return false
