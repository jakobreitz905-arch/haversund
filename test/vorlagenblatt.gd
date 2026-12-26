extends RefCounted
# Vorlagen als Bilderbogen auf dem Markt. Env NUR="name:breite:drehung,…" (eine Zeile je |), TEILNR, STUNDE -> $AUS/vorlagen_<TEILNR>.png
func lauf(n:Node)->void:
	var aus:=OS.get_environment("AUS");var b:=1500;var h:=int(OS.get_environment("ZH")) if OS.get_environment("ZH")!="" else 330;n.get_viewport().disable_3d=true;var win:=n.get_window();win.size=Vector2i(b,h);win.content_scale_size=win.size;n.get_viewport().mesh_lod_threshold=.5
	Zeit.laeuft=false;var w:=Welt.new();n.add_child(w);Zeit.setze(float(OS.get_environment("STUNDE")) if OS.get_environment("STUNDE")!="" else 11.0,.2,.42,0.0);await w.lade_alles(Vector3(0,0,-20))
	var c:=Camera3D.new();c.near=.08;c.far=3000;n.add_child(c);c.make_current();w.kamera_nah=c;var mitte:=Vector3(0,w.boden_y(0,-52),-52);c.fov=16.0
	var zeilen:=OS.get_environment("NUR").split("|");var bild:=Image.create(b,h*zeilen.size(),false,Image.FORMAT_RGB8)
	for z in zeilen.size():
		var l:=[];var br:=0.0
		for x in zeilen[z].split(","):
			var t:PackedStringArray=x.split(":");var m:=MeshInstance3D.new();m.mesh=load("res://stadt/vorlagen/%s.res"%t[0])
			if m.mesh==null:print("FEHLT ",t[0]);continue
			var a:AABB=m.mesh.get_aabb();var wi:=float(t[1]) if t.size()>1 and t[1]!="" else maxf(a.size.x,.3)*1.18;l.append([m,br+wi*.5,float(t[2]) if t.size()>2 else 25.0,a,t[0]]);br+=wi
		var hh:=0.0
		for e in l:n.add_child(e[0]);var a:AABB=e[3];var oben:=a.position.y+a.size.y;hh=maxf(hh,maxf(oben,a.size.y));e[0].global_position=mitte+Vector3(e[1]-br*.5,(-a.position.y if a.position.y<-.02 else 0.0),0);e[0].rotation.y=deg_to_rad(e[2])
		var hoehe:=maxf(hh*1.15,br*float(h)/b);c.global_position=mitte+Vector3(0,hoehe*.62,hoehe*.5/tan(deg_to_rad(8.0)));c.look_at(mitte+Vector3(0,hoehe*.43,0));w.lampen_neu(c.global_position);n.get_viewport().disable_3d=false
		for i in 4:await n.get_tree().process_frame
		await RenderingServer.frame_post_draw
		var g:=n.get_viewport().get_texture().get_image();g.convert(Image.FORMAT_RGB8);bild.blit_rect(g,Rect2i(0,0,b,h),Vector2i(0,z*h));for e in l:e[0].queue_free()
		await n.get_tree().process_frame
	bild.save_png("%s/vorlagen_%s.png"%[aus,OS.get_environment("TEILNR")]);print("fertig");n.get_tree().quit()
