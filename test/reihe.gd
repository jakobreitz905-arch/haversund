extends RefCounted
# Figuren in voller Groesse nebeneinander: Bilder $AUS/reihe_<n>.png (je 16), env NUR="A,B"
func lauf(n:Node)->void:
	var aus:=OS.get_environment("AUS");var b:=1920;var h:=430;n.get_viewport().disable_3d=true;var win:=n.get_window();win.size=Vector2i(b,h);win.content_scale_size=win.size;n.get_viewport().mesh_lod_threshold=.5
	Zeit.laeuft=false;var w:=Welt.new();n.add_child(w);Zeit.setze(11.0,.2,.42,0.0);await w.lade_alles(Vector3(0,0,-20))
	var c:=Camera3D.new();c.near=.08;c.far=3000;n.add_child(c);c.make_current();w.kamera_nah=c;var mitte:=Vector3(0,w.boden_y(0,-52),-52);c.fov=14.0
	var namen:=Array(OS.get_environment("NUR").split(","));var s:=0
	while s<namen.size():
		var teil:=namen.slice(s,s+16);var figs:=[]
		for i in teil.size():
			var f:Figur=Figur.neu(teil[i]);n.add_child(f);var x:=(i-7.5)*.62;f.global_position=Vector3(mitte.x+x,w.boden_y(x,mitte.z),mitte.z);f.rotation.y=PI+.25;f.fern=1.0;f.spiele("stehen1",0.0,1.0,0.0);f.ap.advance(0.0);f.set_process(false);figs.append(f)
		c.global_position=mitte+Vector3(0,1.2,8.6);c.look_at(mitte+Vector3(0,.95,0));w.lampen_neu(c.global_position);n.get_viewport().disable_3d=false
		for i in 3:await n.get_tree().process_frame
		await RenderingServer.frame_post_draw
		n.get_viewport().get_texture().get_image().save_png("%s/reihe_%d.png"%[aus,s/16]);for f in figs:f.queue_free()
		await n.get_tree().process_frame
		print("Bild ",s/16);s+=16
	n.get_tree().quit()
