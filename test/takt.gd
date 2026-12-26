extends Node
## Misst die reine Rechenzeit je Bild ohne Zeichnen. Aufruf: ... --headless --fixed-fps 60 res://test/takt.tscn -- "x,z,stunde" ...
var st
func _ready()->void:
	process_mode=Node.PROCESS_MODE_ALWAYS;if OS.get_environment("STUFE")!="":Einstellungen.stufe=int(OS.get_environment("STUFE"))
	st=load("res://szenen/start.tscn").instantiate();add_child(st)
	while not (Spiel.menue and Spiel.menue.offen and Spiel.menue.seite=="haupt"):await get_tree().process_frame
	Spiel.neuer_stand();Spiel.stand.auftrag=8;Spiel.stand.fertig=true;Spiel.stand.ort=[0.0,2.3,60.0];Spiel.stand.stunde=12.0;await st.beginnen(false)
	for a in OS.get_cmdline_user_args():
		var q:=a.split(",");Zeit.setze(float(q[2]),0.0,.3,0.0);Zeit.laeuft=false;Spiel.spieler.versetze(Spiel.boden(float(q[0]),float(q[1]))+Vector3.UP*.1,0.0)
		for i in 420:await get_tree().physics_frame
		var g:=await miss();print("%s: %d Leute, %d Autos | gesamt %.2f ms (laengstes %.1f)"%[a,Spiel.leute.leute.size(),Spiel.verkehr.autos.size(),g.x,g.y])
		var l:=Spiel.leute;l.process_mode=Node.PROCESS_MODE_DISABLED;var o:=await miss();print("   ohne Leute    %.2f ms -> Leute kosten %.2f ms"%[o.x,g.x-o.x])
		var v:=Spiel.verkehr;v.process_mode=Node.PROCESS_MODE_DISABLED;var p:=await miss();print("   ohne Verkehr  %.2f ms -> Verkehr kostet %.2f ms"%[p.x,o.x-p.x]);l.process_mode=Node.PROCESS_MODE_INHERIT
		Spiel.hud.process_mode=Node.PROCESS_MODE_DISABLED;l.process_mode=Node.PROCESS_MODE_DISABLED;var h:=await miss();print("   ohne Anzeige  %.2f ms -> Anzeige kostet %.2f ms"%[h.x,p.x-h.x]);Spiel.hud.process_mode=Node.PROCESS_MODE_ALWAYS;l.process_mode=Node.PROCESS_MODE_INHERIT;v.process_mode=Node.PROCESS_MODE_INHERIT
	get_tree().quit()
func miss()->Vector2:
	for i in 20:await get_tree().process_frame
	var t0:=Time.get_ticks_usec();var m:=0;var a:=t0
	for i in 300:
		await get_tree().process_frame;var b:=Time.get_ticks_usec();m=maxi(m,b-a);a=b
	return Vector2((a-t0)/300000.0,m/1000.0)
