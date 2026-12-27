extends RefCounted
# Kleine Bilder fuer Inventar, Laden und Werkstatt: texturen/bilder/<name>.png (danach nach webp wandeln)
# Aufruf mit Grafik: godot --path . res://test/skript.tscn -- werkzeuge/bilder_machen.gd
const L:=[["brecheisen","brecheisen",Vector3(1.0,.35,.55),.42,-.9],["schlagholz","schlagholz",Vector3(1.0,.35,.55),.52,-.9],["pistole","pistole",Vector3(1.0,.25,.12),.17,0.0],["revolver","revolver",Vector3(1.0,.25,.12),.19,0.0],["flinte","flinte",Vector3(1.0,.30,.10),.34,0.0],["leuchtpistole","leuchtpistole",Vector3(1.0,.25,.18),.17,0.0],["weste","weste",Vector3(.35,.2,1.0),.40,0.0],["kaffee","becher",Vector3(.6,.45,1.0),.10,0.0]]
func lauf(n:Node)->void:
	Zeit.laeuft=false;var w:=Welt.new();n.add_child(w);Zeit.setze(11.0,.0,.3,0.0);await w.lade_alles(Vector3(0,0,-20))
	var v:=SubViewport.new();v.size=Vector2i(512,512);v.transparent_bg=true;v.own_world_3d=false;v.world_3d=n.get_viewport().world_3d;v.render_target_update_mode=SubViewport.UPDATE_ALWAYS;v.msaa_3d=Viewport.MSAA_8X;n.add_child(v)
	var u:=Environment.new();u.background_mode=Environment.BG_CLEAR_COLOR;u.tonemap_mode=w.himmel.tonemap_mode if w.himmel else 0;u.tonemap_exposure=Zeit.belichtung;var c:=Camera3D.new();c.environment=u;c.near=.02;c.far=60.0;c.fov=22.0;v.add_child(c);c.make_current()
	var o:=Vector3(0,w.boden_y(0,-52)+30.0,-52);var l:=L.duplicate();for a in Garage.PREISE:l.append(["auto_"+a,"auto_"+a,Vector3(-1.0,.40,1.0),2.55,0.0])
	for x in l:
		var h:=Node3D.new();n.add_child(h);h.global_position=o;var m:=MeshInstance3D.new();m.mesh=load("res://stadt/vorlagen/%s.res"%x[1]);h.add_child(m);m.rotation.x=x[4]
		if String(x[0]).begins_with("auto_"):
			var typ:Dictionary={};for t in w.daten.fahrzeuge:if t.name==String(x[0]).trim_prefix("auto_"):typ=t
			var fa:=Color(String(Garage.LACK[Garage.PREISE.keys().find(String(x[0]).trim_prefix("auto_"))][1]));m.set_instance_shader_parameter("lack",fa);m.set_instance_shader_parameter("schmutz",0.0);m.set_instance_shader_parameter("lichter",Vector4.ZERO)
			for i in 4:var r:=MeshInstance3D.new();r.mesh=load("res://stadt/vorlagen/autorad.res");r.scale=Vector3.ONE*(float(typ.rr)/.32);m.add_child(r);r.position=Vector3((float(typ.W)-.10)*(1.0 if i%2==0 else -1.0),float(typ.rr),float(typ.radV) if i<2 else float(typ.radH));if i%2==1:r.rotation.y=PI
		await n.get_tree().process_frame
		var b:=m.get_aabb();var mi:=m.global_transform*b.get_center();var g:=float(x[3])*1.12;c.global_position=mi+(x[2] as Vector3).normalized()*(g/tan(deg_to_rad(11.0)));c.look_at(mi,Vector3.UP);c.far=c.global_position.distance_to(mi)+g*2.2
		for i in 4:await n.get_tree().process_frame
		await RenderingServer.frame_post_draw;var bild:=v.get_texture().get_image();bild.convert(Image.FORMAT_RGBA8);var re:=bild.get_used_rect();if re.size.x>4:bild=bild.get_region(re.grow(6).intersection(Rect2i(0,0,512,512)))
		bild.save_png("%s/sym_%s.png"%[OS.get_environment("AUS"),x[0]]);print(x[0]," ",bild.get_size());h.queue_free()
