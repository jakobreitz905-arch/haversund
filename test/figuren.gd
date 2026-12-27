extends Node
# Zeigt Figuren in verschiedenen Bewegungen: -- Ziel.png breite hoehe stunde  <Reihe aus Modell:Bewegung:Zeitpunkt> ...
func _ready()->void:lauf.call_deferred()
func lauf()->void:
	var a:=OS.get_cmdline_user_args();get_viewport().disable_3d=true;var win:=get_window();win.size=Vector2i(int(a[1]),int(a[2]));win.content_scale_size=win.size;get_viewport().mesh_lod_threshold=float(a[1])/1920.0
	Zeit.laeuft=false;var w:=Welt.new();add_child(w);Zeit.setze(float(a[3]),.2,.42,0.0);await w.lade_alles(Vector3(0,0,-20))
	var c:=Camera3D.new();c.near=.08;c.far=3000;add_child(c);c.make_current();w.kamera_nah=c
	var n:=a.size()-4;var mitte:=Vector3(0,w.boden_y(0,-52),-52);c.fov=float(OS.get_environment("FOV")) if OS.get_environment("FOV")!="" else 40.0
	var figs:=[];var abst:=float(OS.get_environment("ABST")) if OS.get_environment("ABST")!="" else .95
	for i in n:
		var t:=a[4+i].split(":");var f:=Figur.neu(t[0].get_slice("@",0).get_slice("%",0));add_child(f);if "@" in t[0]:f.ergraue(t[0].get_slice("@",1))
		if OS.get_environment("OHNE")!="":   # eine Oberflaeche ausblenden, um Fehler einzukreisen
			for q in f.netz.mesh.get_surface_count():
				if (f.netz.mesh as ArrayMesh).surface_get_name(q) in OS.get_environment("OHNE").split(","):var um:=StandardMaterial3D.new();um.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR;um.albedo_color=Color(0,0,0,0);f.netz.set_surface_override_material(q,um)
		if "%" in t[0]:Kleidung.anwenden(f,{"haar":t[0].get_slice("%",1)})   # Modell%b04a2a: Haare gefaerbt
		var x:=(i-(n-1)*.5)*abst;f.global_position=Vector3(mitte.x+x,w.boden_y(x,mitte.z),mitte.z);f.rotation.y=PI+(float(t[3]) if t.size()>3 else .35);f.fern=1.0
		f.spiele(t[1],0.0,1.0,float(t[2]));f.ap.advance(0.0);f.set_process(false);f.netz.set_instance_shader_parameter("raumlicht",Vector4.ZERO);figs.append(f)
	var bh:=float(OS.get_environment("BLICK")) if OS.get_environment("BLICK")!="" else .92
	c.global_position=mitte+Vector3(0,bh+.3 if bh<1.4 else bh,maxf(n*abst*.78,2.6));c.look_at(mitte+Vector3(0,bh,0));w.lampen_neu(c.global_position);get_viewport().disable_3d=false
	for i in 4:await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(a[0]);print("Bild 0 ",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME));get_tree().quit()
