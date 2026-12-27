extends Node
## Einstieg: laedt die Stadt, zeigt das Hauptmenue und startet das Spiel
const FLUG:=[[Vector3(-20,9,205),Vector3(10,6,150)],[Vector3(-3,6,168),Vector3(0,5,120)],[Vector3(1,5.4,118),Vector3(0,5.2,70)],[Vector3(-2,7,60),Vector3(0,6,0)],[Vector3(6,16,8),Vector3(-12,10,-60)],[Vector3(40,30,-20),Vector3(-20,12,-70)],[Vector3(90,38,60),Vector3(0,8,120)],[Vector3(60,24,210),Vector3(-30,6,160)],[Vector3(-20,9,205),Vector3(10,6,150)]]
var _nr:=0;var _probe:Figur;var _test_aus:=false
func _ready()->void:
	process_mode=Node.PROCESS_MODE_ALWAYS;var h:=Hud.new();Spiel.hud=h;add_child(h);var m:=Menue.new();Spiel.menue=m;add_child(m);m.laden_zeigen(0.0);m.gewaehlt.connect(_wahl);await get_tree().process_frame;await get_tree().process_frame
	await welt_bauen();m.laden_zeigen(-1.0)
	if OS.get_cmdline_user_args().has("--leistungstest"):await messen();return
	hauptmenue();var l:=[];l.append_array(Passanten.STADT);l.append_array(Passanten.HAFEN);l.append_array(Passanten.SPORT);l.append_array(Passanten.HAENDLER);l.append_array(Spiel.MODELLE);l.append_array(["Police_Male_03","Police_Female_01","Security_Male_01"]);for b in Spiel.leute.bewohner:l.append(b.modell)
	for f in DirAccess.get_files_at("res://figuren"):
		var g:=f.trim_suffix(".remap");if g.ends_with(".scn") and not l.has(g.trim_suffix(".scn")):l.append(g.trim_suffix(".scn"))   # der Rest: Szenen, Ereignisse, Nebenauftraege
	Figur.vorladen(l,get_tree());m.unten=Einstellungen.start_text;await get_tree().create_timer(5.0).timeout
	if m.hauptmenue:Einstellungen.start_pruefen()
	else:Einstellungen.start_gut()
func welt_bauen()->void:
	var w:=Welt.new();w.name="Welt";w.process_mode=Node.PROCESS_MODE_PAUSABLE;Spiel.welt=w;w.fortschritt.connect(func(a:float):Spiel.menue.laden_zeigen(a*.92));add_child(w);move_child(w,0);await w.lade_alles();Einstellungen.anwenden()
	await get_tree().physics_frame;Spiel.netz=Netz.new(w);Navi.laden(w);Figur.vorbereiten();Spiel.menue.laden_zeigen(.95);await get_tree().process_frame
	var k:=Kamera.new();k.process_mode=Node.PROCESS_MODE_PAUSABLE;Spiel.kamera=k;w.add_child(k);w.kamera_nah=k.c;Ton.ohr=k.c
	var s:=Spieler.new();s.name="Spieler";s.kamera=k;s.aufbauen(Spiel.stand.modell);w.add_child(s);Spiel.spieler=s;s.fest(true)
	Spiel.tueren.clear();for t in w.daten.tueren:var x:=Tuer.neu(t);w.add_child(x);Spiel.tueren.append(x)
	var v:=Verkehr.new(w,Spiel.netz);v.name="Verkehr";w.add_child(v);Spiel.verkehr=v;var l:=Passanten.new(w,Spiel.netz);l.name="Leute";w.add_child(l);Spiel.leute=l
	w.add_child(Regen.new());w.add_child(Grenze.new());Spiel.fauna=Fauna.new();w.add_child(Spiel.fauna);Spiel.geheim=Geheimnisse.new();w.add_child(Spiel.geheim);Spiel.auftraege=Auftraege.new();w.add_child(Spiel.auftraege);Spiel.szenen=Szenen.new();w.add_child(Spiel.szenen);Spiel.ereignisse=Ereignisse.new();w.add_child(Spiel.ereignisse);Spiel.neben=Neben.new();w.add_child(Spiel.neben);Spiel.folgen=Folgen.new();w.add_child(Spiel.folgen);Spiel.besitz=Besitz.new();w.add_child(Spiel.besitz);Spiel.garage=Garage.new();w.add_child(Spiel.garage);Spiel.radio=Radio.new();w.add_child(Spiel.radio);Spiel.menue.laden_zeigen(.97);s.global_position=Vector3(0,w.boden_y(0,120)+.1,120);k.setze(s,0.0);await get_tree().process_frame;await Vorwaermen.los(w,k.c);Spiel.menue.laden_zeigen(1.0)
	for i in 3:await get_tree().process_frame
func hauptmenue()->void:
	Spiel.laeuft=false;Spiel.auftraege.abbruch();Spiel.fahndung_leeren();Spiel.hud.sichtbar=false;var s:=Spiel.spieler;s.versetze(Vector3(0,Spiel.welt.boden_y(4.2,120)+.05,120)+Vector3(4.2,0,0),0.0);s.fest(true);s.visible=false;Zeit.setze(18.3,.9,.46,0.0);Zeit.laeuft=false;Spiel.leute.alle_weg();Spiel.verkehr.neu_ordnen();Spiel.kamera.fliege(FLUG,96.0);Ton.musik("titel");Spiel.menue.haupt();Spiel.hud.schwarz(1.0);Spiel.hud.blende(0.0,1.2);_flug_wache()
func _flug_wache()->void:
	while Spiel.menue.hauptmenue and Spiel.kamera.modus==Kamera.M.FLUG:
		await get_tree().create_timer(.5).timeout
		if Spiel.kamera.modus==Kamera.M.FLUG and Spiel.kamera.flug_fertig() and Spiel.menue.hauptmenue:Spiel.kamera.fliege(FLUG,96.0)
		if Spiel.kamera.modus==Kamera.M.FLUG and Spiel.menue.hauptmenue:var p:=Spiel.kamera.c.global_position;Spiel.spieler.global_position=Vector3(p.x,0,p.z) if false else Vector3(clampf(p.x,-30,30),6.0,clampf(p.z-22.0,-40,160));Spiel.spieler.velocity=Vector3.ZERO
func _wahl(w:String)->void:
	match w:
		"weiter":
			if not Spiel.laden_stand():Spiel.menue.auf("lade_fehler");return
			await beginnen(false)
			if Spiel.aus_sicherung:Spiel.hud.hinweis("Der letzte Spielstand war beschädigt. Es geht mit der Sicherung davor weiter.",7.0)
		"neu":await figurwahl()
		"figur_l","figur_r":_nr=wrapi(_nr+(1 if w=="figur_r" else -1),0,4);_probe_zeigen()
		"figur":Spiel.neuer_stand();Spiel.stand.modell=Spiel.MODELLE[_nr];_probe.queue_free();_probe=null;await beginnen(true)
		"haupt":await Spiel.hud.blende(1.0,.6);hauptmenue()
		"test":await messen()
		"messung_zu":hauptmenue()
func figurwahl()->void:
	await Spiel.hud.blende(1.0,.5);Zeit.setze(18.2,.85,.46);Spiel.menue.stapel.clear();Spiel.menue.seite="";Spiel.menue.auf("figur");_probe_zeigen();var p:=Vector3(-.9,Spiel.welt.boden_y(-.9,104),104);Spiel.kamera.zeige(p+Vector3(1.05,1.25,2.9),p+Vector3(.42,1.02,0),40.0);Spiel.spieler.global_position=Vector3(0,20,60);await Spiel.hud.blende(0.0,.7)
func _probe_zeigen()->void:
	if _probe:_probe.queue_free()
	_probe=Figur.neu(Spiel.MODELLE[_nr]);Spiel.welt.add_child(_probe);_probe.global_position=Vector3(-.9,Spiel.welt.boden_y(-.9,104),104);_probe.rotation.y=PI-.25;_probe.spiele("stehen1",0.0);_probe.fern=1.0;_probe.koerper.blick_ziel=_probe.global_position+Vector3(1.05,1.6,3.0);Spiel.menue.liste[0]["nr"]=_nr
func beginnen(neu:bool)->void:
	await Spiel.hud.blende(1.0,.8);Spiel.menue.hauptmenue=false;Spiel.menue.zu();var s:=Spiel.spieler;s.visible=true;Zeit.laeuft=true;Spiel.anwenden_stand();if s.fig.modell!=Spiel.stand.modell:s.modell_wechseln(Spiel.stand.modell)
	s.leben=s.leben_max;s.ko=false;s.fest(false);Spiel.kamera.setze(s,s.rotation.y);Spiel.hud.sichtbar=true;Spiel.neben.alle_weg();Spiel.folgen.leeren();Spiel.besitz.leeren();Spiel.garage.leeren();Spiel.leute.alle_weg();Spiel.verkehr.neu_ordnen();Spiel.geheim.aufbauen();Fahrrad.aufstellen();Ton.musik("");Spiel.laeuft=true
	if neu:Spiel.auftraege.starte(0)
	else:
		Spiel.auftraege.vorbereiten();for i in 20:await get_tree().process_frame
		await Spiel.hud.blende(0.0,1.2)
# ---- Leistungstest ---------------------------------------------------------
const MESS:=[[Vector3(0,3.9,172),Vector3(0,4.2,140)],[Vector3(.6,4.1,140),Vector3(0,4.4,100)],[Vector3(-.6,4.2,104),Vector3(0,4.6,60)],[Vector3(0,4.9,70),Vector3(0,5.0,20)],[Vector3(0,6.2,16),Vector3(-6,6.5,-40)],[Vector3(10,8.0,-20),Vector3(-26,8.0,-70)],[Vector3(34,9.5,-40),Vector3(0,6.0,-10)],[Vector3(20,16,20),Vector3(0,3,120)],[Vector3(30,20,120),Vector3(120,4,200)],[Vector3(120,10,196),Vector3(240,5,210)],[Vector3(210,5.5,240),Vector3(300,5,215)],[Vector3(150,9,190),Vector3(20,5,180)],[Vector3(40,5,186),Vector3(-60,5,184)]]
func messen()->void:
	var e:=Einstellungen;var alt:=[e.ziel_fps,e.vsync,e.auto_skala];await Spiel.hud.blende(1.0,.4);Spiel.menue.offen=false;Spiel.menue.seite="";Spiel.menue.hauptmenue=true;Spiel.hud.sichtbar=false;Zeit.setze(18.35,.95,.46,0.0);Zeit.laeuft=false;Engine.max_fps=0;DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED);e.auto_skala=false;Spiel.spieler.visible=false;Spiel.kamera.fliege(MESS,56.0);Spiel.leute.alle_weg();Spiel.verkehr.neu_ordnen();await Spiel.hud.blende(0.0,.4);await get_tree().create_timer(2.0).timeout;Spiel.kamera.fliege(MESS,56.0)
	var ms:PackedFloat32Array=[];var kurve:PackedFloat32Array=[];var s:=0.0;var n:=0;var rid:=get_viewport().get_viewport_rid();RenderingServer.viewport_set_measure_render_time(rid,true);var gpu:=0.0;var cpu:=0.0;var zug:=0.0;var t0:=Time.get_ticks_usec();var alt_t:=t0;var dauer:=float(OS.get_environment("MESSDAUER")) if OS.get_environment("MESSDAUER")!="" else 56.0
	while (Time.get_ticks_usec()-t0)/1e6<dauer:
		await get_tree().process_frame;var j:=Time.get_ticks_usec();var d:=(j-alt_t)/1000.0;alt_t=j;ms.append(d);s+=d;n+=1;gpu+=RenderingServer.viewport_get_measured_render_time_gpu(rid);cpu+=RenderingServer.viewport_get_measured_render_time_cpu(rid)+RenderingServer.get_frame_setup_time_cpu();zug+=Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME);var p:=Spiel.kamera.c.global_position;Spiel.spieler.global_position=Vector3(p.x,40,p.z)
		if s>=500.0:kurve.append(n*1000.0/s);s=0.0;n=0
	var summe:=0.0;for x in ms:summe+=x
	var l:=Array(ms);l.sort();var schnitt:=ms.size()*1000.0/maxf(summe,1.0);var eins:float=1000.0/maxf(l[int(l.size()*.99)],.01);var schlecht:float=1000.0/maxf(l[l.size()-1],.01);var c:=float(maxi(ms.size(),1));var bild:=get_window().size
	var rat:="Sehr gut: 60 FPS sind drin." if eins>58 else ("Gut: Stelle die Ziel-Bildrate auf 60 FPS und lass die automatische Auflösung an." if schnitt>58 else ("In Ordnung: 30 FPS laufen stabil. Stelle die Ziel-Bildrate auf 30 FPS, dann bleibt das Gerät kühler." if eins>31 else "Knapp: Stelle die Grafik auf Niedrig oder schalte den sparsamen Renderer ein."))
	var z:=[["Bilder pro Sekunde (Schnitt)","%.1f"%schnitt],["Langsamste 1 %","%.1f"%eins],["Langsamstes Bild","%.1f"%schlecht],["Grafikchip je Bild","%.1f ms"%(gpu/c)],["Prozessor (Zeichnen) je Bild","%.1f ms"%(cpu/c)],["Zeichenaufrufe je Bild","%d"%int(zug/c)],["Fenster / 3D-Auflösung","%d×%d / %d %%"%[bild.x,bild.y,int(get_viewport().scaling_3d_scale*100)]],["Grafikstufe",e.STUFEN[e.stufe]],["Renderer",RenderingServer.get_current_rendering_method()+" / "+RenderingServer.get_current_rendering_driver_name()],["Grafikgerät",RenderingServer.get_video_adapter_name()]]
	Spiel.menue.mess={"zeilen":z,"kurve":kurve,"text":rat+" Der Bericht liegt auch als Textdatei bereit: leistungstest.txt im Spielordner (siehe Anleitung)."}
	var f:=FileAccess.open("user://leistungstest.txt",FileAccess.WRITE);if f:f.store_line("Haversund Leistungstest "+Time.get_datetime_string_from_system());for q in z:f.store_line(q[0]+": "+q[1])
	if f:f.store_line("Verlauf je halbe Sekunde: "+", ".join(Array(kurve).map(func(x):return "%.0f"%x)));f.close()
	for q in z:print(q[0],": ",q[1])
	e.ziel_fps=alt[0];e.auto_skala=alt[2];e.anwenden()
	if OS.get_cmdline_user_args().has("--leistungstest"):print("Messung fertig");get_tree().quit();return
	Spiel.menue.hauptmenue=true;Spiel.menue.stapel.clear();Spiel.menue.seite="";Spiel.menue.auf("messung");Spiel.menue._maus(true)
