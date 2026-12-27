extends Node
## Geraeusche, Umgebung und Musik
const P:="res://ton/"
var _da:={}                     # Name -> Liste von Streams
var _p3:Array[AudioStreamPlayer3D]=[];var _p2:Array[AudioStreamPlayer]=[];var _i3:=0;var _i2:=0
var _mus:Array[AudioStreamPlayer]=[];var _mi:=0;var musik_jetzt:="";var _mt:Tween
var _amb:={};var _amb_t:=0.0;var _einzel_t:=6.0
var ohr:Node3D
const SCHLEIFEN:=["motor","sirene","reifen","bahnfahrt","mus_titel","mus_spannung","mus_jagd","mus_kampf","mus_finale","mus_schleichen","herz"]
var _frei_t:=35.0;var _frei_an:=false # ruhige Musik beim freien Erkunden, mit langen Pausen
func _ready()->void:
	process_mode=Node.PROCESS_MODE_ALWAYS
	for f in DirAccess.get_files_at(P):
		var g:=f.trim_suffix(".import").trim_suffix(".remap")
		if not (g.ends_with(".wav") or g.ends_with(".ogg")):continue
		var b:=g.get_basename();var k:=b
		while k.length()>1 and k[k.length()-1].is_valid_int():k=k.substr(0,k.length()-1)
		k=k.trim_suffix("_")
		if not _da.has(k):_da[k]=[]
		if not g in _da[k]:_da[k].append(g)
	for i in 22:
		var a:=AudioStreamPlayer3D.new();a.bus="Effekte";a.attenuation_model=AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE;a.max_distance=60.0;a.unit_size=4.0;a.attenuation_filter_cutoff_hz=7000.0;a.process_mode=Node.PROCESS_MODE_PAUSABLE;add_child(a);_p3.append(a)
	for i in 8:var a:=AudioStreamPlayer.new();a.bus="Effekte";add_child(a);_p2.append(a)
	for i in 2:var a:=AudioStreamPlayer.new();a.bus="Musik";add_child(a);_mus.append(a)
	for n in ["meer","wind","regen","stadt","hafen","voegel","markt","gastraum","nacht","wald","brandung","dach","werft"]:
		if not _da.has("umg_"+n):continue
		var a:=AudioStreamPlayer.new();a.bus="Innen" if n in ["gastraum","dach"] else "Umgebung";a.volume_db=-60.0;a.stream=strom("umg_"+n);a.process_mode=Node.PROCESS_MODE_PAUSABLE;add_child(a);_amb[n]=a
	for n in ["cafe","kneipe"]:
		if _da.has("sz_"+n):var a:=AudioStreamPlayer.new();a.bus="Innen";a.volume_db=-60.0;a.stream=strom("sz_"+n);a.process_mode=Node.PROCESS_MODE_PAUSABLE;add_child(a);_amb[n]=a
	_hall=AudioEffectReverb.new();_hall.dry=1.0;_hall.wet=0.0;_hall.hipass=.12;AudioServer.add_bus_effect(AudioServer.get_bus_index("Effekte"),_hall)
	_dumpf=AudioEffectLowPassFilter.new();_dumpf.cutoff_hz=OFFEN;AudioServer.add_bus_effect(AudioServer.get_bus_index("Umgebung"),_dumpf)
	_leiser=AudioEffectAmplify.new();AudioServer.add_bus_effect(AudioServer.get_bus_index("Musik"),_leiser)
# ---- Raumklang: Hall je nach Ort, gedaempfte Aussenwelt in Raeumen, Musik macht Gespraechen Platz --------
const OFFEN:=18000.0
## Raum: [Groesse, Daempfung, Hallanteil]
const HALL:={"kirche":[.92,.25,.34],"halle7":[.78,.35,.26],"fischhalle":[.72,.40,.22],"museum":[.55,.45,.16],"":[.30,.75,.07]}
var _hall:AudioEffectReverb;var _dumpf:AudioEffectLowPassFilter;var _leiser:AudioEffectAmplify;var _hall_t:=0.0;var _hall_soll:Array=[.3,.8,0.0]
func _raumklang(dt:float,p:Vector3,raum:Dictionary)->void:
	_hall_t-=dt
	if _hall_t<=0.0:
		_hall_t=.35
		if not raum.is_empty():_hall_soll=HALL.get(raum.n,HALL[""])
		else:
			# Draussen: Je mehr Waende ringsum nah sind, desto mehr hallt die Gasse
			var w:=ohr.get_world_3d().direct_space_state;var eng:=0.0
			for i in 6:
				var ri:=Vector3(sin(i*TAU/6.0),.06,cos(i*TAU/6.0));var h:=w.intersect_ray(PhysicsRayQueryParameters3D.create(p,p+ri*22.0,1));if not h.is_empty():eng+=(1.0-p.distance_to(h.position)/22.0)/6.0
			_hall_soll=[.38+.25*eng,.6,clampf(eng*.30,0.0,.16)]
	var k:=1.0-exp(-dt*2.5);_hall.room_size=lerpf(_hall.room_size,_hall_soll[0],k);_hall.damping=lerpf(_hall.damping,_hall_soll[1],k);_hall.wet=lerpf(_hall.wet,_hall_soll[2],k)
	var s:=Spiel.spieler;var knapp:=clampf(1.0-s.leben/26.0,0.0,1.0) if s and not s.ko and Spiel.laeuft else 0.0
	var soll:=lerpf(1400.0 if not raum.is_empty() else OFFEN,650.0,knapp);_dumpf.cutoff_hz=exp(lerpf(log(_dumpf.cutoff_hz),log(soll),1.0-exp(-dt*3.0)))
	_leiser.volume_db=lerpf(_leiser.volume_db,-7.0 if Spiel.in_gespraech else 0.0,1.0-exp(-dt*3.0))
func hat(n:String)->bool:return _da.has(n)
func zahl(n:String)->int:return (_da[n] as Array).size() if _da.has(n) else 0
func strom(n:String)->AudioStream:
	if not _da.has(n):return null
	var l:Array=_da[n];return strom_nr(n,randi()%l.size())
func strom_nr(n:String,i:int)->AudioStream:
	var l:Array=_da[n];i=clampi(i,0,l.size()-1)
	if l[i] is String:
		l[i]=load(P+l[i])
		if n in SCHLEIFEN or n.begins_with("umg_") or n.begins_with("sz_"):l[i].loop=true
	return l[i]
func spiele(n:String,db:=0.0,hoehe:=1.0)->void:
	var s:=strom(n);if s==null:return
	var a:=_p2[_i2];_i2=(_i2+1)%_p2.size();a.stream=s;a.volume_db=db;a.pitch_scale=hoehe;a.play()
func spiele3d(n:String,ort:Vector3,db:=0.0,hoehe:=1.0,weite:=40.0)->void:
	var s:=strom(n);if s==null:return
	if ohr and ohr.global_position.distance_to(ort)>weite:return
	var a:=_p3[_i3];_i3=(_i3+1)%_p3.size();a.stream=s;a.global_position=ort;a.volume_db=db;a.pitch_scale=hoehe;a.max_distance=weite;a.unit_size=4.0;a.play()
func schritt(ort:Vector3,art:int,innen:bool,laut:float)->void:
	var n:="schritt_stein"
	if innen:n="schritt_holz"
	elif art==0 or art==13:n="schritt_gras"
	elif art==8:n="schritt_sand"
	elif art==10:n="schritt_holz"
	if Zeit.nass>.6 and not innen and art in [1,2,3,4,6]:spiele3d("schritt_nass",ort,linear_to_db(laut)-15.0,randf_range(.9,1.12),24.0)
	spiele3d(n,ort,linear_to_db(laut)-9.0,randf_range(.88,1.12),26.0)
## Gemurmel ohne Worte, passend zur Laenge des Satzes; jede Figur behaelt ihre Tonlage
func rede(m:Node3D,text:String,db:=-15.0)->void:
	if not Einstellungen.gemurmel or m==null or not is_instance_valid(m) or m.get("fig")==null:return
	var n:="st_rede_%s"%("f" if m.fig.frau else "m");if not _da.has(n):return
	var h:=.90+.22*float(hash(str(m.fig.modell)+str(m.get("name_anzeige")))%100)/100.0;var i:=hash(text)%zahl(n);var st:=strom_nr(n,i);var rest:=text.length()*.055;var t:=0.0
	while t<minf(rest,3.4):
		var s2:=strom_nr(n,i)
		if t<=0.0:_sprich(m,s2,db,h)
		else:get_tree().create_timer(t,false).timeout.connect(_sprich.bind(m,s2,db,h))
		t+=s2.get_length()/h+.12;i=(i+1+text.length()%3)%zahl(n)
func _sprich(m:Variant,s:AudioStream,db:float,h:float)->void:
	if m==null or not is_instance_valid(m):return
	var a:=_p3[_i3];_i3=(_i3+1)%_p3.size();a.stream=s;a.global_position=(m as Node3D).global_position+Vector3.UP*1.6;a.volume_db=db;a.pitch_scale=h;a.max_distance=18.0;a.unit_size=3.0;a.play()
func stimme(m:Node3D,art:String)->void:
	var f:bool=m.get("fig")!=null and m.fig.frau;spiele3d("st_%s_%s"%[art,"f" if f else "m"],m.global_position+Vector3.UP*1.6,-7.0,randf_range(.94,1.07),24.0)
## Dauerton an einem Knoten (Motor, Sirene)
func schleife(n:String,an:Node3D,db:=0.0,weite:=60.0)->AudioStreamPlayer3D:
	var s:=strom(n);var a:=AudioStreamPlayer3D.new();a.bus="Effekte";a.stream=s;a.volume_db=db;a.max_distance=weite;a.unit_size=5.0;a.attenuation_filter_cutoff_hz=6000.0;a.process_mode=Node.PROCESS_MODE_PAUSABLE;an.add_child(a);return a
func musik(n:String,ueber:=2.5)->void:
	if n==musik_jetzt:return
	musik_jetzt=n;var alt:=_mus[_mi];_mi=1-_mi;var neu:=_mus[_mi]
	if _mt:_mt.kill()
	_mt=create_tween().set_parallel();_mt.tween_property(alt,"volume_db",-50.0,ueber)
	var tn:="mus_"+n.get_slice("#",0)
	if n!="" and _da.has(tn):neu.stream=strom_nr(tn,int(n.get_slice("#",1))) if "#" in n else strom(tn);neu.volume_db=-40.0;neu.play();_mt.tween_property(neu,"volume_db",0.0,ueber*.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_mt.chain().tween_callback(alt.stop)
func _ziel(n:String,laut:float,dt:float)->void:
	if not _amb.has(n):return
	var a:AudioStreamPlayer=_amb[n];var z:=linear_to_db(maxf(laut,.0005));a.volume_db=lerpf(a.volume_db,z,1.0-exp(-dt*1.6))
	if a.volume_db>-52.0 and not a.playing:a.play(randf()*maxf(a.stream.get_length()-1.0,0.0))
	elif a.volume_db<-56.0 and a.playing:a.stop()
func _process(dt:float)->void:
	if ohr==null or Welt.aktuell==null or not Welt.aktuell.bereit:return
	_amb_t-=dt
	var p:=ohr.global_position;var innen:=.16 if not Welt.aktuell.raum_bei(p).is_empty() else 1.0;var kueste:=clampf(1.0-(172.0-p.z)/190.0,0.0,1.0)
	if p.z>172.0:kueste=1.0
	_ziel("meer",(kueste*kueste*.55+.02)*innen,dt);_ziel("wind",(.10+Zeit.sturm*.5+clampf(p.y/30.0,0,.4)+(.12 if p.z>240.0 else 0.0))*innen,dt);_ziel("regen",Zeit.regen*.6*(.5 if innen<1.0 else 1.0),dt)
	var stadt:=clampf(1.0-Vector2(p.x,p.z*.9).length()/330.0,0.0,1.0);var h:=Zeit.stunde;var tag:=smoothstep(5.5,8.0,h)*(1.0-smoothstep(20.5,23.0,h));_ziel("stadt",stadt*(.05+.20*tag)*innen,dt)
	var haf:=clampf(1.0-Vector2(p.x-300.0,p.z-225.0).length()/210.0,0.0,1.0);_ziel("hafen",haf*(.10+.35*smoothstep(5,7,h)*(1.0-smoothstep(17,20,h)))*innen,dt)
	_ziel("voegel",clampf(1.0-stadt*1.2,0.0,1.0)*smoothstep(4.5,6.5,h)*(1.0-smoothstep(19.0,21.0,h))*(1.0-Zeit.regen)*.35*innen*(1.0-kueste*.7),dt)
	# Orte mit eigenem Klang
	var raum:=Welt.aktuell.raum_bei(p);var rn:String=raum.get("n","");_gast=move_toward(_gast,1.0 if rn in ["cafe","anker"] and Spiel.leute and Spiel.leute.personal.has(rn) else 0.0,dt*1.5)
	_ziel("gastraum",_gast*(.40 if rn=="cafe" else .62),dt);_ziel("cafe",_gast*.30 if rn=="cafe" else 0.0,dt);_ziel("kneipe",_gast*.34 if rn=="anker" else 0.0,dt);_ziel("markt",clampf(1.25-Vector2(p.x,p.z+32.0).length()/75.0,0.0,1.0)*tag*(1.0-Zeit.regen*.7)*.42*(innen if innen<1.0 else 1.0),dt)
	var wald:=clampf((-p.z-255.0)/60.0,0.0,1.0);_ziel("wald",wald*(.25+.55*tag)*innen,dt);_ziel("nacht",(1.0-smoothstep(4.0,6.0,h) if h<12.0 else smoothstep(20.5,22.0,h))*(1.0-stadt*.75)*(1.0-Zeit.regen)*.38*innen,dt)
	_ziel("brandung",clampf((p.z-196.0)/50.0,0.0,1.0)*clampf((-p.x-130.0)/40.0,0.0,1.0)*.62*innen,dt);_ziel("dach",Zeit.regen*.5 if innen<1.0 else 0.0,dt)
	_ziel("werft",clampf(1.0-Vector2(p.x-215.0,p.z-225.0).length()/85.0,0.0,1.0)*smoothstep(6.5,7.5,h)*(1.0-smoothstep(16.5,18.0,h))*.5*innen,dt)
	_raumklang(dt,p,raum);_freie_musik(dt);_glocke(dt)
	_einzel_t-=dt
	if _einzel_t<=0.0:
		_einzel_t=randf_range(3.5,9.0);var w:=randf()*TAU;var o:=p+Vector3(sin(w),0,cos(w))*randf_range(22,45)
		if innen<.5:pass
		elif wald>.5:
			if tag<.3:spiele3d("t_eule",o+Vector3.UP*9.0,-8.0,randf_range(.95,1.05),110.0)
		elif p.x>-160.0 and p.x<10.0 and p.z>172.0 and randf()<.5:spiele3d("takel",Vector3(clampf(p.x+randf_range(-25,25),-115,-15),4.0,randf_range(196,215)),-7.0+Zeit.sturm*6.0,randf_range(.85,1.15),70.0)
		elif tag>.2 and kueste>.12:spiele3d("moewe",p+Vector3(randf_range(-30,30),randf_range(10,22),randf_range(-10,40)),-6.0,randf_range(.9,1.1),90.0)
		elif tag<.2 and kueste>.4 and randf()<.25:spiele3d("nebelhorn",p+Vector3(40,5,80),-6.0,1.0,300.0)
		elif p.z>120.0 and randf()<.10:_weit("schiffshorn",Vector3(250.0,8.0,300.0),-6.0,randf_range(.9,1.05),420.0)
		elif p.x<-240.0 and randf()<.4:spiele3d("t_hund",o+Vector3.UP,-16.0,randf_range(.85,1.1),80.0)
		elif randf()<.3 and stadt>.4:spiele3d(["klopfen","tuer_zu","klingel","st_lachen_m","st_lachen_f"][randi()%5],o+Vector3.UP*2.0,-15.0,randf_range(.9,1.1),70.0)

## Freies Erkunden: Stuecke passend zu Tageszeit, Ort und Wetter, mit Pausen dazwischen, damit man auch die Stadt hoert
const FREI:={"morgen":["morgen","tag","kaiwalzer","gassen"],"tag":["gassen","tag","kaiwalzer","morgen","strand"],"abend":["abend","gassen","kaiwalzer","nacht#2"],"nacht":["nacht#0","nacht#1","nacht#2","abend"],"strand":["strand","kaiwalzer","gassen"],"wald":["wald","morgen"],"regen":["regentag","nacht#2","morgen"]}
var _flucht:=false;var _zuletzt:Array[String]=[];var _frei_stueck:="";var _herz:AudioStreamPlayer
func _lage()->String:
	var p:=ohr.global_position;var h:=Zeit.stunde
	if Zeit.regen>.4:return "regen"
	if p.z<-285.0:return "wald"
	if p.z>195.0 and p.x<-150.0 and h>8.0 and h<19.5:return "strand"
	return "nacht" if h<5.0 or h>=21.5 else ("morgen" if h<10.0 else ("abend" if h>=17.5 else "tag"))
func frei_an()->bool:return _frei_stueck!="" and musik_jetzt==_frei_stueck
func _freie_musik(dt:float)->void:
	if Spiel.fahndung>=2 and (musik_jetzt=="" or frei_an()):musik("jagd",.8);_flucht=true
	elif _flucht and Spiel.fahndung==0:
		_flucht=false
		if musik_jetzt=="jagd" and not Spiel.auftraege.aktiv:musik("",2.5)
	var ruhig:bool=Spiel.laeuft and Spiel.fahndung==0 and not get_tree().paused and not (Spiel.radio and Spiel.radio.an()) and _gast<.2
	if frei_an():
		if not _mus[_mi].playing:musik_jetzt="";_frei_t=randf_range(18.0,45.0)
		elif not ruhig and not get_tree().paused:musik("",1.8);_frei_t=20.0
	elif musik_jetzt=="":
		if ruhig:_frei_t-=dt
		if ruhig and _frei_t<=0.0:
			var l:Array=FREI[_lage()];var w:Array=l.filter(func(x):return not x in _zuletzt);var n:String=(w if not w.is_empty() else l)[0 if randf()<.45 and not w.is_empty() else randi()%maxi(1,(w if not w.is_empty() else l).size())]
			_zuletzt.append(n);if _zuletzt.size()>4:_zuletzt.pop_front()
			_frei_stueck=n;musik(n,1.0);_frei_t=60.0
	else:_frei_t=maxf(_frei_t,12.0)
	# Herzschlag, wenn es knapp wird
	if _herz==null and _da.has("herz"):_herz=AudioStreamPlayer.new();_herz.bus="Effekte";_herz.stream=strom("herz");add_child(_herz)
	if _herz and Spiel.spieler:
		var not_:bool=Spiel.spieler.leben<26.0 and not Spiel.spieler.ko and Spiel.laeuft
		if not_ and not _herz.playing:_herz.play()
		elif not not_ and _herz.playing:_herz.stop()
		if not_:_herz.volume_db=lerpf(-4.0,-14.0,Spiel.spieler.leben/26.0);_herz.pitch_scale=lerpf(1.35,1.0,Spiel.spieler.leben/26.0)
## Kirchenglocke zur vollen Stunde, weit ueber die Stadt zu hoeren
var _uhr:=-1;var _schlaege:=0;var _schlag_t:=0.0;var _gast:=0.0
func _glocke(dt:float)->void:
	var h:=int(Zeit.stunde)
	if h!=_uhr:
		if _uhr>=0 and absi(h-_uhr) in [1,23] and h>=6 and h<=22 and Zeit.laeuft:_schlaege=(h-1)%12+1;_schlag_t=0.0
		_uhr=h
	if _schlaege>0:
		_schlag_t-=dt
		if _schlag_t<=0.0:_schlaege-=1;_schlag_t=2.3;_weit("glocke_kirche",Vector3(-30.0,26.0,-95.0),2.0,1.0,420.0)
func _weit(n:String,o:Vector3,db:float,hoehe:float,weite:float)->void:
	var s:=strom(n);if s==null:return
	var a:=_p3[_i3];_i3=(_i3+1)%_p3.size();a.stream=s;a.global_position=o;a.volume_db=db;a.pitch_scale=hoehe;a.max_distance=weite;a.unit_size=30.0;a.play();get_tree().create_timer(s.get_length()+.1).timeout.connect(func():if a.unit_size>20.0:a.unit_size=4.0)
