class_name Vorwaermen extends RefCounted
## Zeichnet hinter dem Ladebild jedes Material und jeden Effekt einmal. Sonst uebersetzt der Grafikchip die Shader erst,
## wenn sie zum ersten Mal vorkommen, und das Spiel bleibt mitten im Laufen kurz stehen (auf dem Mac besonders deutlich).
const NETZE:=["laterne","birke0","birke0_schatten","fichte0","fichte0_schatten","auto_kombi","auto_wache","autorad","tuer0","tuer1","stand0","rucksack","weste","auto_flitzer","tafel_t_cafe","kistenstapel","waesche0","wimpel10","handy","pistole","rucksack","strandkorb0","kutter0","flaschenpost"]
static func los(w:Welt,c:Camera3D)->void:
	var b:=Node3D.new();w.add_child(b);var vor:=-c.global_basis.z;var o:=c.global_position+vor*4.0;var alles:Array[GeometryInstance3D]=[];var i:=0
	for r in w.regionen:
		# Je ein Haus, Boden, Innenraum der ersten Regionen: deckt Fenster-, Raum- und Bodenmaterial ab
		for m in r.get_children():
			if m is MeshInstance3D and (str(m.name).begins_with("haus_") or str(m.name).begins_with("innen_") or str(m.name).begins_with("boden_")) and i<14:i+=1;alles.append(_netz(b,(m as MeshInstance3D).mesh,o))
	for n:String in NETZE:
		var p:="res://stadt/vorlagen/%s.res"%n
		if not ResourceLoader.exists(p):continue
		var me:Mesh=load(p);alles.append(_netz(b,me,o));var mm:=MultiMesh.new();mm.transform_format=MultiMesh.TRANSFORM_3D;mm.use_colors=true;mm.mesh=me;mm.instance_count=1;mm.set_instance_color(0,Color.WHITE);var mi:=MultiMeshInstance3D.new();mi.multimesh=mm;b.add_child(mi);mi.global_position=o;alles.append(mi)
	for a in alles:   # Fassungen fuer das weiche Ueberblenden
		var z:=a.duplicate() as GeometryInstance3D
		if z is MultiMeshInstance3D:var m2:=MultiMesh.new();m2.transform_format=MultiMesh.TRANSFORM_3D;m2.use_colors=true;m2.mesh=z.multimesh.mesh;m2.instance_count=1;m2.set_instance_color(0,Color.WHITE);z.multimesh=m2
		b.add_child(z);z.global_position=o;Uebergang.raster(z,true);z.set_instance_shader_parameter("blende",.5)
	var l:Array[Figur]=[]
	for n in ["Male_Adult_04","Female_Adult_04","Police_Male_03"]:var f:=Figur.neu(n);b.add_child(f);f.global_position=o+Vector3.DOWN*1.5;f.deckung(.5 if l.is_empty() else 1.0);l.append(f)
	for f in 2:var fl:=Szenen.flamme(1.0);b.add_child(fl);fl.global_position=o
	var li:=SpotLight3D.new();li.light_energy=.01;b.add_child(li);li.global_position=o-vor*2.0;li.look_at(o);var om:=OmniLight3D.new();om.light_energy=.01;b.add_child(om);om.global_position=o
	Wirkung.probe(o);var opt:=c.attributes as CameraAttributesPractical
	if opt and Einstellungen.unschaerfe and Einstellungen.stufe>0:opt.dof_blur_far_enabled=true;opt.dof_blur_near_enabled=true
	for k in 4:await w.get_tree().process_frame
	if opt:opt.dof_blur_far_enabled=false;opt.dof_blur_near_enabled=false
	await w.get_tree().process_frame;b.queue_free()
static func _netz(b:Node3D,m:Mesh,o:Vector3)->MeshInstance3D:var i:=MeshInstance3D.new();i.mesh=m;b.add_child(i);i.global_position=o;return i
