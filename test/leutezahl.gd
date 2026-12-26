extends Node
## Zaehlt, wie viele Passanten und Autos an verschiedenen Orten nach einiger Zeit in der Naehe sind
func _ready()->void:process_mode=Node.PROCESS_MODE_ALWAYS;los.call_deferred()
func los()->void:
	var st:Node=load("res://szenen/start.tscn").instantiate();add_child(st)
	while not (Spiel.menue and Spiel.menue.offen and Spiel.menue.seite=="haupt"):await get_tree().process_frame
	Spiel.neuer_stand();Spiel.stand.auftrag=8;Spiel.stand.fertig=true;await st.beginnen(false)
	for q in OS.get_cmdline_user_args():
		var a:=q.split(",");var p:=Spiel.boden(float(a[0]),float(a[1]));Zeit.setze(float(a[2]),0.0,.4,0.0);Spiel.spieler.versetze(p+Vector3.UP*.1,0.0);Spiel.leute.alle_weg();Spiel.verkehr.neu_ordnen();var t:="%-18s "%q
		for i in 4:
			for k in 60*[2,10,18,30][i]:await get_tree().physics_frame
			var z:=[0,0,0]
			for l in Spiel.leute.leute:
				if not is_instance_valid(l):continue
				var d:float=l.global_position.distance_to(p);for j in 3:if d<[15.0,35.0,70.0][j]:z[j]+=1
			var au:=0;for x in Spiel.verkehr.autos:if is_instance_valid(x) and x.global_position.distance_to(p)<70.0:au+=1
			var pz:=0;for l in Spiel.leute.leute:if is_instance_valid(l) and l.rolle=="platz":pz+=1
			t+="| %3d s: %d/%d/%d von %d (Plaetze %d), Autos %d "%[[2,12,30,60][i],z[0],z[1],z[2],Spiel.leute.leute.size(),pz,au]
		print(t)
	print("Fertig");get_tree().quit()
