extends Node
## Bilder aus dem laufenden Spiel (mit Figur, Passanten, Verkehr und Anzeige).
## Aufruf: ... res://test/spielbild.tscn -- <Ziel.png> <breite> <hoehe> "<x> <z> <gier> <neig> <stunde> <wolken> <nass> <sek> [befehl]" ...
## befehl: laufen, zielen, ducken, auto, gegner, karte, pause, gespraech, haupt
var a:PackedStringArray;var st:Node
func _ready()->void:process_mode=Node.PROCESS_MODE_ALWAYS;get_viewport().disable_3d=true;lauf.call_deferred()
var _sn:=0
func warte(s:float)->void:
	get_viewport().disable_3d=true
	for i in int(s*60.0):await get_tree().physics_frame
	get_viewport().disable_3d=false
func bild(k:int)->void:
	get_viewport().disable_3d=false
	for i in 4:await get_tree().process_frame
	await RenderingServer.frame_post_draw;get_viewport().get_texture().get_image().save_png(a[0].replace(".png","_%d.png"%k));print("Bild ",k," ",Time.get_ticks_msec()," ms Passanten ",Spiel.leute.leute.size() if Spiel.leute else 0," Autos ",Spiel.verkehr.autos.size() if Spiel.verkehr else 0," Aufrufe ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)," Dreiecke ",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
func lauf()->void:
	a=OS.get_cmdline_user_args();var win:=get_window();win.size=Vector2i(int(a[1]),int(a[2]));Einstellungen.hilfe_zielen=true
	st=load("res://szenen/start.tscn").instantiate();add_child(st)
	while not (Spiel.menue and Spiel.menue.offen and Spiel.menue.seite=="haupt"):await get_tree().process_frame
	win.size=Vector2i(int(a[1]),int(a[2]))
	if a[3]=="haupt":
		await warte(1.5);await bild(0);get_viewport().disable_3d=true;await st.figurwahl();await warte(1.5);await bild(1);get_tree().quit();return
	Spiel.neuer_stand();Spiel.stand.auftrag=8;Spiel.stand.fertig=true;Spiel.stand.besitz=["faust","pistole","brecheisen"];Spiel.stand.munition=48;Spiel.stand.magazin=12;Spiel.stand.ort=[4.0,2.3,150.0];Spiel.stand.stunde=18.0;if OS.get_environment("MODELL")!="":Spiel.stand.modell=OS.get_environment("MODELL")
	await st.beginnen(false);var k:=0
	if OS.get_environment("STUFE")!="":Einstellungen.stufe=int(OS.get_environment("STUFE"));Einstellungen.anwenden();Einstellungen.skala=float(Einstellungen.wert("max"));Einstellungen._skala_setzen();Einstellungen.fps_anzeige=false
	if OS.get_environment("HUD")=="0":Spiel.hud.visible=false;Einstellungen.fps_anzeige=false   # reine Szenenbilder fuer die Anleitung
	for i in range(3,a.size()):
		var q:=a[i].split(" ");var s:=Spiel.spieler;var bef:=q[8] if q.size()>8 else "";Zeit.setze(float(q[4]),float(q[6]),float(q[5]),1.0 if bef=="regen" or float(q[6])>=1.0 else 0.0);Zeit.laeuft=false
		if Spiel.auftraege.aktiv:Spiel.auftraege.neben_ende(false);s.fest(false);s.absitzen()
		s.versetze(Vector3(float(q[0]),Spiel.fauna._hoehe(float(q[0]),float(q[1]))+.08,float(q[1])),deg_to_rad(float(q[2])));Spiel.kamera.setze(s,deg_to_rad(float(q[2])));Spiel.kamera.neig=deg_to_rad(float(q[3]));Spiel.leute.alle_weg();Spiel.verkehr.neu_ordnen()
		var e:Array=[]
		match bef:
			"gegner":
				for j in 3:var g:=Gegner.neu(["Security_Male_01","Male_Adult_09","Construction_Male_07"][j],"schlaeger",70.0);Spiel.welt.add_child(g);var v:=s.vorn();g.setze(s.global_position+v*(2.0+j*.8)+v.cross(Vector3.UP)*(j-1)*1.5,atan2(v.x,v.z));e.append(g)
			"zielen":var zw:=OS.get_environment("WAFFE") if OS.get_environment("WAFFE")!="" else "pistole";s.gib(zw,12);s.waffe_nehmen(zw)
		await warte(float(q[7]))
		match bef:
			"laufen":Input.action_press("vor");await warte(1.2)
			"rennen":Input.action_press("vor");Input.action_press("rennen");await warte(1.4)
			"zielen":Input.action_press("zielen");await warte(.8)
			"seite":   # Menueseite aus der Umgebung: SEITE=aussehen WAHLNR=2, mit gut gefuelltem Spielstand
				s.geld=2400;for wa in ["schlagholz","pistole","revolver","flinte","leuchtpistole"]:s.gib(wa,24)
				s.rucksack.setze("kaffee",3);s.rucksack.setze("broetchen",2);s.rucksack.setze("verband",1);s.ruestung=70.0;s.koennen.lies({"xp":{"kraft":300,"ausdauer":700,"schuetze":120,"fahren":60},"talente":["zaeh"]})
				if OS.get_environment("LOOK")!="":Spiel.stand["look"]=JSON.parse_string(OS.get_environment("LOOK"));s._rucksack_an();s.aussehen_neu()
				if Garage.liste().is_empty():Garage.liste().append_array([{"art":"flitzer","farbe":"c9571a","motor":2,"reifen":1},{"art":"oldtimer","farbe":"15161a"}])
				Spiel.menue.seite_auf(OS.get_environment("SEITE").split(",")[mini(_sn,OS.get_environment("SEITE").split(",").size()-1)]);_sn+=1;Spiel.menue.wahl=mini(int(OS.get_environment("WAHLNR")),Spiel.menue.liste.size()-1);Spiel.menue._gewaehlt();for k3 in 20:await get_tree().process_frame
			"ducken":Input.action_press("ducken");await warte(.7);Input.action_release("ducken")
			"fahrer":   # vier Autos mit Insassen nebeneinander, zum Pruefen der Sitzhaltung
				s.visible=false;var v2:=s.vorn();var j2:=0
				for ar in (OS.get_environment("ARTEN").split(",") if OS.get_environment("ARTEN")!="" else PackedStringArray(["kombi","klein","limousine","wache"])):
					var fz:=Fahrzeug.neu(ar,j2);Spiel.verkehr.add_child(fz);fz.starr();fz.global_transform=Transform3D(Basis(Vector3.UP,s.rotation.y+PI*.5),s.global_position+v2.cross(Vector3.UP)*(j2-1.5)*5.4+v2*3.0);fz.reset_physics_interpolation();Spiel.verkehr._fahrer(fz);e.append(fz);j2+=1
					if q.size()>16:   # dazu Schaeden, von Auto zu Auto schlimmer
						fz.beule(fz.global_transform*Vector3(-.5,.65,-float(fz.d.L)*.5),.08+.08*j2);fz.beule(fz.global_transform*Vector3(-float(fz.d.W),.7,-.6),.06*j2);fz.glas(.3*j2)
						if j2==4:fz._brennen(.01)
				await warte(1.0)
			"autoschuss":   # im fahrenden Auto zielen, verfolgt von der Wache
				var fa:=Fahrzeug.neu("limousine",0);Spiel.verkehr.add_child(fa);fa.global_transform=Transform3D(Basis(Vector3.UP,s.rotation.y),s.global_position+Vector3.UP*.2);fa.reset_physics_interpolation();s.einsteigen(fa);e.append(fa);var fb:=Fahrzeug.neu("wache");Spiel.verkehr.add_child(fb);fb.global_transform=fa.global_transform.translated_local(Vector3(-2.6,0,9.5));fb.reset_physics_interpolation();fb.sirene_an(true);Spiel.verkehr._fahrer(fb);fb.beule(fb.global_transform*Vector3(-.4,.6,-2.3),.2);fb.glas(.5);e.append(fb);await warte(.5)
				Eingabe.controller=false;Spiel.kamera.gier=s.auto.rotation.y+PI+.28;Spiel.kamera.neig=-.05;Input.action_press("zielen");await warte(.9);Input.action_press("schiessen");await warte(.05);Input.action_release("schiessen")
			"nebel":Zeit.nebel=.9;Zeit.ziel_nebel=.9;Zeit.aktualisiere();await warte(.3)
			"sturm":Zeit.setze(float(q[4]),1.0,.9,1.0);Zeit.sturm=1.0;await warte(2.5)
			"zettel":Spiel.auftraege.zettel(Geheimnisse.FLASCHEN[3][2],Geheimnisse.FLASCHEN[3][3]);await warte(1.4)
			"wahl":Spiel.auftraege.wahl("Birte Lönn: „Moin. Wie immer?“",["Kaffee zum Mitnehmen (4 Taler)","Gibt es was Neues?","Bis später"]);await warte(.7)
			"foto":
				for i4 in 4:await get_tree().process_frame
				await RenderingServer.frame_post_draw;Spiel.hud.foto();await warte(.7)
			"blitz":
				Zeit.setze(float(q[4]),1.0,.9,1.0);Zeit.sturm=1.0;await warte(1.5);Zeit.blitz=.9
			"anzeige":   # Bild fuer die Anleitung: alle Anzeigen auf einmal, mit einem Text aus Auftrag 6
				Spiel.hud.auftrag("Heiße Fracht","Erst die Stadtwache abhängen!");Spiel.hud.ziele=[{"farbe":Hud.GOLD,"text":"","ort":s.global_position+s.vorn()*46.0}];Spiel.fahndung_setzen(3);s.waffe_nehmen("pistole");await warte(8.0);Input.action_press("zielen");await warte(1.0)
			"tafel":Spiel.hud.tafel("21:36 Uhr. Der Sturm ist da.");await warte(1.0)
			"fahndung":Spiel.fahndung_setzen(3);await warte(9.0)
			"schwimmen":Input.action_press("vor");await warte(2.0)
			"deckung":s.waffe_nehmen("pistole");Input.action_press("deckung");await warte(.1);Input.action_release("deckung");await warte(.8)
			"laden":Spiel.menue._lad=.62;await warte(.2)
			"stufe":
				Einstellungen.stufe=int(q[9]);Einstellungen.anwenden();Einstellungen.skala=float(Einstellungen.wert("max"));Einstellungen._skala_setzen()
				if q.size()>10:
					var um:=Zeit.umgebung
					if "ssr" in q[10]:um.ssr_enabled=false
					if "ssao" in q[10]:um.ssao_enabled=false
					if "glow" in q[10]:um.glow_enabled=false
				await warte(.6)
			"nah":   # Nahaufnahme: nah hund|radler|ich|tier
				var zi:Node3D=null;var ab:=3.4;var ho:=1.0;Einstellungen.set_meta("keine_ereignisse",true)
				if q[9]=="ich":
					var rad:=Fahrrad.neu(1,s.global_position+s.vorn()*.9,s.rotation.y,false);await warte(.4);s.aufsitzen(rad);Input.action_press("vor");await warte(2.6);Input.action_release("vor");zi=s
				else:
					var bd:=1e9
					if q[9]=="hund":
						for l in Spiel.leute.leute:
							var dd:float=l.global_position.distance_to(s.global_position)
							if not l is Radler and l.rolle=="passant" and l.t==Passant.T.WEG and l.partner==null and dd<bd:bd=dd;zi=l
						if zi:Spiel.leute._hund(zi);await warte(4.0);zi=(zi as Passant).hund;ab=2.3;ho=.45
					elif q[9]=="tier":
						for t in get_tree().root.find_children("*","Tier",true,false):var dd:float=t.global_position.distance_to(s.global_position);if dd<bd:bd=dd;zi=t
						ab=3.2;ho=.7
					else:
						for l in Spiel.leute.leute:var dd:float=l.global_position.distance_to(s.global_position);if l is Radler and dd<bd:bd=dd;zi=l
				if zi:
					var vz:=zi.global_basis.z;var qz:=vz.cross(Vector3.UP);var mz:=zi.global_position+Vector3.UP*ho
					Spiel.kamera.zeige(mz+qz*ab*.92+vz*ab*.62+Vector3.UP*(.35+ho*.2),mz-Vector3.UP*ho*.12,46.0);await warte(.05)
				else:print("SCRIPT Nahaufnahme: nichts gefunden")
			"bahn":
				var ba:Node3D=Spiel.verkehr.bahn;var bv:=ba.global_basis.z;var bq:=bv.cross(Vector3.UP);Spiel.kamera.zeige(ba.global_position+bv*11.0+bq*5.5+Vector3.UP*2.2,ba.global_position+Vector3.UP*1.4,55.0,false);await warte(.3)
			"neben":   # Nebenauftrag <id> starten und <sek> Sekunden zum jeweils naechsten Ziel springen
				Einstellungen.set_meta("keine_ereignisse",true);var q9:=Spiel.neben.finde(q[9]);var wer:Passant=Spiel.neben.figur.get(q[9]);if wer:Spiel.neben._ansprechen(q9)
				for i9 in int(float(q[10])*60.0):
					await get_tree().physics_frame;get_viewport().disable_3d=true
					if Spiel.in_gespraech and i9%12==0:Input.action_press("weiter")
					elif i9%12==3:Input.action_release("weiter")
					if not Spiel.in_gespraech and i9%50==0 and Spiel.hud.ziele.size()>0 and not s.z in [Spieler.Z.FEST,Spieler.Z.RAD]:
						var z9:=Spiel.hud._zp(Spiel.hud.ziele[0]);if z9!=Vector3.INF and z9.distance_to(s.global_position)>4.0:var r9:=(s.global_position-z9)*Vector3(1,0,1);r9=r9.normalized()*1.4;s.versetze(Vector3(z9.x+r9.x,Spiel.fauna._hoehe(z9.x+r9.x,z9.z+r9.z)+.06,z9.z+r9.z),atan2(r9.x,r9.z));Spiel.kamera.setze(s,atan2(r9.x,r9.z))
					elif not Spiel.in_gespraech and i9%50==25:Input.action_press("aktion")
					elif i9%50==28:Input.action_release("aktion")
				if q.size()>11:Spiel.kamera.gier=deg_to_rad(float(q[11]))
				await warte(.4)
			"karte":Spiel.menue.karte_zeigen();await warte(.4)
			"pause":Spiel.menue.pause();await warte(.4)
			"seite":Spiel.menue.pause();await warte(.2);Spiel.menue.auf(q[9]);await warte(.4)
			"autos":
				for j in 7:
					var au:=Fahrzeug.neu(["kombi","klein","limousine","wache","taxi","lieferwagen","rolvering"][j],[1,0,4,0,0,3,0][j]);Spiel.verkehr.add_child(au);Spiel.verkehr.autos.append(au);au.set_meta("fest",true);var r0:=s.global_basis.x;var v0:=-s.global_basis.z;au.global_transform=Transform3D(Basis(Vector3.UP,s.rotation.y+(2.5 if j<4 else .7)),s.global_position+v0*(5.0+(j%4)*.8+(5.5 if j>3 else 0.0))+r0*((j%4)*3.6-(5.6 if j<4 else 4.0))+Vector3.UP*.3);e.append(au)
				await warte(1.0);s.visible=false
			"gegner":
				for g in e:g.letzte=s.global_position;g.alarm(false)
				await warte(.9);Input.action_press("schlagen");await warte(.2)
			"auto":
				var au:=Fahrzeug.neu("kombi",1);Spiel.verkehr.add_child(au);Spiel.verkehr.autos.append(au);au.global_transform=Transform3D(Basis(Vector3.UP,deg_to_rad(float(q[2]))),s.global_position+Vector3.UP*.2);au.set_meta("fest",true);s.einsteigen(au);await warte(.5);Input.action_press("gas");await warte(3.0);e.append(au)
			"gespraech":
				var p:=Passant.neu("Gardener_Male_01");Spiel.leute.add_child(p);Spiel.leute.leute.append(p);p.name_anzeige="Hauke Tamms";p.setze(s.global_position+s.vorn()*1.6,s.rotation.y+PI);p.t=Passant.T.ROLLE;p.fig.spiele("stehen1");e.append(p);Spiel.auftraege.rollen["Hauke Tamms"]=p;Spiel.auftraege.gespraech(p,[["Hauke Tamms","Um zwanzig vor drei ging der Leuchtturm aus. Leuchttürme gehen nicht einfach so aus."],["Mika","Und am Morgen lag der Knurrhahn auf den Steinen."],["Hauke Tamms","Und von Jonte keine Spur."]]);await warte(1.0);await bild(k);k+=1
				Input.action_press("weiter");await warte(.1);Input.action_release("weiter");await warte(.8);await bild(k);k+=1;Input.action_press("weiter");await warte(.1);Input.action_release("weiter");await warte(.8)
		if q.size()>15 and bef!="seite":var c:=Spiel.kamera;c.zeige(Vector3(float(q[9]),float(q[10]),float(q[11])),Vector3(float(q[12]),float(q[13]),float(q[14])),float(q[15]),false);await warte(.3)
		await bild(k);k+=1;s.visible=true
		if q.size()>15 and bef!="seite":Spiel.kamera.frei()
		for n in ["vor","rennen","zielen","schlagen","gas"]:Input.action_release(n)
		if Spiel.menue.offen:Spiel.menue.zu()
		if s.z==Spieler.Z.AUTO:s.aussteigen(true)
		if bef in ["gespraech","zettel","wahl"]:Spiel.auftraege.abbruch();Spiel.hud.zettel_={};Spiel.hud.wahl_={};Spiel.in_gespraech=false;Eingabe.gesperrt=false;s.fest(false)
		if bef in ["sturm","blitz"]:Zeit.sturm=0.0;Zeit.blitz=0.0
		if bef=="bahn":Spiel.kamera.frei()
		if bef=="laden":Spiel.menue._lad=-1.0
		if bef=="fahndung":Spiel.fahndung_leeren()
		s.waffe_nehmen("faust")
		for g in e:
			if not is_instance_valid(g):continue
			if g is Fahrzeug:Spiel.verkehr.autos.erase(g)
			if g is Passant:Spiel.leute.leute.erase(g)
			g.queue_free()
	print("Fertig");get_tree().quit()
