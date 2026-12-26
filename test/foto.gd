extends Node
# Testbilder: godot --path spiel res://test/foto.tscn -- <Ziel.png> <breite> <hoehe> <stunde> <nass> <wolken> x y z gier neig bildwinkel [x y z ...]
func _ready()->void:lauf.call_deferred()
func lauf()->void:
	var a:=OS.get_cmdline_user_args();var v:=PackedFloat32Array()
	for i in range(1,a.size()):v.append(float(a[i]))
	get_viewport().disable_3d=true # 3D erst nach dem Laden zeichnen (Ladefaeden brauchen die laufende Zeichenschleife)
	var win:=get_window();win.size=Vector2i(int(v[0]),int(v[1]));win.content_scale_size=win.size;get_viewport().mesh_lod_threshold=v[0]/1920.0;var t0:=Time.get_ticks_msec()
	Zeit.laeuft=false;var w:=Welt.new();add_child(w);var c:=Camera3D.new();c.near=.08;c.far=4000;add_child(c);c.make_current();w.kamera_nah=c
	Zeit.setze(v[2],v[3],v[4],0.0);await w.lade_alles();print("geladen ",Time.get_ticks_msec()-t0)
	# je Ansicht: x y z gier neig bildwinkel stunde nass
	var k:=0;var i0:=5
	if OS.get_environment("BEL")!="":Zeit.anpassung=float(OS.get_environment("BEL"))
	if OS.get_environment("OCC")=="0":get_viewport().use_occlusion_culling=false
	while i0+7<v.size():
		c.global_position=Vector3(v[i0],v[i0+1],v[i0+2]);c.rotation=Vector3(deg_to_rad(v[i0+4]),deg_to_rad(v[i0+3]),0);c.fov=v[i0+5];w.lampen_neu(c.global_position);Zeit.setze(v[i0+6],v[i0+7],v[4],0.0)
		get_viewport().disable_3d=false
		for i in 3:await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var ziel:=a[0].replace(".png","_%d.png"%k);get_viewport().get_texture().get_image().save_png(ziel);get_viewport().disable_3d=true
		print("Bild ",k," ",Time.get_ticks_msec()-t0," ms, Zeichenaufrufe ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)," Dreiecke ",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)," Belichtung ",snappedf(Zeit.belichtung,.01)," Sonne ",snappedf(rad_to_deg(Zeit.sonne_hoehe),.1)," Lampen ",snappedf(Zeit.lampen,.001));k+=1;i0+=8
	get_tree().quit()
