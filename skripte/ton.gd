extends Node
## Geraeusche, Umgebung und Musik
const P:="res://ton/"
var _da:={}                     # Name -> Liste von Streams
var _p3:Array[AudioStreamPlayer3D]=[];var _p2:Array[AudioStreamPlayer]=[];var _i3:=0;var _i2:=0
var _mus:Array[AudioStreamPlayer]=[];var _mi:=0;var musik_jetzt:="";var _mt:Tween
var _amb:={};var _amb_t:=0.0;var _einzel_t:=6.0
var ohr:Node3D
const SCHLEIFEN:=["motor","sirene","reifen","bahnfahrt","mus_titel","mus_spannung","mus_jagd","mus_kampf","mus_finale"]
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
	for n in ["meer","wind","regen","stadt","hafen","voegel"]:
		if not _da.has("umg_"+n):continue
		var a:=AudioStreamPlayer.new();a.bus="Umgebung";a.volume_db=-60.0;a.stream=strom("umg_"+n);a.process_mode=Node.PROCESS_MODE_PAUSABLE;add_child(a);_amb[n]=a
func hat(n:String)->bool:return _da.has(n)
func strom(n:String)->AudioStream:
	if not _da.has(n):return null
	var l:Array=_da[n];var i:=randi()%l.size()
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
	var a:=_p3[_i3];_i3=(_i3+1)%_p3.size();a.stream=s;a.global_position=ort;a.volume_db=db;a.pitch_scale=hoehe;a.max_distance=weite;a.play()
func schritt(ort:Vector3,art:int,innen:bool,laut:float)->void:
	var n:="schritt_stein"
	if innen:n="schritt_holz"
	elif art==0 or art==13:n="schritt_gras"
	elif art==8:n="schritt_sand"
	elif art==10:n="schritt_holz"
	if Zeit.nass>.6 and not innen and art in [1,2,3,4,6]:spiele3d("schritt_nass",ort,linear_to_db(laut)-15.0,randf_range(.9,1.12),24.0)
	spiele3d(n,ort,linear_to_db(laut)-9.0,randf_range(.88,1.12),26.0)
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
	if n!="" and _da.has("mus_"+n):neu.stream=strom("mus_"+n);neu.volume_db=-40.0;neu.play();_mt.tween_property(neu,"volume_db",0.0,ueber*.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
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
	_freie_musik(dt)
	_einzel_t-=dt
	if _einzel_t<=0.0:
		_einzel_t=randf_range(5.0,14.0)
		if tag>.2 and kueste>.12 and innen>.5:spiele3d("moewe",p+Vector3(randf_range(-30,30),randf_range(10,22),randf_range(-10,40)),-6.0,randf_range(.9,1.1),90.0)
		elif tag<.2 and kueste>.4 and randf()<.25:spiele3d("nebelhorn",p+Vector3(40,5,80),-6.0,1.0,300.0)

## Ohne Auftragsmusik erklingt ab und zu ein ruhiges Stueck, passend zur Tageszeit
var _flucht:=false
func _freie_musik(dt:float)->void:
	if Spiel.fahndung>=2 and musik_jetzt in ["","tag","nacht"]:musik("jagd",.8);_flucht=true
	elif _flucht and Spiel.fahndung==0:
		_flucht=false
		if musik_jetzt=="jagd" and not Spiel.auftraege.aktiv:musik("",2.5)
	var ruhig:bool=Spiel.laeuft and Spiel.fahndung==0 and not get_tree().paused
	if musik_jetzt in ["tag","nacht"]:
		if not _mus[_mi].playing:musik_jetzt="";_frei_t=randf_range(80.0,170.0)
		elif Spiel.fahndung>0 or not Spiel.laeuft:musik("",1.5);_frei_t=60.0
	elif musik_jetzt=="":
		if ruhig:_frei_t-=dt
		if ruhig and _frei_t<=0.0:var h:=Zeit.stunde;musik("tag" if h>5.5 and h<20.0 else "nacht",1.0);_frei_t=120.0
	else:_frei_t=maxf(_frei_t,25.0)
