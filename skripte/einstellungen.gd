extends Node
## Grafik, Ton und Bedienung. Wird in user://einstellungen.cfg gemerkt.
signal neu
const DATEI:="user://einstellungen.cfg"
const STUFEN:=["Niedrig","Mittel","Hoch","Sehr hoch"]
## je Stufe: Bildskala min/max (bezogen auf "linien" Bildzeilen), Schattenkarte, Schattenweite, Detailgrenze, Passanten, Verkehr, SSAO, SSR, Schattenweichheit, Sichtweite der Details, Texturschaerfe schraeg (2^n), Rasen (ab hier duenner, Ende, feine Halme bis; in Metern)
const WERTE:=[{"min":.50,"max":.67,"schatten":2048,"weite":52.0,"lod":1.8,"leute":24,"verkehr":6,"ssao":false,"ssr":false,"weich":0,"sicht":.8,"fein":.55,"linien":1080,"aniso":2,"gras":[0,0,0]},
	{"min":.58,"max":.80,"schatten":4096,"weite":78.0,"lod":1.3,"leute":42,"verkehr":10,"ssao":false,"ssr":false,"weich":0,"sicht":1.0,"fein":.8,"linien":1080,"aniso":3,"gras":[8.0,14.0,6.0]},
	{"min":.67,"max":1.0,"schatten":4096,"weite":100.0,"lod":.9,"leute":66,"verkehr":14,"ssao":true,"ssr":true,"weich":1,"sicht":1.0,"fein":1.35,"linien":1080,"aniso":3,"gras":[13.0,22.0,9.0]},
	{"min":.75,"max":1.0,"schatten":8192,"weite":150.0,"lod":.6,"leute":92,"verkehr":18,"ssao":true,"ssr":true,"weich":2,"sicht":1.5,"fein":1.9,"linien":1440,"aniso":4,"gras":[24.0,40.0,15.0]}]
var stufe:=1
var auto_skala:=true
var ziel_fps:=60            # 30, 60 oder 0 (frei)
var fps_anzeige:=true
var vollbild:=true
var schirm:=-1             # -1 = der Bildschirm, auf dem das Spiel startet
var vsync:=true
var glaettung:=2             # 0 aus, 1 FXAA, 2 SMAA, 3 MSAA 2x
var mobil:=false             # sparsamer Renderer (Neustart noetig)
var vulkan:=false            # Ersatztreiber statt Metal (nur Mac, Neustart noetig)
var laut:=.9
var musik:=.55
var effekte:=.9
var kamera_tempo:=1.0
var maus_tempo:=1.0
var invertiert:=false
var vibration:=true
var unschaerfe:=true           # Tiefenunschaerfe in Gespraechen
var wackeln:=1.0             # Kamerawackeln bei Treffern, 0 bis 1
var hilfe_zielen:=true
var untertitel_gross:=true
var stimmen:=.8
var gemurmel:=true             # leises Gemurmel, wenn jemand spricht
var haften:=true               # Zielhilfe: nach dem ersten Treffer bleibt das Fadenkreuz weich am Gegner
var schwer:=1                # Schwierigkeit: 0 leicht, 1 normal, 2 schwer
var knopf_tausch:=false
var skala:=.75
var geraet_metall:=false
var _zeit:=0.0;var _bilder:=0;var _ruhe:=3.0;var bild_ms:=16.0;var _gemessen:=0.0
const FELDER:=["stufe","auto_skala","ziel_fps","fps_anzeige","vollbild","schirm","vsync","glaettung","mobil","vulkan","laut","musik","effekte","kamera_tempo","maus_tempo","invertiert","vibration","hilfe_zielen","untertitel_gross","knopf_tausch","schwer","gemurmel","haften","wackeln","unschaerfe","stimmen"]
## Schaden an Spielfigur und Auto
func haerte()->float:return [.5,1.0,1.4][clampi(schwer,0,2)]
## wie schnell Wachen und Beschattete misstrauisch werden
func wachsam()->float:return [.65,1.0,1.25][clampi(schwer,0,2)]
func _ready()->void:
	process_mode=Node.PROCESS_MODE_ALWAYS
	for b in ["Musik","Effekte","Umgebung","Stimmen","Innen"]:
		if AudioServer.get_bus_index(b)<0:AudioServer.add_bus();var i:=AudioServer.bus_count-1;AudioServer.set_bus_name(i,b);AudioServer.set_bus_send(i,"Master")
	var c:=ConfigFile.new()
	if c.load(DATEI)==OK:
		for f in FELDER:set(f,c.get_value("spiel",f,get(f)))
	geraet_metall=OS.get_name()=="macOS"
	stufe=clampi(stufe,0,STUFEN.size()-1);skala=wert("max") if not auto_skala else (float(wert("min"))+float(wert("max")))*.5
	erster_start=not FileAccess.file_exists(DATEI)
	if OS.has_feature("template") and not OS.get_cmdline_user_args().has("--leistungstest"):
		var w:=ConfigFile.new()
		if w.load(WACHE)==OK:
			start_text=str(w.get_value("start","text",""));versuche=int(w.get_value("start","versuche",0))
			if w.get_value("start","offen",false):ausweichen("Der letzte Start wurde nicht fertig.")
		# Der Grafikmodus laesst sich nur beim Programmstart waehlen: einmal mit den passenden Angaben neu starten
		if not OS.get_cmdline_user_args().has("--neugestartet"):
			if (mobil and RenderingServer.get_current_rendering_method()!="mobile") or (vulkan and RenderingServer.get_current_rendering_driver_name()=="metal"):neustart();return
		_wache(true)
	anwenden.call_deferred()
func neustart()->void:
	speichern();_wache(false);var a:=PackedStringArray(["--rendering-method","mobile" if mobil else "forward_plus"])
	if vulkan:a.append_array(["--rendering-driver","vulkan"])
	a.append_array(["--","--neugestartet"]);OS.set_restart_on_exit(true,a);get_tree().quit()
# ---- Startwache ------------------------------------------------------------
# Kommt ein Start nicht bis ins Hauptmenue oder bleibt das 3D-Bild leer, waehlt das Spiel einen vertraeglicheren Grafikmodus.
const WACHE:="user://startwache.cfg"
var start_text:="";var versuche:=0;var erster_start:=false;var _wacht:=false
func _wache(offen:bool)->void:
	_wacht=offen;var c:=ConfigFile.new();c.set_value("start","offen",offen);c.set_value("start","text",start_text);c.set_value("start","versuche",versuche);c.save(WACHE)
func _exit_tree()->void:
	if _wacht:_wache(false)   # ordentlich beendet, kein Absturz
## Reihe: normal, sparsamer Renderer, sparsamer Renderer mit Vulkan (nur Mac), wieder normal
func ausweichen(grund:String)->bool:
	versuche+=1;if versuche>3:return false
	if not mobil:mobil=true;start_text=grund+" Das Spiel nutzt jetzt den sparsamen Renderer."
	elif not vulkan and OS.get_name()=="macOS":vulkan=true;start_text=grund+" Das Spiel nutzt jetzt den Ersatz-Grafiktreiber Vulkan."
	else:mobil=false;vulkan=false;start_text=grund+" Das Spiel nutzt wieder den normalen Grafikmodus."
	start_text+=" Umstellen: Einstellungen.";speichern();return true
## Wird nach einigen Sekunden im Hauptmenue aufgerufen: true = Bild in Ordnung
func start_pruefen()->bool:
	if not _wacht:return true
	await RenderingServer.frame_post_draw;var b:=get_viewport().get_texture().get_image()
	if b!=null and not b.is_empty():
		var kl:=9.0;var gr:=0.0   # rechte Bildhaelfte, dort liegt kein Menue
		for i in 240:var l:=b.get_pixel(int(b.get_width()*(.55+.0275*(i%16))),int(b.get_height()*(.08+.055*floorf(i/16.0)))).get_luminance();kl=minf(kl,l);gr=maxf(gr,l)
		if gr-kl<.02 and ausweichen("Das 3D-Bild blieb leer."):neustart();return false
	start_gut();return true
func start_gut()->void:start_text="";versuche=0;_wache(false)
func wert(k:String)->Variant:return WERTE[stufe][k]
func speichern()->void:
	var c:=ConfigFile.new()
	for f in FELDER:c.set_value("spiel",f,get(f))
	c.save(DATEI)
func setze(f:String,v:Variant)->void:
	set(f,v)
	if f=="stufe":skala=(float(wert("min"))+float(wert("max")))*.5
	speichern();anwenden()
var _wechsel:=false
## Vollbild und Bildschirm. Der Mac blendet beim Verlassen des Vollbilds etwa eine Sekunde lang ueber, deshalb laeuft ein Wechsel in Schritten.
func _fenster_setzen()->void:
	if _wechsel:return
	if schirm>=0 and schirm<DisplayServer.get_screen_count() and DisplayServer.window_get_current_screen()!=schirm:
		_wechsel=true
		if DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED);await get_tree().create_timer(1.3,true,false,true).timeout
			DisplayServer.window_set_current_screen(schirm);await get_tree().create_timer(.4,true,false,true).timeout
		else:DisplayServer.window_set_current_screen(schirm)
		_wechsel=false
	var m:=DisplayServer.WINDOW_MODE_FULLSCREEN if vollbild else DisplayServer.WINDOW_MODE_WINDOWED
	if DisplayServer.window_get_mode()!=m and OS.has_feature("template"):DisplayServer.window_set_mode(m)
	_skala_setzen()
func ist_forward()->bool:return RenderingServer.get_current_rendering_method()=="forward_plus"
func anwenden()->void:
	var v:=get_viewport()
	if DisplayServer.get_name()!="headless":
		if not OS.get_cmdline_args().has("--fenster") and not OS.get_cmdline_user_args().has("--fenster"):
			_fenster_setzen()
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if vsync else DisplayServer.VSYNC_DISABLED)
	Engine.max_fps=ziel_fps
	var metall:=geraet_metall and RenderingServer.get_current_rendering_driver_name()=="metal"
	v.scaling_3d_mode=Viewport.SCALING_3D_MODE_METALFX_SPATIAL if metall else (Viewport.SCALING_3D_MODE_FSR if ist_forward() else Viewport.SCALING_3D_MODE_BILINEAR)
	_skala_setzen()
	v.msaa_3d=Viewport.MSAA_2X if glaettung==3 else Viewport.MSAA_DISABLED
	v.screen_space_aa=Viewport.SCREEN_SPACE_AA_SMAA if glaettung==2 else (Viewport.SCREEN_SPACE_AA_FXAA if glaettung==1 else Viewport.SCREEN_SPACE_AA_DISABLED)
	v.mesh_lod_threshold=float(wert("lod"))*get_window().size.y/1080.0
	RenderingServer.directional_shadow_atlas_set_size(int(wert("schatten")),true)
	RenderingServer.directional_soft_shadow_filter_set_quality([RenderingServer.SHADOW_QUALITY_SOFT_LOW,RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM,RenderingServer.SHADOW_QUALITY_SOFT_HIGH][int(wert("weich"))])
	v.anisotropic_filtering_level=int(wert("aniso")) as Viewport.AnisotropicFiltering;if Spiel.welt:Spiel.welt.sichtweite(float(wert("sicht")))
	Zeit.schattenweite=wert("weite")
	if Zeit.licht:Zeit.licht.directional_shadow_max_distance=wert("weite");Zeit.licht.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS if stufe>0 else DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	if Zeit.umgebung:
		var u:=Zeit.umgebung;u.ssao_enabled=wert("ssao") and ist_forward();u.ssao_radius=1.1;u.ssao_intensity=1.6;u.ssao_light_affect=.12;u.ssao_ao_channel_affect=.6
		u.ssr_enabled=wert("ssr") and ist_forward();u.ssr_max_steps=72 if stufe>2 else 40;u.ssr_fade_in=.12;u.ssr_fade_out=2.0;u.ssr_depth_tolerance=.25
	for x in [["Master",laut],["Musik",musik],["Effekte",effekte],["Umgebung",effekte*.9],["Innen",effekte*.9],["Stimmen",stimmen]]:
		var i:=AudioServer.get_bus_index(x[0]);AudioServer.set_bus_volume_db(i,linear_to_db(maxf(float(x[1]),.0001)));AudioServer.set_bus_mute(i,float(x[1])<=.001)
	Eingabe.tauschen(knopf_tausch);neu.emit()
func _skala_setzen()->void:
	# Bei 4K-Fernsehern und dem Mac-Bildschirm wird die 3D-Aufloesung auf 1080 Bildzeilen bezogen, bei "Sehr hoch" auf 1440
	var h:=float(maxi(get_window().size.y,1));get_viewport().scaling_3d_scale=clampf(skala*minf(1.0,float(wert("linien"))/h),.25,1.0)
var _lahm:=0.0
func _process(dt:float)->void:
	bild_ms=lerpf(bild_ms,dt*1000.0,.05)
	if _lahm>=0.0 and Spiel.laeuft and not get_tree().paused and OS.has_feature("template"):
		_lahm=_lahm+dt if bild_ms>40.0 else maxf(0.0,_lahm-dt)
		if _lahm>15.0:_lahm=-1.0;Spiel.hud.hinweis("Es ruckelt? "+("Pause, Einstellungen, Grafik und Bild: Grafik „Niedrig“ hilft." if stufe>0 else "Pause, Einstellungen, Grafik und Bild: „Sparsamer Renderer“ hilft."),8.0)
	if not auto_skala or get_tree().paused or ziel_fps==0:return
	_zeit+=dt;_bilder+=1;_ruhe-=dt
	if _zeit<.5:return
	var gpu:=RenderingServer.viewport_get_measured_render_time_gpu(get_viewport().get_viewport_rid()) if _gemessen>0.0 else 0.0
	var ms:=_zeit*1000.0/_bilder;_zeit=0.0;_bilder=0
	if _gemessen==0.0:RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(),true);_gemessen=1.0;return
	if _ruhe>0.0:return
	var soll:=1000.0/maxf(ziel_fps,30);var alt:=skala
	var last:=gpu if gpu>.5 else ms
	if ms>soll*1.12 and (gpu<=.5 or gpu>soll*.85):skala-=.05
	elif ms<soll*1.06 and last<soll*.72:skala+=.05
	skala=clampf(snappedf(skala,.01),wert("min"),wert("max"))
	if not is_equal_approx(alt,skala):_skala_setzen();_ruhe=1.6 if skala<alt else 4.0
func text_kurz()->String:return "%d FPS  %s  %d %%"%[Engine.get_frames_per_second(),STUFEN[stufe],int(round(skala*100))]
