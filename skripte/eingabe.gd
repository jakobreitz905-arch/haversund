extends Node
## Steuerung: Controller (Switch Pro und andere), Tastatur und Maus. Kennt das zuletzt benutzte Geraet und die passenden Tastennamen.
signal geraet_neu
const TOT:=.18
## Name: [Tasten, Maustasten, Controllerknoepfe, Achsen [Achse, Richtung]]
const BELEGUNG:={
	"vor":[[KEY_W,KEY_UP],[],[],[[JOY_AXIS_LEFT_Y,-1.0]]],"zurueck":[[KEY_S,KEY_DOWN],[],[],[[JOY_AXIS_LEFT_Y,1.0]]],"links":[[KEY_A,KEY_LEFT],[],[],[[JOY_AXIS_LEFT_X,-1.0]]],"rechts":[[KEY_D,KEY_RIGHT],[],[],[[JOY_AXIS_LEFT_X,1.0]]],
	"blick_l":[[],[],[],[[JOY_AXIS_RIGHT_X,-1.0]]],"blick_r":[[],[],[],[[JOY_AXIS_RIGHT_X,1.0]]],"blick_o":[[],[],[],[[JOY_AXIS_RIGHT_Y,-1.0]]],"blick_u":[[],[],[],[[JOY_AXIS_RIGHT_Y,1.0]]],
	"springen":[[KEY_SPACE],[],[JOY_BUTTON_A],[]],"aktion":[[KEY_E],[],[JOY_BUTTON_B],[]],"schlagen":[[KEY_F],[],[JOY_BUTTON_X],[]],"deckung":[[KEY_Q],[],[JOY_BUTTON_Y],[]],
	"zielen":[[],[MOUSE_BUTTON_RIGHT],[],[[JOY_AXIS_TRIGGER_LEFT,1.0]]],"schiessen":[[],[MOUSE_BUTTON_LEFT],[],[[JOY_AXIS_TRIGGER_RIGHT,1.0]]],
	"rennen":[[KEY_SHIFT],[],[JOY_BUTTON_LEFT_STICK],[]],"ducken":[[KEY_C,KEY_CTRL],[],[JOY_BUTTON_LEFT_SHOULDER],[]],"rolle":[[KEY_ALT,KEY_X],[],[JOY_BUTTON_RIGHT_SHOULDER],[]],"mitte":[[KEY_V],[MOUSE_BUTTON_MIDDLE],[JOY_BUTTON_RIGHT_STICK],[]],
	"laden":[[KEY_R],[],[JOY_BUTTON_DPAD_LEFT],[]],"waffe":[[KEY_TAB],[MOUSE_BUTTON_WHEEL_DOWN,MOUSE_BUTTON_WHEEL_UP],[JOY_BUTTON_DPAD_RIGHT],[]],"waffe1":[[KEY_1],[],[],[]],"waffe2":[[KEY_2],[],[],[]],"waffe3":[[KEY_3],[],[],[]],
	"kaffee":[[KEY_H],[],[JOY_BUTTON_DPAD_UP],[]],"licht":[[KEY_L],[],[JOY_BUTTON_DPAD_DOWN],[]],
	"gas":[[KEY_W,KEY_UP],[],[],[[JOY_AXIS_TRIGGER_RIGHT,1.0]]],"bremse":[[KEY_S,KEY_DOWN],[],[],[[JOY_AXIS_TRIGGER_LEFT,1.0]]],"handbremse":[[KEY_SPACE],[],[JOY_BUTTON_RIGHT_SHOULDER,JOY_BUTTON_A],[]],"hupe":[[KEY_G],[],[JOY_BUTTON_LEFT_STICK],[]],
	"karte":[[KEY_M],[],[JOY_BUTTON_BACK],[]],"inventar":[[KEY_I],[],[],[]],"pause":[[KEY_ESCAPE],[],[JOY_BUTTON_START],[]],
	"weiter":[[KEY_ENTER,KEY_SPACE,KEY_E],[MOUSE_BUTTON_LEFT],[JOY_BUTTON_B],[]],"abbruch":[[KEY_ESCAPE,KEY_BACKSPACE],[MOUSE_BUTTON_RIGHT],[JOY_BUTTON_A],[]]}
const NAMEN_TASTE:={"springen":"Leertaste","aktion":"E","schlagen":"F","deckung":"Q","zielen":"Rechte Maus","schiessen":"Linke Maus","rennen":"Umschalt","ducken":"C","rolle":"X","mitte":"V","laden":"R","waffe":"Tab","kaffee":"H","licht":"L","gas":"W","bremse":"S","handbremse":"Leertaste","hupe":"G","karte":"M","auto_zielen":"Rechte Maus","auto_schuss":"Linke Maus","inventar":"I","pause":"Esc","weiter":"E","abbruch":"Esc","bewegen":"W A S D","blick":"Maus"}
const NAMEN_SWITCH:={"springen":"B","aktion":"A","schlagen":"Y","deckung":"X","zielen":"ZL","schiessen":"ZR","rennen":"L-Stick drücken","ducken":"L","rolle":"R","mitte":"R-Stick drücken","laden":"◀","waffe":"▶","kaffee":"▲","licht":"▼","gas":"ZR","bremse":"ZL","handbremse":"R","hupe":"L-Stick drücken","karte":"–","auto_zielen":"L halten","auto_schuss":"Y","inventar":"Pause-Menü","pause":"+","weiter":"A","abbruch":"B","bewegen":"L-Stick","blick":"R-Stick"}
const NAMEN_XBOX:={"springen":"A","aktion":"B","schlagen":"X","deckung":"Y","zielen":"LT","schiessen":"RT","rennen":"L-Stick drücken","ducken":"LB","rolle":"RB","mitte":"R-Stick drücken","laden":"◀","waffe":"▶","kaffee":"▲","licht":"▼","gas":"RT","bremse":"LT","handbremse":"RB","hupe":"L-Stick drücken","karte":"Ansicht","auto_zielen":"LB halten","auto_schuss":"X","inventar":"Pause-Menü","pause":"Menü","weiter":"B","abbruch":"A","bewegen":"L-Stick","blick":"R-Stick"}
const NAMEN_PS:={"springen":"✕","aktion":"○","schlagen":"□","deckung":"△","zielen":"L2","schiessen":"R2","rennen":"L3","ducken":"L1","rolle":"R1","mitte":"R3","laden":"◀","waffe":"▶","kaffee":"▲","licht":"▼","gas":"R2","bremse":"L2","handbremse":"R1","hupe":"L3","karte":"Create","auto_zielen":"L1 halten","auto_schuss":"□","inventar":"Pause-Menü","pause":"Options","weiter":"○","abbruch":"✕","bewegen":"L-Stick","blick":"R-Stick"}
var controller:=false
var art:="switch"
var geraet:=0
var maus:=Vector2.ZERO
var gesperrt:=false:       # im Dialog oder Menue
	set(v):
		if gesperrt and not v:still()
		gesperrt=v
var _stumm:=0
## Der Knopf, der ein Gespraech oder Menue schliesst, soll nicht gleich die naechste Aktion ausloesen
func still()->void:_stumm=Engine.get_physics_frames()+3
func _ready()->void:
	process_mode=Node.PROCESS_MODE_ALWAYS
	for n in BELEGUNG:
		if not InputMap.has_action(n):InputMap.add_action(n,TOT if BELEGUNG[n][3].size()>0 else .5)
		for k in BELEGUNG[n][0]:var e:=InputEventKey.new();e.physical_keycode=k;InputMap.action_add_event(n,e)
		for k in BELEGUNG[n][1]:var e:=InputEventMouseButton.new();e.button_index=k;InputMap.action_add_event(n,e)
		for k in BELEGUNG[n][2]:var e:=InputEventJoypadButton.new();e.button_index=k;e.device=-1;InputMap.action_add_event(n,e)
		for k in BELEGUNG[n][3]:var e:=InputEventJoypadMotion.new();e.axis=k[0];e.axis_value=k[1];e.device=-1;InputMap.action_add_event(n,e)
	# Menue: Steuerkreuz und linker Stick waehlen aus, rechter Knopf bestaetigt (wie auf der Switch ueblich)
	for x in [["ui_accept",JOY_BUTTON_B],["ui_cancel",JOY_BUTTON_A]]:
		for e in InputMap.action_get_events(x[0]):if e is InputEventJoypadButton:InputMap.action_erase_event(x[0],e)
		var b:=InputEventJoypadButton.new();b.button_index=x[1];b.device=-1;InputMap.action_add_event(x[0],b)
	Input.joy_connection_changed.connect(_verbunden)
	if Input.get_connected_joypads().size()>0:_verbunden(Input.get_connected_joypads()[0],true)
var _tausch:=false
## Vertauscht A/B und X/Y, falls das System den Controller anders meldet als erwartet
func tauschen(ja:bool)->void:
	if ja==_tausch:return
	_tausch=ja;var k:={JOY_BUTTON_A:JOY_BUTTON_B,JOY_BUTTON_B:JOY_BUTTON_A,JOY_BUTTON_X:JOY_BUTTON_Y,JOY_BUTTON_Y:JOY_BUTTON_X};var l:Array=BELEGUNG.keys();l.append_array(["ui_accept","ui_cancel"])
	for a in l:
		for e in InputMap.action_get_events(a):if e is InputEventJoypadButton and k.has(e.button_index):e.button_index=k[e.button_index]
func _verbunden(d:int,ja:bool)->void:
	if ja:geraet=d;controller=true;_art(d)
	elif d==geraet:
		var r:=Input.get_connected_joypads()
		if r.size()>0:geraet=r[0];_art(geraet)
		else:controller=false
	geraet_neu.emit()
func _art(d:int)->void:
	var n:=Input.get_joy_name(d).to_lower();var i:Dictionary=Input.get_joy_info(d);var v:=int(i.get("vendor_id",0))
	if "nintendo" in n or "switch" in n or "joy-con" in n or v==0x057e or n=="pro controller":art="switch"
	elif "sony" in n or "playstation" in n or "dualsense" in n or "dualshock" in n or "ps4" in n or "ps5" in n or v==0x054c:art="ps"
	elif "xbox" in n or "xinput" in n or v==0x045e:art="xbox"
	else:art="switch"
func _input(e:InputEvent)->void:
	var c:=controller
	if e is InputEventMouseMotion:
		maus+=e.relative
		if e.relative.length()>3.0:controller=false
	elif e is InputEventKey or e is InputEventMouseButton:controller=false
	elif e is InputEventJoypadButton or (e is InputEventJoypadMotion and absf(e.axis_value)>.4):
		controller=true
		if e.device!=geraet:geraet=e.device;_art(geraet)
	if c!=controller:geraet_neu.emit()
func taste(n:String)->String:
	if not controller:return NAMEN_TASTE.get(n,n)
	return (NAMEN_SWITCH if art=="switch" else (NAMEN_PS if art=="ps" else NAMEN_XBOX)).get(n,n)
## Ersetzt {aktion} im Text durch die passende Taste
func text(t:String)->String:
	var i:=t.find("{")
	while i>=0:
		var j:=t.find("}",i);if j<0:break
		var n:=t.substr(i+1,j-i-1);t=t.substr(0,i)+"["+taste(n)+"]"+t.substr(j+1);i=t.find("{")
	return t
func lauf()->Vector2:return Vector2.ZERO if gesperrt else Input.get_vector("links","rechts","vor","zurueck",TOT)
func blick(dt:float)->Vector2:
	var m:=maus;maus=Vector2.ZERO
	if gesperrt:return Vector2.ZERO
	var s:=Input.get_vector("blick_l","blick_r","blick_o","blick_u",.12);s=s*s.length() # feiner in der Mitte
	return s*dt*Vector2(3.4,2.3)*Einstellungen.kamera_tempo+m*.0021*Einstellungen.maus_tempo
func gedrueckt(n:String)->bool:return not gesperrt and Input.is_action_pressed(n)
func eben(n:String)->bool:return not gesperrt and Engine.get_physics_frames()>=_stumm and Input.is_action_just_pressed(n)
func staerke(n:String)->float:return 0.0 if gesperrt else Input.get_action_strength(n)
func ruettle(schwach:float,stark:float,dauer:float)->void:
	if controller and Einstellungen.vibration:Input.start_joy_vibration(geraet,schwach,stark,dauer)
