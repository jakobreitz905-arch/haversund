extends RefCounted
# Bilderfolge einer Bewegung zum Beurteilen: SZENE=einstieg|ausstieg|klau|zielen|gehsteig|rede, WAFFE=flinte -> $AUS/film_<szene>.jpg
# Aufruf mit Grafik wie werkzeuge/skripte/film.sh <szene>
const B:=560;const H:=360
var n:Node;var vp:Viewport;var bilder:Array[Image]=[]
func knips()->void:
	vp.disable_3d=false;Engine.time_scale=.0001;PhysicsServer3D.set_active(false)   # sonst zerreisst der winzige Zeitschritt die Gliederpuppen
	for i in 3:await n.get_tree().process_frame
	await RenderingServer.frame_post_draw;bilder.append(vp.get_texture().get_image());vp.disable_3d=true;PhysicsServer3D.set_active(true);Spiel.normales_tempo()
func takte(k:int)->void:for i in k:await n.get_tree().physics_frame
func folge(anz:int,abstand:int,kam:Callable)->void:
	for i in anz:await takte(abstand);kam.call();await knips()
func lauf(nn:Node)->void:
	n=nn;var win:=n.get_window();win.size=Vector2i(B,H);vp=n.get_viewport();vp.disable_3d=true;n.process_mode=Node.PROCESS_MODE_ALWAYS;var st:Node=load("res://szenen/start.tscn").instantiate();n.add_child(st)
	while not (Spiel.menue and Spiel.menue.offen and Spiel.menue.seite=="haupt"):await n.get_tree().process_frame
	Spiel.neuer_stand();Spiel.stand.auftrag=8;Spiel.stand.fertig=true;Spiel.stand.ort=[26.0,6.0,-14.0];Spiel.stand.stunde=13.0;await st.beginnen(false);Zeit.setze(13.0,0.0,.3,0.0);Spiel.leute.aus=true;Spiel.leute.alle_weg();Spiel.fahndung_aus=true;Spiel.hud.visible=false;Einstellungen.auto_skala=false;Einstellungen.unschaerfe=false;vp.scaling_3d_scale=1.0
	var s:=Spiel.spieler;var q:=Spiel.boden(26,-14);var sz:=OS.get_environment("SZENE")
	match sz:
		"einstieg","ausstieg","klau":
			var f:=Fahrzeug.neu(OS.get_environment("ART") if OS.get_environment("ART")!="" else "kombi",2);Spiel.verkehr.add_child(f);Spiel.verkehr.autos.append(f);f.global_transform=Transform3D(Basis(),q+Vector3.UP*.25);f.reset_physics_interpolation();f.set_meta("fest",true);if sz=="klau":Spiel.verkehr._fahrer(f,"Male_Adult_12")
			await n.get_tree().create_timer(1.2).timeout;s.versetze(q+Vector3(-3.4,.1,2.4),-.6);await n.get_tree().create_timer(.5).timeout;var kam:=func()->void:Spiel.kamera.zeige(q+Vector3(-5.6,1.9,-2.2),q+Vector3(-.7,.8,.1),40.0)
			if sz=="ausstieg":s.einsteigen(f);await n.get_tree().create_timer(.6).timeout;s.steige_aus();await folge(12,6,kam)
			elif OS.get_environment("AB")!="":   # spaeter anfangen, jedes zweite Bild, von weiter weg
				Spiel.verkehr.nimm(f);await takte(int(OS.get_environment("AB")));await folge(16,2,func()->void:Spiel.kamera.zeige(q+Vector3(-7.5,3.4,6.5),q+Vector3(-1.2,.7,1.2),44.0))
			else:Spiel.verkehr.nimm(f);await folge(16,8,kam)
		"zielen":
			var w:=OS.get_environment("WAFFE");s.gib(w,20);s.versetze(q+Vector3.UP*.1,0.0);s.waffe_nehmen(w);Input.action_press("zielen");await n.get_tree().create_timer(.9).timeout;s.set_physics_process(false);var vo:=s.vorn()
			for w2:float in [.7,-.7,1.6,2.6]:Spiel.kamera.zeige(q+vo.rotated(Vector3.UP,w2)*2.0+Vector3.UP*1.6,q+Vector3(0,1.25,0)+vo*.25,42.0);await takte(3);await knips()
		"losgehen","sprung","satz","wende","schleichen":
			Eingabe.controller=false;Spiel.kamera.gier=PI*.5;s.versetze(q+Vector3(2.0,.1,0),PI*.5);await n.get_tree().create_timer(.8).timeout;var kam:=func()->void:var o:=s.global_position;Spiel.kamera.zeige(Vector3(o.x-.2,q.y+1.35,q.z+4.3),Vector3(o.x-.2,q.y+.95,q.z),34.0);Spiel.kamera.gier=PI*.5
			match sz:
				"losgehen":Input.action_press("vor");await folge(16,3,kam)
				"schleichen":Input.action_press("ducken");await takte(25);Input.action_press("vor");await folge(16,5,kam)
				"sprung":Input.action_press("springen");await folge(16,4,kam)
				"satz":Input.action_press("vor");Input.action_press("rennen");await takte(40);Input.action_press("springen");await folge(16,4,kam)
				"wende":
					Input.action_press("vor");Input.action_press("rennen");await takte(40);Input.action_release("vor");Input.action_press("zurueck");await folge(16,3,kam)
		"tauchen":
			Eingabe.controller=false;var w0:=Szenen.WRACK+Vector3(7.5,4.9,7.0);s.versetze(w0,.75);await takte(30);Spiel.kamera.neig=-.35
			Input.action_press("ducken");await takte(50);Input.action_release("ducken");Input.action_press("vor");await folge(6,16,func()->void:pass)
			Input.action_release("vor");await folge(6,8,func()->void:var o:=s.global_position;Spiel.kamera.zeige(o+Vector3(4.2,.6,-2.2),o+Vector3(0,1.0,0),50.0))
			print("tiefe %.2f luft %.1f taucht %s"%[s.global_position.y,s.luft,s.taucht])
		"gehsteig":
			var p:=Passant.neu("Male_Adult_01");Spiel.leute.add_child(p);Spiel.leute.leute.append(p);var o:=Spiel.boden(3.05,40);p.setze(o,0.0);p.steh("stehen1");s.versetze(o+Vector3(0,.1,3.4),0.0);await n.get_tree().create_timer(1.2).timeout
			Spiel.kamera.zeige(o+Vector3(1.3,.7,-1.9),o+Vector3(0,.55,0),40.0);await takte(20);await knips()
		"rede":
			var p:=Passant.neu("Gardener_Male_01");Spiel.leute.add_child(p);Spiel.leute.leute.append(p);p.setze(q,0.0);p.name_anzeige="Hauke Tamms";p.ruhe="stehen1";p.steh("stehen1");s.versetze(q+Vector3(0,.1,-1.7),PI);await n.get_tree().create_timer(.6).timeout
			Spiel.auftraege.rollen["Hauke Tamms"]=p;Spiel.auftraege.gespraech(p,[["Hauke Tamms","Das ist doch nicht zu fassen! Drei Kerle! Mitten am Tag!"],["Mika","Wo sind sie hin?"],["Hauke Tamms","Ich weiß es nicht … Es ging so schnell. Es tut mir leid."],["Mika","Nein. Das war nicht deine Schuld."]])
			await folge(12,55,func()->void:pass)
	var sp:=4;var o:=Image.create_empty(B*sp,H*ceili(bilder.size()/float(sp)),false,Image.FORMAT_RGB8)
	for i in bilder.size():bilder[i].convert(Image.FORMAT_RGB8);o.blit_rect(bilder[i],Rect2i(0,0,B,H),Vector2i((i%sp)*B,int(i/float(sp))*H))
	o.save_jpg("%s/film_%s.jpg"%[OS.get_environment("AUS"),sz],.88);print("fertig ",bilder.size())
