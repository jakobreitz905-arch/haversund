extends RefCounted
# Zeichenzeit je Bild an mehreren Orten (Vergleich untereinander; die absoluten Zahlen des Software-Zeichners sagen nichts ueber den Mac).
# Aufruf: werkzeuge/skripte/zeichenzeit.sh   (Umgebung: ORTE="Name,x,z,grad,stunde;..." )
const ORTE:="Markt,0,-20,0,15;Am Kai,-30,178,120,15;Ankergasse,0,100,180,15;Vorort,-330,-60,40,11;Strand,300,150,200,13;Wald Rand,-60,-300,200,11;Wald tief,-40,-330,10,15;Huette,-14,-414,20,15;Markt Nacht,14,-34,150,22;Wallpark,-250,40,60,10.5"
var n:Node
func lauf(nn:Node)->void:
	if OS.get_environment("STUFE")!="":Einstellungen.stufe=int(OS.get_environment("STUFE"));Einstellungen.anwenden();Einstellungen.skala=1.0;Einstellungen._skala_setzen();Einstellungen.auto_skala=false
	n=nn;var st:Node=load("res://szenen/start.tscn").instantiate();n.add_child(st)
	while not (Spiel.menue and Spiel.menue.offen and Spiel.menue.seite=="haupt"):await n.get_tree().process_frame
	Spiel.neuer_stand();Spiel.stand.auftrag=8;Spiel.stand.fertig=true;Spiel.stand.ort=[0.0,6.0,-20.0];await st.beginnen(false)
	Zeit.laeuft=false;var liste:=OS.get_environment("ORTE");if liste=="":liste=ORTE
	for o in liste.split(";"):
		var a:=o.split(",");var x:=float(a[1]);var z:=float(a[2]);var g:=deg_to_rad(float(a[3]))
		Zeit.setze(float(a[4]),.35,.0,0.0);Spiel.spieler.versetze(Spiel.boden(x,z)+Vector3.UP*.1,g);Spiel.kamera.gier=g;Spiel.kamera.neig=deg_to_rad(-6)
		for i in 5:await n.get_tree().process_frame
		var t:=[]
		for i in 4:
			var t0:=Time.get_ticks_usec();await n.get_tree().process_frame;t.append((Time.get_ticks_usec()-t0)/1000.0)
		t.sort()
		print("%-14s %6.0f ms je Bild, %5.0f Aufrufe, %7.0f Dreiecke"%[a[0],t[1],Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)])
