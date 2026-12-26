extends RefCounted
# Haltungen mit Gegenstaenden: je Zeile eine Haltung, vier Zeitpunkte. Env NUR="haltung:modell,…", TEILNR -> $AUS/haltung_<TEILNR>.png
const G:={"rad":["rad","rad"],"rad_steh":["rad_steh","rad"],"tragen":["tragen","kiste"],"schirm_geh":["schirm_geh","schirm"],"schirm":["schirm_steh","schirm"],"leine":["leine",""],"angeln":["angeln","angel"],"sitz_angeln":["sitz_angeln","angel"],"fegen":["fegen","besen"],"akkordeon":["akkordeon","akkordeon"],"gitarre":["gitarre","gitarre"],"liegen":["liegen",""],"sitz_boden":["sitz_boden",""],"sitz_strand":["sitz_strand",""],"kick":["kick",""],"filmen":["filmen","film"],"malen":["malen","pinsel"],"rudern":["rudern",""],"hilfe":["hilfe",""],"tisch_trinken":["tisch_trinken","krug"],"zapfen":["zapfen","krug"],"telefon":["telefon","handy"],"tippen":["tippen","handy"],"zeitung":["lesen","zeitung"],"sitz_lesen":["sitz_lesen","zeitung"],"trinken_steh":["trinken_steh","becher"],"foto":["foto","kamera"],"beutel":["gehen2","beutel"],"tasche":["gehen","tasche"],"koffer":["gehen3","koffer"],"tragen_steh":["tragen_steh","kiste"]}
func lauf(n:Node)->void:
	var aus:=OS.get_environment("AUS");var b:=1500;var h:=300;n.get_viewport().disable_3d=true;var win:=n.get_window();win.size=Vector2i(b,h);win.content_scale_size=win.size;n.get_viewport().mesh_lod_threshold=.5
	Zeit.laeuft=false;var w:=Welt.new();n.add_child(w);Zeit.setze(11.0,.2,.42,0.0);await w.lade_alles(Vector3(0,0,-20))
	var c:=Camera3D.new();c.near=.08;c.far=3000;n.add_child(c);c.make_current();w.kamera_nah=c;var mitte:=Vector3(0,w.boden_y(0,-52),-52);c.fov=float(OS.get_environment("FOV")) if OS.get_environment("FOV")!="" else 15.0
	var namen:=Array(OS.get_environment("NUR").split(","));var bild:=Image.create(b,h*namen.size(),false,Image.FORMAT_RGB8)
	for z in namen.size():
		var t:PackedStringArray=namen[z].split(":");var g:Array=G[t[0]];var figs:=[]
		for i in 5:
			var f:Figur=Figur.neu(t[1]);n.add_child(f);var x:=(i-2)*1.25;f.global_position=Vector3(mitte.x+x,w.boden_y(x,mitte.z),mitte.z);f.rotation.y=[PI*.5,PI*.5+.0,PI+.5,PI,PI*.5+PI][i];f.fern=1.0
			f.spiele(g[0],0.0,1.0,[0.0,.25,.5,.75,.4][i]);f.ap.advance(0.0);f.set_process(false)
			if g[1]=="rad":
				var r:=Requisit.mesh("radl%d"%i);f.add_child(r)
				for s in [-1,1]:var l:=Requisit.mesh("radl_rad");r.add_child(l);l.position=Vector3(0,.345,s*.54)
				var k:=Requisit.mesh("radl_kurbel");r.add_child(k);k.position=Vector3(0,.285,.11);k.rotation.x=-TAU*[0.0,.25,.5,.75,.4][i]
			elif g[1]!="":Requisit.gib(f,g[1],i)
			figs.append(f)
		c.global_position=mitte+Vector3(0,1.4,15.5);c.look_at(mitte+Vector3(0,.95,0));w.lampen_neu(c.global_position);n.get_viewport().disable_3d=false
		for i in 4:await n.get_tree().process_frame
		await RenderingServer.frame_post_draw
		bild.blit_rect(_rgb(n.get_viewport().get_texture().get_image()),Rect2i(0,0,b,h),Vector2i(0,z*h));for f in figs:f.queue_free()
		await n.get_tree().process_frame
	bild.save_png("%s/haltung_%s.png"%[aus,OS.get_environment("TEILNR")]);print("fertig");n.get_tree().quit()
func _rgb(i:Image)->Image:i.convert(Image.FORMAT_RGB8);return i
