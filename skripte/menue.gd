class_name Menue extends CanvasLayer
## Hauptmenue, Pause, Einstellungen, Karte, Steuerung, Figurenwahl, Leistungstest. Eigene Liste, bedienbar mit Controller, Tastatur und Maus.
var offen:=false;var seite:="";var liste:Array=[];var wahl:=0;var titel:="";var text_:="";var stapel:Array=[];var bild:Control;var _t:=0.0;var _halt:=0.0;var _ri:=0;var h:Hud;var _rects:Array=[];var _auf:=0.0;var karte_an:=false;var _kp:=Vector2(.5,.5);var _kz:=1.0;var _karte:Texture2D;var scroll:=0.0;var _maus_alt:=Vector2.ZERO;var hauptmenue:=false;var unten:="";var _lad:=-1.0;var ladebild:Texture2D;var mess:Dictionary={}
signal gewaehlt(s:String)
var _umbruch:PackedStringArray=[];var _umbruch_von:=""
func _ready()->void:
	layer=20;process_mode=Node.PROCESS_MODE_ALWAYS;bild=Control.new();bild.set_anchors_preset(Control.PRESET_FULL_RECT);bild.draw.connect(_malen);bild.mouse_filter=Control.MOUSE_FILTER_IGNORE;add_child(bild);h=Spiel.hud;_karte=load("res://texturen/karte.webp")
	if ResourceLoader.exists("res://texturen/ladebild.webp"):ladebild=load("res://texturen/ladebild.webp")
func laden_zeigen(a:float)->void:_lad=a;bild.queue_redraw()
func _maus(ja:bool)->void:Input.mouse_mode=Input.MOUSE_MODE_VISIBLE if ja else Input.MOUSE_MODE_CAPTURED
func auf(s:String)->void:
	if offen and seite!="":stapel.append([seite,wahl])
	offen=true;_seite(s)
func zurueck()->void:
	if karte_an:
		karte_an=false;if stapel.is_empty():zu();return
	if stapel.is_empty():
		if not hauptmenue:zu()
		return
	var a:Array=stapel.pop_back();_seite(a[0]);wahl=mini(a[1],liste.size()-1);Ton.spiele("m_zurueck",-8.0)
func zu()->void:
	offen=false;seite="";stapel.clear();karte_an=false;get_tree().paused=false;_maus(false);Eingabe.gesperrt=Spiel.in_gespraech;Eingabe.still()
func pause()->void:stapel.clear();seite="";hauptmenue=false;get_tree().paused=true;_maus(true);Ton.spiele("m_auf",-8.0);auf("pause")
func rucksack()->void:pause();stapel.clear();seite="";auf("rucksack")
func karte_zeigen()->void:
	if not offen:get_tree().paused=true;stapel.clear();offen=true;_maus(true)
	else:stapel.append([seite,wahl])
	seite="karte";karte_an=true;liste=[];var p:=Spiel.spieler.global_position;_kp=Vector2((p.x+512)/1024.0,(p.z+512)/1024.0);_kz=1.9;Ton.spiele("m_auf",-8.0)
func haupt()->void:hauptmenue=true;stapel.clear();seite="";offen=true;get_tree().paused=false;_maus(true);auf("haupt")
func _k(t:String,f:Callable,info:="")->Dictionary:return {"t":t,"f":f,"info":info}
func _w(t:String,feld:String,werte:Array,namen:Array,info:="")->Dictionary:return {"t":t,"feld":feld,"werte":werte,"namen":namen,"info":info}
func _seite(s:String)->void:
	seite=s;wahl=0;scroll=0.0;text_="";unten="";_auf=0.0
	match s:
		"haupt":
			titel="";liste=[]
			if Spiel.hat_stand():liste.append(_k("Weiterspielen",func():gewaehlt.emit("weiter")))
			liste.append_array([_k("Neues Spiel",func():auf("neu_frage") if Spiel.hat_stand() else gewaehlt.emit("neu")),_k("Einstellungen",func():auf("einstellungen")),_k("Steuerung",func():auf("steuerung")),_k("Leistungstest",func():gewaehlt.emit("test"),"Misst eine Minute lang, wie flüssig das Spiel auf diesem Gerät läuft."),_k("Mitwirkende und Quellen",func():auf("quellen")),_k("Beenden",func():get_tree().quit())])
		"neu_frage":titel="Neues Spiel beginnen?";text_="Der gespeicherte Spielstand wird dabei überschrieben.";liste=[_k("Nein, zurück",zurueck),_k("Ja, neu beginnen",func():gewaehlt.emit("neu"))]
		"lade_fehler":
			titel="Spielstand nicht lesbar";text_="Dieser Spielstand stammt aus einer neueren Version von Haversund. Mit der neuesten Version kannst du weiterspielen." if Spiel.lade_fehler=="neuer" else "Die Datei mit deinem Spielstand ist beschädigt, die Sicherung auch. Es wurde nichts überschrieben."
			liste=[_k("Zurück",zurueck)]
		"pause":
			titel="Pause";liste=[_k("Fortsetzen",zu),_k("Karte",karte_zeigen),_k("Rucksack",func():auf("rucksack"))]
			if Spiel.auftraege and Spiel.auftraege.aktiv and not Spiel.auftraege.neben_akt.is_empty():liste.append(_k("Nebenauftrag abbrechen",func():zu();Spiel.auftraege.neben_ende(false),"Du kannst jederzeit neu damit anfangen."))
			elif Spiel.auftraege and Spiel.auftraege.aktiv:liste.append(_k("Auftrag neu starten",func():zu();Spiel.auftraege.neu_starten(),"Zurück zum Beginn des laufenden Auftrags."))
			liste.append_array([_k("Speichern",func():
				if Spiel.auftraege.aktiv:unten="Während eines Auftrags wird nicht gespeichert. Der Stand von davor ist sicher."
				else:unten="Gespeichert." if Spiel.speichern(false) else "Speichern hat nicht geklappt. Ist der Speicherplatz voll?"),_k("Nebenaufträge",func():auf("neben")),_k("Spielstand und Funde",func():auf("statistik")),_k("Einstellungen",func():auf("einstellungen")),_k("Steuerung",func():auf("steuerung")),_k("Zum Hauptmenü",func():auf("ende_frage")),_k("Spiel beenden",func():auf("aus_frage"))])
		"ende_frage","aus_frage":
			titel="Wirklich verlassen?";text_="Gespeichert wird automatisch nach jedem Auftrag und beim Schlafen im Bootshaus.";var aus:=s=="aus_frage";liste=[_k("Nein, zurück",zurueck),_k("Speichern und verlassen",func():
				if not Spiel.auftraege.aktiv and not Spiel.speichern(false):unten="Speichern hat nicht geklappt. Ist der Speicherplatz voll?";return
				_verlassen(aus)),_k("Verlassen ohne Speichern",func():_verlassen(aus))]
		"einstellungen":
			titel="Einstellungen";liste=[_w("Schwierigkeit","schwer",[0,1,2],["Leicht","Normal","Schwer"],"Leicht: halber Schaden, und Wachen werden langsamer aufmerksam. Jederzeit änderbar."),
				_w("Große Untertitel","untertitel_gross",[true,false],["An","Aus"]),_k("Grafik und Bild",func():auf("e_bild")),_k("Ton",func():auf("e_ton")),_k("Kamera und Controller",func():auf("e_bedienung")),_k("Zurück",zurueck)]
		"e_bild":
			titel="Grafik und Bild";liste=[_w("Grafik","stufe",[0,1,2,3],Einstellungen.STUFEN,"Niedrig: kühler und flüssiger. Hoch: mehr Schatten, Spiegelungen, Passanten. Sehr hoch: schärfer, weitere Sicht, vollere Stadt, wärmeres Gerät."),
				_w("Ziel-Bildrate","ziel_fps",[30,60,0],["30 FPS","60 FPS","unbegrenzt"],"30 FPS hält das MacBook kühler und ist am Fernseher ruhig und gleichmäßig."),
				_w("Automatische Auflösung","auto_skala",[true,false],["An","Aus"],"Senkt die 3D-Auflösung kurz, wenn es viel zu tun gibt. Schrift und Karte bleiben scharf."),
				_w("Tiefenunschärfe in Gesprächen","unschaerfe",[true,false],["An","Aus"],"Macht den Hintergrund weich wie im Film. Ab Grafikstufe „Mittel“."),_w("Kantenglättung","glaettung",[0,1,2,3],["Aus","FXAA","SMAA","MSAA 2×"]),_w("FPS anzeigen","fps_anzeige",[true,false],["An","Aus"]),
				_w("Vollbild","vollbild",[true,false],["An","Aus"]),_w("Bildsynchronisation","vsync",[true,false],["An","Aus"]),
				_w("Sparsamer Renderer","mobil",[false,true],["Aus","An"],"Für mehr Tempo mit etwas weniger Effekten. Wirkt nach einem Neustart des Spiels."),_k("Zurück",zurueck)]
			if OS.get_name()=="macOS" or OS.has_environment("ALLE_ZEILEN"):liste.insert(8,_w("Grafiktreiber","vulkan",[false,true],["Metal","Vulkan"],"Vulkan nur wählen, falls das Bild fehlerhaft ist. Wirkt nach einem Neustart des Spiels."))
			var sn:=DisplayServer.get_screen_count() if not OS.has_environment("ALLE_ZEILEN") else 2
			if sn>1:
				var we:=[-1];var na:=["Automatisch"];for i in sn:var gr:=DisplayServer.screen_get_size(i);we.append(i);na.append("%d  (%d × %d)"%[i+1,gr.x,gr.y])
				liste.insert(5,_w("Bildschirm","schirm",we,na,"Welcher Bildschirm das Spiel zeigt, zum Beispiel der Fernseher."))
		"e_ton":titel="Ton";liste=[_w("Gesamtlautstärke","laut",_p(),_pn()),_w("Musik","musik",_p(),_pn()),_w("Geräusche","effekte",_p(),_pn()),_w("Stimmen","stimmen",_p(),_pn()),_w("Sprechlaute","gemurmel",[true,false],["An","Aus"],"Silben ohne echte Worte, passend zum Untertitel, wenn jemand spricht."),_k("Zurück",zurueck)]
		"e_bedienung":
			titel="Kamera und Controller";liste=[_w("Kamera-Tempo (Controller)","kamera_tempo",[.5,.65,.8,1.0,1.2,1.45,1.7,2.0],["1","2","3","4","5","6","7","8"]),_w("Kamera-Tempo (Maus)","maus_tempo",[.4,.6,.8,1.0,1.3,1.6,2.0,2.6],["1","2","3","4","5","6","7","8"]),
				_w("Kamera hoch/runter umkehren","invertiert",[false,true],["Aus","An"]),_w("Kamerawackeln","wackeln",[0.0,.5,1.0],["Aus","Schwach","Voll"],"Wie stark das Bild bei Treffern und Stößen wackelt."),_w("Vibration","vibration",[true,false],["An","Aus"]),_w("Zielhilfe","hilfe_zielen",[true,false],["An","Aus"],"Beim Anlegen schwenkt die Kamera zum nächsten Gegner. Nur mit Controller."),_w("Am Ziel haften","haften",[true,false],["An","Aus"],"Nach dem ersten Treffer folgt das Fadenkreuz weich dem Gegner. Ein kräftiger Schwenk löst es."),
				_w("Knöpfe tauschen (A/B und X/Y)","knopf_tausch",[false,true],["Aus","An"],"Falls auf deinem Controller Bestätigen und Zurück vertauscht sind."),_k("Zurück",zurueck)]
		"steuerung":titel="Steuerung";liste=[_k("Zurück",zurueck)]
		"quellen":titel="Mitwirkende und Quellen";text_=FileAccess.get_file_as_string("res://daten/quellen.txt")+Engine.get_license_text()+"\nDie Engine enthält weitere freie Bibliotheken, darunter FreeType: Portions of this software are copyright © The FreeType Project (www.freetype.org). All rights reserved. Eine vollständige Liste liegt der App als LIZENZEN.txt bei.";_umbruch_von="";liste=[_k("Zurück",zurueck)]
		"statistik":
			titel="Spielstand";var s2:=Spiel.stand;var z:=int(s2.zeit);text_="Aufträge abgeschlossen: %d von 8\nFlaschenpost gefunden: %d von 12\nAussichtspunkte entdeckt: %d von %d\nGeld: %d Taler\nTag %d in Haversund\nSpielzeit: %d Std. %d Min."%[mini(int(s2.auftrag),8),(s2.flaschen as Array).size(),(s2.orte as Array).size(),Geheimnisse.AUSSICHT.size(),Spiel.spieler.geld,Zeit.tag,z/3600,(z/60)%60];liste=[_k("Zurück",zurueck)]
		"rucksack":
			var sp:=Spiel.spieler;titel="Rucksack";text_="Leben: %d von %d\nGeld: %d Taler"%[ceili(sp.leben),int(sp.leben_max),sp.geld];liste=[]
			for id:String in sp.besitz:
				var n:String=Mensch.WAFFEN[id].name;if id=="pistole":n+="  %d / %d Schuss"%[sp.magazin,sp.munition]
				liste.append(_k(n+("  (in der Hand)" if sp.waffe==id else ""),_nimm_waffe.bind(id),"In die Hand nehmen." if sp.waffe!=id else ""))
			for id:String in Rucksack.DINGE:if sp.rucksack.zahl(id)>0:liste.append(_k("%s ×%d"%[Rucksack.DINGE[id].name,sp.rucksack.zahl(id)],_benutze.bind(id),Rucksack.DINGE[id].info))
			liste.append(_k("Zurück",zurueck))
		"neben":titel="Nebenaufträge";text_=Spiel.neben.uebersicht();_umbruch_von="";liste=[_k("Zurück",zurueck)]
		"figur":titel="Wer kehrt nach Haversund zurück?";text_="";liste=[{"t":"Figur","figur":true},_k("So beginnen",func():gewaehlt.emit("figur"))]
		"messung":titel="Leistungstest: Ergebnis";liste=[_k("Zurück",func():gewaehlt.emit("messung_zu"))]
func _rucksack_neu()->void:var i:=wahl;_seite("rucksack");wahl=mini(i,liste.size()-1);_auf=1.0
func _nimm_waffe(id:String)->void:
	if not Spiel.spieler.z in [Spieler.Z.FREI,Spieler.Z.LUFT,Spieler.Z.DECKUNG]:unten="Dafür brauchst du freie Hände.";return
	Spiel.spieler.waffe_nehmen(id);_rucksack_neu()
func _benutze(id:String)->void:
	var s:=Spiel.spieler
	if s.leben>=s.leben_max:unten="Dir geht es gut. Heb es dir auf."
	elif s.benutze(id):_rucksack_neu()
	else:unten="Das geht gerade nicht."
func _p()->Array:return [0.0,.1,.2,.3,.4,.5,.6,.7,.8,.9,1.0]
func _pn()->Array:return ["Aus","10 %","20 %","30 %","40 %","50 %","60 %","70 %","80 %","90 %","100 %"]
func _verlassen(aus:bool)->void:
	if aus:get_tree().quit()
	else:get_tree().paused=false;Spiel.normales_tempo();gewaehlt.emit("haupt")
func _index(e:Dictionary)->int:
	var v=Einstellungen.get(e.feld);var b:=0;var bd:=1e9
	for i in e.werte.size():
		if typeof(e.werte[i])==TYPE_BOOL:
			if e.werte[i]==v:return i
		else:var d:=absf(float(e.werte[i])-float(v));if d<bd:bd=d;b=i
	return b
func _aendere(r:int)->void:
	var e:Dictionary=liste[wahl]
	if e.has("figur"):Ton.spiele("m_wahl",-10.0);gewaehlt.emit("figur_l" if r<0 else "figur_r");return
	if not e.has("feld"):return
	var i:=wrapi(_index(e)+r,0,e.werte.size());Einstellungen.setze(e.feld,e.werte[i]);Ton.spiele("m_wahl",-10.0)
	if e.feld in ["mobil","vulkan"]:unten="Der Renderer wechselt beim nächsten Start des Spiels."
func _bewege(r:int)->void:
	if liste.is_empty():return
	wahl=wrapi(wahl+r,0,liste.size());Ton.spiele("m_wahl",-10.0);unten=""
func _ok()->void:
	if liste.is_empty():return
	var e:Dictionary=liste[wahl]
	if e.has("f"):Ton.spiele("m_ok",-8.0);(e.f as Callable).call()
	else:_aendere(1)
func _input(ev:InputEvent)->void:
	if not offen:return
	if karte_an:
		if ev.is_action_pressed("ui_cancel") or ev.is_action_pressed("karte") or ev.is_action_pressed("pause") or (ev is InputEventMouseButton and ev.button_index==MOUSE_BUTTON_RIGHT and ev.pressed):zurueck();get_viewport().set_input_as_handled();return
		if ev is InputEventMouseMotion and ev.button_mask&1:_kp-=ev.relative/_kart_px()
		if ev is InputEventMouseButton and ev.pressed:
			if ev.button_index==MOUSE_BUTTON_WHEEL_UP:_kz=minf(_kz*1.15,6.0)
			elif ev.button_index==MOUSE_BUTTON_WHEEL_DOWN:_kz=maxf(_kz/1.15,1.0)
		return
	if ev is InputEventMouseMotion:
		for i in _rects.size():if _rects[i].has_point(ev.position) and i!=wahl:wahl=i;Ton.spiele("m_wahl",-14.0)
	elif ev is InputEventMouseButton and ev.pressed:
		if ev.button_index==MOUSE_BUTTON_LEFT:
			for i in _rects.size():
				if _rects[i].has_point(ev.position):
					wahl=i;var e:Dictionary=liste[i];if e.has("feld") or e.has("figur"):_aendere(-1 if ev.position.x<_rects[i].position.x+_rects[i].size.x*.66 and ev.position.x>_rects[i].position.x+_rects[i].size.x*.5 else 1)
					else:_ok()
					break
		elif ev.button_index==MOUSE_BUTTON_WHEEL_DOWN:scroll+=60.0
		elif ev.button_index==MOUSE_BUTTON_WHEEL_UP:scroll=maxf(0.0,scroll-60.0)
		elif ev.button_index==MOUSE_BUTTON_RIGHT:zurueck()
		get_viewport().set_input_as_handled()
	elif ev.is_action_pressed("ui_accept"):_ok();get_viewport().set_input_as_handled()
	elif ev.is_action_pressed("ui_cancel") or (ev.is_action_pressed("pause") and seite=="pause") or (ev.is_action_pressed("inventar") and seite=="rucksack"):zurueck();get_viewport().set_input_as_handled()
func _process(dt:float)->void:
	_t+=dt;_auf=minf(1.0,_auf+dt*5.0)
	if offen:
		var v:=Input.get_vector("ui_left","ui_right","ui_up","ui_down",.4)
		if v.length()<.4:v=Input.get_vector("links","rechts","vor","zurueck",.4)
		if karte_an:
			var b:=Input.get_vector("links","rechts","vor","zurueck",.2);_kp+=b*dt*.55/_kz;_kz=clampf(_kz*(1.0+(Input.get_action_strength("blick_o")-Input.get_action_strength("blick_u"))*dt*1.6+(Input.get_action_strength("schiessen")-Input.get_action_strength("zielen"))*dt*(1.4 if Eingabe.controller else 0.0)),1.0,6.0);_kp=_kp.clamp(Vector2.ZERO,Vector2.ONE)
		else:
			var r:=0;if v.y<-.5:r=1
			elif v.y>.5:r=2
			elif v.x<-.5:r=3
			elif v.x>.5:r=4
			if r!=_ri:_ri=r;_halt=.38;_nav(r)
			elif r!=0:
				_halt-=dt;if _halt<=0.0:_halt=.10;_nav(r)
			if text_!="" and seite=="quellen":scroll=maxf(0.0,scroll+(Input.get_action_strength("blick_u")-Input.get_action_strength("blick_o"))*dt*900.0)
	bild.queue_redraw()
func _nav(r:int)->void:
	match r:
		1:
			if seite=="quellen":scroll=maxf(0.0,scroll-90.0)
			else:_bewege(-1)
		2:
			if seite=="quellen":scroll+=90.0
			else:_bewege(1)
		3:_aendere(-1)
		4:_aendere(1)
func _kart_px()->float:return bild.size.y*.92*_kz
func _malen()->void:
	_rects.clear();var g:=bild.size
	if _lad>=0.0:_laden_malen(g);return
	if not offen:return
	if karte_an:_karte_malen(g);return
	var breit:=760.0 if seite in ["einstellungen","e_bild","e_ton","e_bedienung","quellen","steuerung","messung","neben"] else 560.0
	if hauptmenue and seite in ["haupt"]:
		for i in 24:bild.draw_rect(Rect2(i*36.0,0,36,g.y),Color(.02,.035,.045,.74*(1.0-i/24.0)))
		h.bild=h.bild;var f:=h.f_titel;bild.draw_string(f,Vector2(113,263),"Haversund",HORIZONTAL_ALIGNMENT_LEFT,-1,132,Color(0,0,0,.45));bild.draw_string(f,Vector2(110,258),"Haversund",HORIZONTAL_ALIGNMENT_LEFT,-1,132,Hud.HELL);bild.draw_string(h.f_text,Vector2(118,312),"Eine Hafenstadt. Ein erloschener Leuchtturm. Acht Nächte.",HORIZONTAL_ALIGNMENT_LEFT,-1,29,Hud.GOLD);_liste_malen(Vector2(110,430),560.0,58.0);_fuss(g);return
	if seite=="figur":
		for i in 14:bild.draw_rect(Rect2(0,g.y-i*26.0-26,g.x,26),Color(.02,.035,.045,.80*(1.0-i/14.0)))
		var t:=titel;bild.draw_string(h.f_titel,Vector2((g.x-h.f_titel.get_string_size(t,0,-1,62).x)*.5,120),t,HORIZONTAL_ALIGNMENT_LEFT,-1,62,Hud.HELL);_liste_malen(Vector2(g.x*.5-280,g.y-260),560.0,62.0);_fuss(g);return
	bild.draw_rect(Rect2(0,0,g.x,g.y),Color(.02,.035,.045,.50))
	var y:=110.0;bild.draw_rect(Rect2(80,0,breit+100,g.y),Color(.035,.055,.07,.86));bild.draw_rect(Rect2(80,0,5,g.y),Hud.SIGNAL)
	bild.draw_string(h.f_titel,Vector2(130,y+40),titel,HORIZONTAL_ALIGNMENT_LEFT,-1,int(minf(64.0,64.0*(breit-10.0)/maxf(h.f_titel.get_string_size(titel,0,-1,64).x,1.0))),Hud.HELL);y+=110
	if seite=="steuerung":y=_steuerung_malen(y)
	elif seite=="messung":y=_messung_malen(y)
	elif text_!="":
		var gr:=26 if not seite in ["quellen","neben"] else 22;var z:=y+20-(scroll if seite=="quellen" else 0.0);var ende:=g.y-210.0 if seite=="quellen" else 1e9
		if _umbruch_von!=text_:
			_umbruch_von=text_;_umbruch=[]
			for ab in text_.split("\n"):_umbruch.append_array(h.umbruch(h.f_text,ab.strip_edges(),gr,breit-20) if ab.strip_edges()!="" else PackedStringArray([""]))
		for l in _umbruch:
			if z>y and z<ende:bild.draw_string(h.f_text,Vector2(130,z),l,HORIZONTAL_ALIGNMENT_LEFT,-1,gr,Color(Hud.HELL,.88) if l!=l.to_upper() or l.length()<4 or l.length()>34 else Hud.GOLD)
			z+=gr*1.42
		if seite=="quellen":scroll=minf(scroll,maxf(0.0,z+scroll-ende-0.0+40.0));y=g.y-170.0
		else:y=z+20
	var zh:=minf(56.0,(g.y-y-170.0)/maxi(liste.size(),1));_liste_malen(Vector2(130,y),breit,zh);_fuss(g)
func _liste_malen(p:Vector2,b:float,zh:float)->void:
	for i in liste.size():
		var e:Dictionary=liste[i];var r:=Rect2(p.x-22,p.y+i*zh,b+22,zh-6);_rects.append(r);var an:=i==wahl;var gr:=int(minf(34.0,zh*.62))
		if an:var s:=StyleBoxFlat.new();s.bg_color=Color(Hud.SIGNAL,.20);s.set_corner_radius_all(8);bild.draw_style_box(s,r);bild.draw_rect(Rect2(r.position+Vector2(0,6),Vector2(4,r.size.y-12)),Hud.SIGNAL)
		var c:=Hud.HELL if an else Color(Hud.HELL,.72);var by:=r.position.y+r.size.y*.5+gr*.35;var name_:String=e.t
		if e.has("figur"):name_="Figur "+str(int(e.get("nr",0))+1)+" von 4"
		bild.draw_string(h.f_fett if an else h.f_text,Vector2(p.x,by),name_,HORIZONTAL_ALIGNMENT_LEFT,-1,gr,c)
		if e.has("feld") or e.has("figur"):
			var w:String=e.namen[_index(e)] if e.has("feld") else "";var bw:=h.f_text.get_string_size(w,0,-1,gr).x;var re:=r.end.x-26;bild.draw_string(h.f_text,Vector2(re-22-bw,by),w,HORIZONTAL_ALIGNMENT_LEFT,-1,gr,Hud.GOLD if an else Color(Hud.HELL,.72))
			if an:
				for q in [[re-6,1.0],[re-38-bw,-1.0]]:var m:=Vector2(q[0],r.position.y+r.size.y*.5);bild.draw_colored_polygon(PackedVector2Array([m+Vector2(7*q[1],0),m+Vector2(-4*q[1],-7),m+Vector2(-4*q[1],7)]),Hud.GOLD)
func _fuss(g:Vector2)->void:
	var t:="[%s] Auswählen   [%s] Zurück"%[Eingabe.taste("weiter") if Eingabe.controller else "Enter",Eingabe.taste("abbruch")];if seite=="quellen":t="[%s] Blättern   [%s] Zurück"%["R-Stick" if Eingabe.controller else "Mausrad",Eingabe.taste("abbruch")]
	var b:=h.bild;h.bild=bild;h.tastentext(Vector2(130 if not seite in ["figur"] else g.x*.5-250,g.y-44),t,24,Color(Hud.HELL,.8))
	var i:=unten;if i=="" and not liste.is_empty():i=liste[wahl].get("info","")
	if i!="":var y:=g.y-92.0;var z:=h.umbruch(h.f_text,i,23,760.0);for k in range(z.size()-1,-1,-1):h._s(h.f_text,Vector2(130,y),z[k],23,Hud.GOLD);y-=30
	h.bild=b
func _steuerung_malen(y:float)->float:
	var b:=h.bild;h.bild=bild;var l:=[["bewegen","Laufen"],["blick","Kamera"],["rennen","Rennen"],["springen","Springen, klettern"],["aktion","Reden, nehmen, öffnen, einsteigen"],["ducken","Schleichen"],["schlagen","Zuschlagen (im letzten Moment: Konter)"],["rolle","Ausweichrolle"],["deckung","In Deckung gehen"],["zielen","Pistole anlegen"],["schiessen","Schießen"],["laden","Nachladen"],["waffe","Waffe wechseln"],["kaffee","Stärkung aus dem Rucksack (heilt)"],["inventar","Rucksack öffnen"],["licht","Taschenlampe / Scheinwerfer"],["gas","Auto: Gas"],["bremse","Auto: Bremse, rückwärts"],["handbremse","Auto: Handbremse"],["hupe","Auto: Hupe"],["auto_zielen","Auto: mit der Pistole zielen"],["auto_schuss","Auto: schießen"],["rennen","Fahrrad: schneller treten"],["springen","Fahrrad: bremsen"],["laden","Auto: auf die Straße setzen, wenn es feststeckt"],["karte","Karte"],["pause","Pause"]];var zh:=minf(36.0,(bild.size.y-y-210)/l.size())
	for e in l:h.tastentext(Vector2(130,y+22),"["+Eingabe.taste(e[0])+"]",22,Hud.HELL);bild.draw_string(h.f_text,Vector2(400,y+22),e[1],HORIZONTAL_ALIGNMENT_LEFT,-1,24,Color(Hud.HELL,.9));y+=zh
	h.bild=b;return y+16
func _messung_malen(y:float)->float:
	for z in mess.get("zeilen",[]):bild.draw_string(h.f_text,Vector2(130,y+24),z[0],HORIZONTAL_ALIGNMENT_LEFT,-1,27,Color(Hud.HELL,.85));bild.draw_string(h.f_fett,Vector2(560,y+24),z[1],HORIZONTAL_ALIGNMENT_LEFT,-1,27,Hud.GOLD);y+=42
	var w:PackedFloat32Array=mess.get("kurve",PackedFloat32Array())
	if w.size()>2:
		var r:=Rect2(130,y+20,680,170);bild.draw_rect(r,Color(0,0,0,.35));for f:float in [30.0,60.0]:var yy:=r.end.y-r.size.y*f/75.0;bild.draw_line(Vector2(r.position.x,yy),Vector2(r.end.x,yy),Color(Hud.HELL,.25),1.5);bild.draw_string(h.f_schmal,Vector2(r.end.x+8,yy+7),str(int(f)),HORIZONTAL_ALIGNMENT_LEFT,-1,20,Color(Hud.HELL,.7))
		var p:PackedVector2Array=[];for i in w.size():p.append(Vector2(r.position.x+r.size.x*i/(w.size()-1.0),r.end.y-r.size.y*clampf(w[i]/75.0,0,1)))
		bild.draw_polyline(p,Hud.SIGNAL,2.5,true);y+=210
	for z in h.umbruch(h.f_text,mess.get("text",""),23,700):bild.draw_string(h.f_text,Vector2(130,y+34),z,HORIZONTAL_ALIGNMENT_LEFT,-1,23,Color(Hud.HELL,.8));y+=31
	return y+40
func _karte_malen(g:Vector2)->void:
	bild.draw_rect(Rect2(0,0,g.x,g.y),Color(.10,.17,.20,1));var px:=_kart_px();var o:=g*.5-_kp*px;bild.draw_texture_rect(_karte,Rect2(o,Vector2(px,px)),false);if Zeit.ist_nacht():bild.draw_rect(Rect2(0,0,g.x,g.y),Color(.05,.08,.18,.30))
	var zu:=func(p:Vector3)->Vector2:return o+Vector2((p.x+512.0)/1024.0,(p.z+512.0)/1024.0)*px
	var b:=h.bild;h.bild=bild
	if _kz>1.35:
		var da:={}
		for s in Spiel.welt.daten.strassen:
			if da.has(s.name) and _kz<3.2:continue
			var l:Array=s.p;var i:=int(l.size()/2.0);var a:=Vector3(l[i-1][0],0,l[i-1][1]);var c:=Vector3(l[i][0],0,l[i][1]);var p:Vector2=(zu.call(a)+zu.call(c))*.5;var w:=(zu.call(c) as Vector2).angle_to_point(zu.call(a));if absf(w)>PI*.5:w=wrapf(w+PI,-PI,PI)
			da[s.name]=true;bild.draw_set_transform(p,w);var gr:=int(clampf(9.0*_kz,14,24));bild.draw_string(h.f_fett,Vector2(-h.f_fett.get_string_size(s.name,0,-1,gr).x*.5,gr*.34),s.name,HORIZONTAL_ALIGNMENT_LEFT,-1,gr,Color(.24,.20,.16,.9));bild.draw_set_transform(Vector2.ZERO)
	var orte:=[["cafe","Kaffeerösterei Lönn"],["schiff","Schiffsbedarf"],["anker","Trockener Anker"],["bote","Haversunder Bote"],["museum","Museum"],["wache","Stadtwache"],["kontor","Kontor Rolvering"],["kirche","St. Nikolai"],["boot","Bootshaus"],["leuchtturm","Leuchtturm"],["fischhalle","Fischhalle"],["halle7","Halle 7"],["wasserturm","Wasserturm"],["pier","Seebrücke"],["huette","Funkhütte"]]
	var belegt:Array[Rect2]=[]
	for e in orte:
		if e[0]!="huette" or "huette" in Spiel.stand.orte:var q:Vector2=zu.call(Spiel.marke(e[0]));belegt.append(Rect2(q-Vector2(8,8),Vector2(16,16)))
	for e in orte:
		if e[0]=="huette" and not "huette" in Spiel.stand.orte:continue
		var p:Vector2=zu.call(Spiel.marke(e[0]));bild.draw_circle(p,9,Color(.04,.06,.075,.95));bild.draw_circle(p,6,Hud.HELL)
		if _kz<=1.5:continue
		# Namen so setzen, dass sie sich nicht ueberdecken: rechts, links, darunter, darueber
		var f:Font=h.f_fett;var br:=f.get_string_size(e[1],0,-1,20).x;var best:=Vector2.INF
		for v:Vector2 in [Vector2(14,7),Vector2(-br-14,7),Vector2(-br*.5,30),Vector2(-br*.5,-15),Vector2(14,27),Vector2(-br-14,27),Vector2(14,-13),Vector2(-br-14,-13)]:
			var r:=Rect2(p+v+Vector2(-2,-17),Vector2(br+4,22));if belegt.any(func(x:Rect2)->bool:return x.intersects(r)):continue
			best=p+v;belegt.append(r);break
		if best!=Vector2.INF:bild.draw_string_outline(f,best,e[1],HORIZONTAL_ALIGNMENT_LEFT,-1,20,7,Color(.95,.91,.82,.92));bild.draw_string(f,best,e[1],HORIZONTAL_ALIGNMENT_LEFT,-1,20,Color(.13,.10,.085))
	for x in Spiel.geheim.kartenpunkte() if Spiel.geheim else []:bild.draw_circle(zu.call(x[0]),6,x[1])
	for z in Spiel.hud.neben+Spiel.hud.ziele:
		var p3:=Spiel.hud._zp(z);if p3==Vector3.INF:continue
		var p:Vector2=zu.call(p3);if z.has("r"):bild.draw_circle(p,maxf(float(z.r)*px/1024.0,8),Color(z.get("farbe",Hud.GOLD),.25))
		bild.draw_circle(p,13+1.5*sin(_t*4.0),Color(.04,.06,.075,.95));bild.draw_circle(p,9,z.get("farbe",Hud.GOLD));if z.has("text"):h._s(h.f_fett,p+Vector2(18,8),z.text,24,Hud.GOLD)
	var s:=Spiel.spieler;var m:Vector2=zu.call(s.global_position);var w:=-(s.rotation.y if s.auto==null else s.auto.rotation.y);var pf:PackedVector2Array=[];for v in [Vector2(0,-20),Vector2(13,15),Vector2(0,7),Vector2(-13,15)]:pf.append(m+v.rotated(w))
	bild.draw_circle(m,24,Color(Hud.SIGNAL,.25+.1*sin(_t*3.0)));bild.draw_colored_polygon(pf,Hud.SIGNAL)
	bild.draw_rect(Rect2(0,0,g.x,86),Color(.035,.055,.07,.82));bild.draw_string(h.f_titel,Vector2(64,60),"Haversund",HORIZONTAL_ALIGNMENT_LEFT,-1,46,Hud.HELL);h.tastentext(Vector2(420,56),"[%s] Verschieben   [%s] Zoom   [%s] Schließen"%[("L-Stick" if Eingabe.controller else "Maus ziehen"),("R-Stick" if Eingabe.controller else "Mausrad"),Eingabe.taste("abbruch")],24,Color(Hud.HELL,.85));if Spiel.hud.auftrag_text!="":h._s(h.f_fett,Vector2(64,g.y-40),Eingabe.text(Spiel.hud.auftrag_text),28,Hud.GOLD)
	h.bild=b
func _laden_malen(g:Vector2)->void:
	bild.draw_rect(Rect2(0,0,g.x,g.y),Color(.055,.07,.09))
	if ladebild:var s:=ladebild.get_size();var k:=maxf(g.x/s.x,g.y/s.y)*(1.0+.02*_lad);bild.draw_texture_rect(ladebild,Rect2((g-s*k)*.5,s*k),false,Color(.8,.8,.8))
	for i in 12:bild.draw_rect(Rect2(0,g.y-(i+1)*24.0,g.x,24),Color(.02,.03,.04,.8*(1.0-i/12.0)))
	var f:Font=load("res://schrift/PlayfairDisplaySC-Bold.ttf");bild.draw_string(f,Vector2(80,g.y-96),"Haversund",HORIZONTAL_ALIGNMENT_LEFT,-1,72,Hud.HELL);bild.draw_rect(Rect2(82,g.y-66,460,6),Color(1,1,1,.18));bild.draw_rect(Rect2(82,g.y-66,460*clampf(_lad,0,1),6),Hud.SIGNAL)
	if Einstellungen.erster_start and h:bild.draw_string(h.f_text,Vector2(82,g.y-28),"Beim ersten Start richtet das Spiel die Grafik ein. Das kann ein paar Minuten dauern.",HORIZONTAL_ALIGNMENT_LEFT,-1,24,Color(Hud.HELL,.8))
