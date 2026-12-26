extends RefCounted
# Zeichenaufrufe je Gruppe an einem Ort (kleines Fenster genuegt). Umgebung: ORT="x,z,grad,stunde" STUFE=0..3
# Aufruf: werkzeuge/skripte/aufrufe.sh
var n:Node
func zug()->int:
	for i in 3:await n.get_tree().process_frame
	return int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
func lauf(nn:Node)->void:
	n=nn
	if OS.get_environment("STUFE")!="":Einstellungen.stufe=int(OS.get_environment("STUFE"));Einstellungen.anwenden()
	var st:Node=load("res://szenen/start.tscn").instantiate();n.add_child(st)
	while not (Spiel.menue and Spiel.menue.offen and Spiel.menue.seite=="haupt"):await n.get_tree().process_frame
	n.get_viewport().disable_3d=true
	Spiel.neuer_stand();Spiel.stand.auftrag=8;Spiel.stand.fertig=true;Spiel.stand.ort=[0.0,6.0,-20.0];await st.beginnen(false)
	for o in (OS.get_environment("ORT") if OS.get_environment("ORT")!="" else "0,-20,0,15;0,100,180,15").split(";"):
		var a:=o.split(",");var g:=deg_to_rad(float(a[2]));n.get_viewport().disable_3d=true
		Zeit.laeuft=false;Zeit.setze(float(a[3]),.35,.0,0.0);Spiel.spieler.versetze(Spiel.boden(float(a[0]),float(a[1]))+Vector3.UP*.1,g);Spiel.kamera.gier=g;Spiel.kamera.neig=deg_to_rad(-6)
		for i in 300:await n.get_tree().physics_frame
		n.get_tree().paused=true;n.get_viewport().disable_3d=false
		var alles:=await zug();print("ORT ",o,"  alles ",alles,"  Leute ",Spiel.leute.leute.size())
		var gr:={"Koerper":[],"Requisiten":[],"Autos":[],"region":[],"dinge":[]}
		for m in n.get_tree().root.find_children("*","GeometryInstance3D",true,false):
			if not m.is_visible_in_tree():continue
			var p:String=str(m.get_path())
			if m.name=="Koerper":gr.Koerper.append(m)
			elif "/region_" in p:gr.region.append(m)
			elif "/dinge_" in p:gr.dinge.append(m)
			elif m.get_parent() and "Griff" in p:gr.Requisiten.append(m)
			elif "Modell" in p:gr.Autos.append(m)
		for k in gr:
			for m in gr[k]:m.visible=false
			var ohne:=await zug()
			for m in gr[k]:m.visible=true
			var so:={}
			for m in gr[k]:if m.cast_shadow==1:so[m]=1;m.cast_shadow=0
			var os:=await zug()
			for m in so:m.cast_shadow=1
			print("   %-11s %5d Aufrufe, davon Schatten %5d   (%d Teile)"%[k,alles-ohne,alles-os,gr[k].size()])
		var sl:=Zeit.licht.shadow_enabled;Zeit.licht.shadow_enabled=false;print("   ohne jeden Sonnenschatten ",await zug());Zeit.licht.shadow_enabled=sl;n.get_tree().paused=false
