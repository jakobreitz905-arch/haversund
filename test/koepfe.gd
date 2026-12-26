extends RefCounted
# Alle Figuren als Kopfreihen von schraeg hinten rechts, hinten links und vorn: Bilder $AUS/koepfe_<n>.png (je Reihe 11 Koepfe, 3 Blickrichtungen untereinander)
func lauf(n:Node)->void:
	var aus:=OS.get_environment("AUS");var b:=1980;var h:=230;n.get_viewport().disable_3d=true;var win:=n.get_window();win.size=Vector2i(b,h);win.content_scale_size=win.size;n.get_viewport().mesh_lod_threshold=.5
	Zeit.laeuft=false;var w:=Welt.new();n.add_child(w);Zeit.setze(11.0,.2,.42,0.0);await w.lade_alles(Vector3(0,0,-20))
	var c:=Camera3D.new();c.near=.08;c.far=3000;n.add_child(c);c.make_current();w.kamera_nah=c;var mitte:=Vector3(0,w.boden_y(0,-52),-52);c.fov=9.0
	var namen:=[]
	for f in DirAccess.get_files_at("res://figuren"):if f.ends_with(".scn") and f[0]==f[0].to_upper():namen.append(f.get_basename())
	namen.sort();var wahl:=OS.get_environment("NUR");if wahl!="":namen=Array(wahl.split(","))
	print(namen);var s:=0
	while s<namen.size():
		var teil:=namen.slice(s,s+11);var bild:=Image.create(b,h*3,false,Image.FORMAT_RGB8)
		for r in 3:
			var figs:=[]
			for i in teil.size():
				var f:Figur=Figur.neu(teil[i]);if f==null:continue
				n.add_child(f);var x:=(i-5)*.36;f.global_position=Vector3(mitte.x+x,w.boden_y(x,mitte.z),mitte.z);f.rotation.y=PI+[2.2,-2.2,.3][r];f.fern=1.0;f.spiele("stehen1",0.0,1.0,0.0);f.ap.advance(0.0);f.set_process(false);f.netz.set_instance_shader_parameter("raumlicht",Vector4.ZERO);figs.append(f)
			c.global_position=mitte+Vector3(0,1.62,2.9);c.look_at(mitte+Vector3(0,1.62,0));w.lampen_neu(c.global_position);n.get_viewport().disable_3d=false
			for i in 3:await n.get_tree().process_frame
			await RenderingServer.frame_post_draw
			var g:=n.get_viewport().get_texture().get_image();g.convert(Image.FORMAT_RGB8);bild.blit_rect(g,Rect2i(0,0,b,h),Vector2i(0,h*r));for f in figs:f.queue_free()
			await n.get_tree().process_frame
		bild.save_png("%s/koepfe_%d.png"%[aus,s/11]);print("Bild ",s/11," ",teil);s+=11
