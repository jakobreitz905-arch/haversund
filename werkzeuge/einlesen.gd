extends SceneTree
# Liest stadt.bin / licht.bin / stadt.json und schreibt fertige Godot-Dateien nach res://stadt
# Aufruf: godot --headless --path spiel -s werkzeuge/einlesen.gd -- <Quellordner> <Aufgabe>
# Aufgaben: material, licht, vorlagen, teile<k>/<n>, inst
const Q0:="/home/user/lager/bau"
const S:="res://stadt/"
const FL:=["welt","fenster","glas","laub","schild","leucht"]
const FAHR:=["auto_","autorad","bahn","tuer0","tuer1"]
var q:=Q0
var mat:Dictionary={}
func _init()->void:
	var a:=OS.get_cmdline_user_args();if a.size()>0:q=a[0]
	var t0:=Time.get_ticks_msec();var auf:String=a[1] if a.size()>1 else "material"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(S+"vorlagen"))
	if auf=="material":materialien()
	elif auf=="licht":licht()
	elif auf=="vorlagen":lade_material();netze(-1,1)
	elif auf.begins_with("teile"):
		lade_material();var p:=auf.substr(5).split("/");netze(int(p[0]),int(p[1]))
	print(auf," fertig in ",Time.get_ticks_msec()-t0," ms");quit()
func sp(r:Resource,n:String,k:=true)->void:
	var e:=ResourceSaver.save(r,S+n,ResourceSaver.FLAG_COMPRESS if k else 0);if e!=OK:push_error("Speichern "+n+" "+str(e))
func materialien()->void:
	for n in ["welt","fenster","glas","laub","schatten","schild","leucht","fahrzeug","leucht_auto","wasser","raum"]:
		var m:=ShaderMaterial.new();m.shader=load("res://shader/"+n+".gdshader")
		if n=="laub":m.set_shader_parameter("atlas",load("res://texturen/laub.png"))
		if n=="schild":m.set_shader_parameter("atlas",load("res://texturen/schilder.png"))
		if n=="wasser":m.set_shader_parameter("wellen",load("res://texturen/wellen.png"))
		sp(m,"m_"+n+".tres",false)
func lade_material()->void:
	for n in ["welt","fenster","glas","laub","schatten","schild","leucht","fahrzeug","leucht_auto","raum"]:mat[n]=load(S+"m_"+n+".tres")
func stapel(b:Array[Image],n:String)->void:
	# Schichten untereinander in ein Bild; das Spiel macht daraus eine 3D-Textur
	var w:=b[0].get_width();var h:=b[0].get_height();var d:=PackedByteArray()
	for i in b:d.append_array(i.get_data())
	sp(Image.create_from_data(w,h*b.size(),false,b[0].get_format(),d),n)
func licht()->void:
	var f:=FileAccess.open(q+"/licht.bin",FileAccess.READ);var N:=1024;var a:Array[Image]=[];var b:Array[Image]=[]
	for h in 8:
		a.append(Image.create_from_data(N,N,false,Image.FORMAT_RGBA8,f.get_buffer(N*N*4)))
		var i:=Image.create_from_data(N,N,false,Image.FORMAT_RGBA8,f.get_buffer(N*N*4));i.resize(N/2,N/2,Image.INTERPOLATE_BILINEAR);b.append(i)
	stapel(a,"licht_a.res");stapel(b,"licht_b.res")
	var hi:=Image.create_from_data(N,N,false,Image.FORMAT_RF,f.get_buffer(N*N*4));hi.convert(Image.FORMAT_RH);sp(hi,"boden_bild.res")
	for k in ["horizont_a","horizont_b"]:sp(Image.create_from_data(N,N,false,Image.FORMAT_RGBA8,f.get_buffer(N*N*4)),k+".res")
	sp(Image.create_from_data(N,N,false,Image.FORMAT_L8,f.get_buffer(N*N)),"boden_art.res")
	var rf:=FileAccess.open(q+"/rasen.raw",FileAccess.READ);sp(Image.create_from_data(2048,2048,false,Image.FORMAT_RG8,rf.get_buffer(2048*2048*2)),"rasen.res")
	var j:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://daten/himmel.json"));var d:=FileAccess.get_file_as_bytes("res://daten/himmel.bin");var na:=int(j.na);var ne:=int(j.ne);var ns:=int(j.ns)
	sp(Image.create_from_data(na,ne*ns,false,Image.FORMAT_RGBAH,d),"himmel_lut.res")
func kante(d:float)->float:return d*1.25/1920.0
func lies(f:FileAccess,nur:Callable)->Dictionary:
	var name:=f.get_buffer(f.get_32()).get_string_from_utf8();var o:=Vector3(f.get_float(),f.get_float(),f.get_float());var z:=f.get_32();if z>=0x80000000:z-=0x100000000
	var r:=f.get_float();var fg:=f.get_32();var ja:bool=nur.call(name,z);var m:ArrayMesh=ArrayMesh.new() if ja else null;var boden:=name.begins_with("boden_") or name=="umland";var fern:=name.begins_with("fern_");var faces:=PackedVector3Array()
	var klein:bool=r>0.0 and r<=80.0
	for s in 6:
		var nv:=f.get_32();if nv==0:continue
		var c:=[f.get_32(),f.get_32(),f.get_32()]
		if not ja:f.seek(f.get_position()+nv*72+4*(c[0]+c[1]+c[2]));continue
		var A:=[];A.resize(Mesh.ARRAY_MAX);A[Mesh.ARRAY_VERTEX]=f.get_buffer(nv*12).to_vector3_array();A[Mesh.ARRAY_NORMAL]=f.get_buffer(nv*12).to_vector3_array();A[Mesh.ARRAY_TANGENT]=f.get_buffer(nv*16).to_float32_array();A[Mesh.ARRAY_TEX_UV]=f.get_buffer(nv*8).to_vector2_array();A[Mesh.ARRAY_COLOR]=f.get_buffer(nv*16).to_color_array();A[Mesh.ARRAY_CUSTOM0]=f.get_buffer(nv*4);A[Mesh.ARRAY_CUSTOM1]=f.get_buffer(nv*4)
		A[Mesh.ARRAY_INDEX]=f.get_buffer(c[0]*4).to_int32_array();var i1:=f.get_buffer(c[1]*4).to_int32_array();var i2:=f.get_buffer(c[2]*4).to_int32_array()
		var l:={}
		if not boden and not fern:
			# Inhalt vergleichen, nicht die Anzahl: Laeden haben in der Ferne mehr Fensterflaechen als nah (dort echtes Glas)
			var i0:PackedInt32Array=A[Mesh.ARRAY_INDEX]
			var baum:=name.begins_with("fichte") or name.begins_with("kiefer") or name.begins_with("birke") or name.begins_with("linde")
			if i1.size()>0 and i1!=i0:l[kante(16.0 if klein else (44.0 if baum else 34.0))]=i1
			if i2.size()>0 and i2!=(i1 if i1.size()>0 else i0):l[kante(36.0 if klein else (110.0 if baum else 92.0))]=i2
			var nl:=0;for e in l:nl=maxi(nl,(l[e] as PackedInt32Array).size())
			if nl>=i0.size():
				while i0.size()<=nl:i0.append_array(PackedInt32Array([0,0,0]))   # Godot verlangt nah mehr Dreiecke als fern: mit leeren auffuellen
				A[Mesh.ARRAY_INDEX]=i0
		if s==0 and boden:
			var v:PackedVector3Array=A[Mesh.ARRAY_VERTEX]
			for i in (A[Mesh.ARRAY_INDEX] as PackedInt32Array):faces.append(v[i])
		var flags:=0
		if not boden:flags|=Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,A,[],l,flags)
		var mn:String=FL[s]
		if s==0 or s==5:
			for p in FAHR:
				if name.begins_with(p):mn="fahrzeug" if s==0 else "leucht_auto"
		if fg&2 and s==0:mn="raum"
		if name.ends_with("_schatten"):mn="schatten"
		m.surface_set_material(m.get_surface_count()-1,mat[mn])
	return {"n":name,"o":o,"z":z,"r":r,"f":fg,"m":m,"faces":faces}
func netze(k:int,von:int)->void:
	var f:=FileAccess.open(q+"/stadt.bin",FileAccess.READ);assert(f.get_32()==0x48565331)
	var nt:=f.get_32();var W:Array[Node3D]=[];var fernk:={}
	# 16 Regionen zu 256 m; dieser Lauf bearbeitet jede von-te
	var reg:=func(z:int)->int:return ((z>>4)>>2)*4+((z&15)>>2)
	for i in 16:var n:=Node3D.new();n.name="region_%d"%i;W.append(n)
	var kinder:={}
	for i in nt:
		var d:=lies(f,func(_n,z):return k>=0 and (reg.call(z) if z>=0 else 0)%von==k)
		if d.m==null or d.m.get_surface_count()==0:continue
		var r:int=reg.call(d.z) if d.z>=0 else 0;var mi:=MeshInstance3D.new();mi.name=d.n;mi.mesh=d.m;mi.position=d.o;W[r].add_child(mi);mi.owner=W[r]
		mi.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON if d.f&1 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.physics_interpolation_mode=Node.PHYSICS_INTERPOLATION_MODE_OFF;mi.gi_mode=GeometryInstance3D.GI_MODE_DISABLED
		if d.r>0.0:mi.visibility_range_end=d.r+20.0;mi.visibility_range_end_margin=4.0
		if d.n.begins_with("fern_"):fernk[d.z]=mi;mi.visibility_range_begin=172.0;mi.visibility_range_begin_margin=6.0;mi.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		elif not (d.f&2) and d.r<=0.0 and not d.n.begins_with("boden_") and d.z>=0:
			if not kinder.has(d.z):kinder[d.z]=[]
			kinder[d.z].append(mi)
		if d.faces.size()>0 and d.n!="umland":
			var cs:=ConcavePolygonShape3D.new();cs.set_faces(d.faces);var b:=StaticBody3D.new();b.name="b_"+d.n;b.position=d.o;b.collision_layer=1;b.collision_mask=0;var c:=CollisionShape3D.new();c.shape=cs;b.add_child(c);W[r].add_child(b);b.owner=W[r];c.owner=W[r]
		if d.f&2:mi.add_to_group("raum",true)
	for z in fernk:
		if kinder.has(z):
			for mi in kinder[z]:mi.visibility_parent=mi.get_path_to(fernk[z])
	if k>=0:
		for i in 16:
			if i%von!=k:continue
			var p:=PackedScene.new();p.pack(W[i]);sp(p,"region_%d.scn"%i)
		return
	# Vorlagen und Instanzen
	var np:=f.get_32();var V:=[]
	for i in np:
		var d:=lies(f,func(_n,_z):return true);V.append(d);d.m.resource_name=d.n;sp(d.m,"vorlagen/"+d.n+".res");d.m=load(S+"vorlagen/"+d.n+".res")
	var form:={};for d in V:form[d.n]=d
	var ng:=f.get_32();var R:Array[Node3D]=[]
	for i in 16:var n:=Node3D.new();n.name="dinge_%d"%i;R.append(n)
	for i in ng:
		var pi:=f.get_32();var n:=f.get_32();var c:=Vector3(f.get_float(),f.get_float(),f.get_float());var buf:=f.get_buffer(n*64).to_float32_array();var d:Dictionary=V[pi]
		var mm:=MultiMesh.new();mm.transform_format=MultiMesh.TRANSFORM_3D;mm.use_colors=true;mm.mesh=d.m;mm.instance_count=n;mm.buffer=buf
		var mi:=MultiMeshInstance3D.new();mi.multimesh=mm;mi.position=c;mi.name="%s_%d"%[d.n,i];mi.physics_interpolation_mode=Node.PHYSICS_INTERPOLATION_MODE_OFF;mi.gi_mode=GeometryInstance3D.GI_MODE_DISABLED
		mi.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON if d.f&1 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if d.r>0.0:mi.visibility_range_end=d.r+(12.0 if d.r<=60.0 else 30.0);mi.visibility_range_end_margin=3.0
		var g:=clampi(int((c.z+512)/256),0,3)*4+clampi(int((c.x+512)/256),0,3);R[g].add_child(mi);mi.owner=R[g]
		if form.has(d.n+"_schatten"):
			# Baeume: sichtbar ohne Schatten, dazu eine schlichte Form, die nur in der Schattenkarte vorkommt
			var m2:MultiMesh=mm.duplicate();m2.mesh=form[d.n+"_schatten"].m;var ms:MultiMeshInstance3D=mi.duplicate();ms.multimesh=m2;ms.name=str(mi.name)+"_schatten";ms.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY;R[g].add_child(ms);ms.owner=R[g]
	for i in 16:var p:=PackedScene.new();p.pack(R[i]);sp(p,"dinge_%d.scn"%i)
	# Kollision und Verdecker
	var nk:=f.get_32();var o:=FileAccess.open(S+"kasten.bin",FileAccess.WRITE);o.store_32(nk);o.store_buffer(f.get_buffer(nk*52));o.close()
	var nv:=f.get_32();var vs:=PackedVector3Array();var ix:=PackedInt32Array()
	for i in nv:
		var x:=f.get_float();var y:=f.get_float();var z:=f.get_float();var h:=f.get_float();var w:=f.get_float();var b:=f.get_float();var t:=f.get_float();if b<=0.0:continue
		var bs:=Basis(Vector3.UP,w);var e:=vs.size();for p in 8:vs.append(Vector3(x,y,z)+bs*Vector3((b*.5-.35)*(1 if p&1 else -1),h-.3 if p&2 else -1.0,(t*.5-.45)*(1 if p&4 else -1)))
		for tr in [0,1,3,0,3,2,4,6,7,4,7,5,0,2,6,0,6,4,1,5,7,1,7,3,2,3,7,2,7,6]:ix.append(e+tr)
	var oc:=ArrayOccluder3D.new();oc.set_arrays(vs,ix);sp(oc,"verdecker.res");print("Vorlagen ",np," Gruppen ",ng," Kaesten ",nk," Verdecker ",nv)
