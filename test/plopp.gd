extends RefCounted
# Misst Aufploppen: gleiches Bild, aber alle Umschaltgrenzen um einige Prozent verschoben. Was sich dabei aendert, wuerde beim Gehen ploetzlich erscheinen.
# Umgebung: ORT="x,z,grad,stunde;..." STUFE=0..3 ZIEL=<Bildname> SCHRITT=1.04
var n:Node
func bild()->Image:
	for i in 3:await n.get_tree().process_frame
	await RenderingServer.frame_post_draw;return n.get_viewport().get_texture().get_image()
func bild_nach(k:int)->Image:
	n.get_viewport().disable_3d=true
	for i in k:await n.get_tree().process_frame
	n.get_viewport().disable_3d=false;await RenderingServer.frame_post_draw;await n.get_tree().process_frame;await RenderingServer.frame_post_draw;return n.get_viewport().get_texture().get_image()
func unterschied(a:Image,b:Image,ziel:String)->Vector2:
	var w:=a.get_width();var h:=a.get_height();var da:=a.get_data();var db:=b.get_data();var k:=da.size()/(w*h);var o:=PackedByteArray();o.resize(w*h);var z:=0;var s:=0.0
	for i in w*h:
		var j:=i*k;var d:=maxi(absi(da[j]-db[j]),maxi(absi(da[j+1]-db[j+1]),absi(da[j+2]-db[j+2])));o[i]=mini(255,d*3);if d>14:z+=1;s+=d
	if ziel!="":Image.create_from_data(w,h,false,Image.FORMAT_L8,o).save_png(ziel)
	return Vector2(z*1000.0/(w*h),s/(w*h))
func lauf(nn:Node)->void:
	n=nn;if OS.get_environment("STUFE")!="":Einstellungen.stufe=int(OS.get_environment("STUFE"));Einstellungen.auto_skala=false
	var st:Node=load("res://szenen/start.tscn").instantiate();n.add_child(st)
	while not (Spiel.menue and Spiel.menue.offen and Spiel.menue.seite=="haupt"):await n.get_tree().process_frame
	print("MENUE ",Time.get_ticks_msec())
	n.get_viewport().disable_3d=true;Spiel.neuer_stand();Spiel.stand.auftrag=8;Spiel.stand.fertig=true;Spiel.stand.ort=[0.0,6.0,-20.0];await st.beginnen(false)
	Einstellungen.anwenden();Einstellungen.skala=float(Einstellungen.wert("max"));Einstellungen._skala_setzen();Spiel.hud.visible=false;Einstellungen.fps_anzeige=false;Spiel.leute.aus=true;Spiel.verkehr.aus=true;Spiel.leute.alle_weg();Spiel.verkehr.neu_ordnen()
	if Spiel.szenen:Spiel.szenen.set_physics_process(false);Spiel.szenen.set_process(false)
	var schritt:=float(OS.get_environment("SCHRITT")) if OS.get_environment("SCHRITT")!="" else 1.05;var nr:=0;var zi:=OS.get_environment("ZIEL")
	for o in OS.get_environment("ORT").split(";"):
		var a:=o.split(",");var g:=deg_to_rad(float(a[2]));n.get_viewport().disable_3d=true
		Zeit.laeuft=false;Zeit.setze(float(a[3]),.35,.0,0.0);Spiel.spieler.versetze(Spiel.boden(float(a[0]),float(a[1]))+Vector3.UP*.1,g);Spiel.kamera.gier=g;Spiel.kamera.neig=deg_to_rad(-4)
		for i in 90:await n.get_tree().physics_frame
		print("DA ",Time.get_ticks_msec())
		n.get_tree().paused=true;n.get_viewport().disable_3d=false;RenderingServer.global_shader_parameter_set("wind_wert",Vector4.ZERO);Spiel.spieler.visible=false
		for i in 3:await bild()
		print("BILD ",Time.get_ticks_msec())
		var b0:=await bild();var b1:=await bild();var r0:=unterschied(b0,b1,"")
		var u:=Spiel.welt.uebergang;u.process_mode=Node.PROCESS_MODE_ALWAYS;var s0:=u.sicht;var f0:=u.fein;u.sicht=s0/schritt;u.fein=f0/schritt;var alt:=b0;var gr:=Vector2.ZERO;var reihe:="";var mitte:Image=null
		for k in 6:var b:=await bild_nach(5);var d:=unterschied(alt,b,"");reihe+=" %.2f"%d.x;gr=gr.max(d);alt=b;if k==2:mitte=b
		var ganz:=unterschied(b0,alt,zi+"_%d_diff.png"%nr);mitte.save_png(zi+"_%d_mitte.png"%nr);b0.save_png(zi+"_%d.png"%nr)
		print("PLOPP %s  Rauschen %.2f  gesamt %.2f Promille (%.3f), Schritte%s, laufend %d"%[o,r0.x,ganz.x,ganz.y,reihe,u.laeuft.size()]);u.process_mode=Node.PROCESS_MODE_INHERIT;u.weiten(s0,f0)
		n.get_tree().paused=false;Spiel.spieler.visible=true;nr+=1
