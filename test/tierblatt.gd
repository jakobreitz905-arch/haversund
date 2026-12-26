extends RefCounted
# Tiere mit ihren Bewegungen als Bilderbogen: $AUS/tiere_<n>.png (je Zeile ein Tier: gehen in vier Phasen, laufen, stehen, grasen/picken, sitzen/schwimmen)
func lauf(n:Node)->void:
	var aus:=OS.get_environment("AUS");var b:=1920;var h:=250;n.get_viewport().disable_3d=true;var win:=n.get_window();win.size=Vector2i(b,h);win.content_scale_size=win.size;n.get_viewport().mesh_lod_threshold=.5
	Zeit.laeuft=false;var w:=Welt.new();n.add_child(w);Zeit.setze(11.0,.2,.42,0.0);await w.lade_alles(Vector3(0,0,-20))
	var c:=Camera3D.new();c.near=.05;c.far=3000;n.add_child(c);c.make_current();w.kamera_nah=c;var mitte:=Vector3(0,w.boden_y(0,-52),-52);c.fov=14.0
	var namen:=Array(OS.get_environment("NUR").split(","));var bild:=Image.create(b,h*namen.size(),false,Image.FORMAT_RGB8);var r:=0
	for t in namen:
		var figs:=[];var ps:PackedScene=load("res://figuren/tiere/%s.scn"%t);var gr:=1.0
		for i in 8:
			var f:Node3D=ps.instantiate();n.add_child(f);var g:Array=f.get_meta("groesse");gr=maxf(float(g[2])*1.12,float(g[3])*1.3);f.global_position=mitte+Vector3((i-3.5)*gr,0,0);f.rotation.y=PI*.5+.35;var ap:AnimationPlayer=f.get_node("Spieler");var inf:Dictionary=f.get_meta("info")
			var a:String="gehen" if i<4 else ["laufen","stehen","grasen" if inf.has("grasen") else "picken","sitzen" if inf.has("sitzen") else ("schwimmen" if inf.has("schwimmen") else "stehen")][i-4]
			if not inf.has(a):a="stehen"
			ap.play(a);ap.advance(0.0);ap.seek(float(i)*.25 if i<4 else [.25,0.0,1.2,.5][i-4],true);figs.append(f)
		c.global_position=mitte+Vector3(0,gr*.9,gr*8.0*.5/tan(deg_to_rad(7.0))/(float(b)/h)*1.02);c.look_at(mitte+Vector3(0,gr*.38,0));w.lampen_neu(c.global_position);n.get_viewport().disable_3d=false
		for i in 3:await n.get_tree().process_frame
		await RenderingServer.frame_post_draw
		var g2:=n.get_viewport().get_texture().get_image();g2.convert(Image.FORMAT_RGB8);bild.blit_rect(g2,Rect2i(0,0,b,h),Vector2i(0,h*r));r+=1
		for f in figs:f.queue_free()
		await n.get_tree().process_frame
	bild.save_png("%s/tiere_%s.png"%[aus,OS.get_environment("TEILNR")]);print("fertig");n.get_tree().quit()
