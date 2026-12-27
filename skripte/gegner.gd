class_name Gegner extends Mensch
## Gegner und Wache: sehen, hoeren, suchen, Nahkampf, Schusswechsel aus der Deckung, Verhaften
enum A {RUHE,VERDACHT,KAMPF,SUCHE,FEST}
signal entdeckt_neu
var a:=A.RUHE;var art:="schlaeger" # schlaeger, schuetze, wache, spezial
var streife:Array=[];var si:=0;var streife_warte:=0.0;var ruhe_anim:="stehen1";var heim:=Vector3.INF;var heim_blick:=0.0
var gewahr:=0.0;var sicht_t:=99.0;var letzte:=Vector3.ZERO;var sieht:=false
var weg:PackedVector3Array=[];var wi:=0;var weg_t:=0.0;var weg_ziel:=Vector3.INF
var aushol:=0.0;var cool:=0.0;var _w:=0.0;var _n:=0;var _such_t:=0.0;var _deck_p:=Vector3.INF;var _deck_t:=0.0;var _salve:=0;var _hoch:=0.0;var _fest_t:=0.0;var _kreis:=1.0;var gemeldet:=false
var treff:=.42;var schad_nah:=9.0;var schad_fern:=8.0;var zeigt_waffe:=true;var _ruf_t:=0.0;var _zielm:=0.0;var _unten:=0.0;var tempo_max:=4.6;var _steckt:=0.0;var _alt_p:=Vector3.ZERO;var ziel:Node3D=null
var name_anzeige:="";var weite_sicht:=24.0;var folgt_nicht:=false # bleibt in seinem Bereich
var fig_fern:=30.0
static var am_zug:Array=[]
static func neu(modell:String,wie:="schlaeger",leben_:=80.0)->Gegner:
	var g:=Gegner.new();g.name="G_"+modell;g.koerper_bauen(modell,2);g.art=wie;g.leben=leben_;g.leben_max=leben_;g.add_to_group("gegner");g._n=randi()%60;g._kreis=1.0 if randf()<.5 else -1.0
	if wie in ["wache","spezial"]:g.add_to_group("wache")
	if wie in ["schuetze","spezial"]:g.waffe_nehmen("pistole");g.munition=999
	if wie=="spezial":g.treff=.55;g.schad_fern=11.0;g.leben=130.0;g.leben_max=130.0
	return g
func setze(p:Vector3,blick:=0.0)->void:global_position=p;rotation.y=blick;ziel_blick=blick;heim=p;heim_blick=blick;reset_physics_interpolation()
func konter_moeglich()->bool:return aushol>0.0 and aushol<.42
func ahnungslos()->bool:return a==A.RUHE and gewahr<.55
func _sp()->Spieler:return Spiel.spieler
func sieht_spieler()->bool:
	var s:=_sp();if s==null or s.ko or s.z==Spieler.Z.FEST:return false
	var d:=s.global_position-global_position;var l:=d.length();var weit:=weite_sicht*(1.35 if a==A.KAMPF else 1.0)*lerpf(1.0,.60,s.geduckt)*(1.0 if a==A.KAMPF else lerpf(1.0,.72,1.0 if Zeit.ist_nacht() else 0.0))
	if s.lampe:weit*=1.4
	if s.z==Spieler.Z.AUTO:weit=60.0
	if l>weit:return false
	if l>1.6 and a!=A.KAMPF:
		if Vector3(d.x,0,d.z).normalized().dot(vorn())<(.42 if a==A.RUHE else .15):return false
	elif l<=1.6 and s.geduckt>.5 and Vector3(d.x,0,d.z).normalized().dot(vorn())<.0 and a!=A.KAMPF:return false
	var sp:=get_world_3d().direct_space_state;var aus:Array[RID]=[get_rid()];if s.auto:aus.append(s.auto.get_rid())
	for p in [s.brust(),s.kopf()]:
		var q:=PhysicsRayQueryParameters3D.create(kopf(),p,1|8,aus);if sp.intersect_ray(q).is_empty():return true
	return false
func hoere(ort:Vector3,w:float,wer:Node3D)->void:
	if ko or a==A.FEST or wer==self or wer is Gegner:return
	var l:=ort.distance_to(global_position);if l>w:return
	if a==A.RUHE or a==A.SUCHE:
		if w>30.0:letzte=ort;alarm() if l<26.0 else verdacht(ort)
		elif l<w*.75:verdacht(ort)
	elif a==A.KAMPF and wer is Spieler:letzte=ort;sicht_t=minf(sicht_t,1.0)
func verdacht(p:Vector3)->void:
	if a==A.KAMPF or a==A.FEST:return
	if a!=A.VERDACHT:Spiel.ruf(self,["Hm? Was war das?","Ist da jemand?","Moment mal …","Hallo?"][randi()%4],2.2)
	a=A.VERDACHT;letzte=p;_such_t=7.0;weg_ziel=Vector3.INF
func alarm(rufen:=true)->void:
	if ko or a==A.KAMPF or a==A.FEST:return
	a=A.KAMPF;gewahr=1.0;sicht_t=0.0;cool=randf_range(.5,1.2);entdeckt_neu.emit();Ton.stimme(self,"schreck")
	if rufen:
		Spiel.ruf(self,(["Halt! Wache Haversund!","Stehen bleiben!"] if is_in_group("wache") else ["Da ist jemand!","Haltet die Person auf!","He, du da!"]).pick_random(),2.0)
		for g in get_tree().get_nodes_in_group("gegner"):
			if g!=self and not g.ko and g.is_in_group("wache")==is_in_group("wache") and g.global_position.distance_to(global_position)<24.0:g.letzte=letzte;g.alarm(false)
func _physics_process(dt:float)->void:
	_n+=1
	if _n%12==0:var c:=get_viewport().get_camera_3d();if c:fig_fern=c.global_position.distance_to(global_position);fig.fern=fig_fern
	if ko:
		if not is_on_floor():velocity.y-=SCHWERE*dt;velocity.x*=.9;velocity.z*=.9;move_and_slide()
		return
	if _sp()==null:return
	var s:=_sp();var d:=global_position.distance_to(s.global_position)
	if d>130.0 and a==A.RUHE:return
	schlag_takt(dt,2);lade_takt(dt);cool=maxf(0.0,cool-dt);_ruf_t=maxf(0.0,_ruf_t-dt);weg_t-=dt
	if _n%8==0:_wahrnehmen(.133,d)
	var v:=Vector3.ZERO
	match a:
		A.RUHE:v=_ruhen(dt)
		A.VERDACHT:v=_nachsehen(dt)
		A.SUCHE:v=_suchen(dt)
		A.KAMPF:v=_kampf(dt,d)
		A.FEST:v=_fest(dt)
	if _taumel>0.0:v*=.15;aushol=0.0
	if _schlag_t>.25:v*=.2
	# Abstand zu den anderen
	if v.length()>.1:
		for g in get_tree().get_nodes_in_group("gegner"):
			if g==self or g.ko:continue
			var e:Vector3=global_position-g.global_position;e.y=0;var l:=e.length();if l<1.0 and l>.01:v+=e/l*(1.0-l)*2.2
	var h:=Vector3(velocity.x,0,velocity.z).move_toward(v,13.0*dt);velocity.x=h.x;velocity.z=h.z;velocity.y=velocity.y-SCHWERE*dt if not is_on_floor() else -.5
	hoehe_setzen(move_toward(geduckt,1.0 if ducken_soll else 0.0,dt*4.5));dreh(dt);bewege(dt);schritte(dt,h.length());_anim(dt,h)
	if global_position.y<-1.2:schaden(999.0,null,"sturz")
	# feststecken loesen
	if v.length()>.8:
		if _n%30==0:
			if global_position.distance_to(_alt_p)<.12:_steckt+=.5;weg_ziel=Vector3.INF
			else:_steckt=0.0
			_alt_p=global_position
	else:_steckt=0.0
func _anim(dt:float,h:Vector3)->void:
	var v:=h.length();var rueck:=1.0;var u:=0.0
	if v>.25:
		var l:=global_basis.inverse()*h;var w:=atan2(-l.x,-l.z)
		if absf(w)>PI*.56:rueck=-1.0;w=wrapf(w+PI,-PI,PI)
		u=clampf(w,-1.35,1.35)
	_unten=lerp_angle(_unten,u,1.0-exp(-dt*8.0));fig.koerper.unten=_unten;fig.koerper.tempo=v;fig.koerper.steht=v<.15 and geduckt<.3;fig.koerper.fuss_halt=clampf((6.4-v)/2.2,0.0,1.0) if is_on_floor() and fig.fern<22.0 else 0.0;fig.koerper.fuss_menge=1.0 if fig.koerper.fuss_halt>0.0 else 0.0;fig.koerper.hocke=geduckt if v>.3 and fig.fern<30.0 else 0.0;fig.tempo_setzen(v,0.0 if fig.koerper.hocke>0.0 else geduckt,rueck)
	var zi:=waffe=="pistole" and a==A.KAMPF and (_hoch>0.0 or not ducken_soll) and sicht_t<4.0;_zielm=move_toward(_zielm,1.0 if zi else 0.0,dt*5.0);var s:=_sp();var zr:=(s.brust()-muendung()).normalized()
	fig.ziele(_zielm,clampf(asin(clampf(zr.y,-1,1))/1.1,-1,1));fig.koerper.ziel_menge=_zielm*(1.0 if zr.dot(vorn())>.2 else 0.0);fig.koerper.ziel_ri=zr
	fig.koerper.blick_ziel=s.kopf() if (a==A.KAMPF or gewahr>.4) and sicht_t<3.0 else Vector3.INF
func _wahrnehmen(dt:float,d:float)->void:
	if a==A.FEST:return
	sieht=sieht_spieler();var s:=_sp()
	if sieht:
		sicht_t=0.0;letzte=s.global_position
		if a!=A.KAMPF:
			var r:=lerpf(4.5,.50,clampf(d/weite_sicht,0.0,1.0))*lerpf(1.0,.55*s.koennen.auffaellig(),s.geduckt)*(1.8 if a!=A.RUHE else 1.0);gewahr+=r*dt*Einstellungen.wachsam();if a==A.RUHE and s.geduckt>.5 and d<22.0:s.uebe("leise",dt*2.2)
			if gewahr>=1.0:alarm()
			elif gewahr>.5 and a==A.RUHE:verdacht(s.global_position)
	else:
		sicht_t+=dt
		if a==A.RUHE or a==A.SUCHE:gewahr=maxf(0.0,gewahr-dt*.22)
		if a==A.KAMPF and sicht_t>(9.0 if not is_in_group("wache") else 6.0):a=A.SUCHE;_such_t=18.0;weg_ziel=Vector3.INF;_such_p.clear();ducken_soll=false
	if a==A.RUHE and _n%24==0:
		for g in get_tree().get_nodes_in_group("gegner"):
			if g.ko and not g.gemeldet and g.global_position.distance_to(global_position)<13.0:
				var e:Vector3=g.global_position+Vector3.UP*.3;var ri:=(e-kopf());if ri.normalized().dot(vorn())<.3:continue
				if get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(kopf(),e,1)).is_empty():g.gemeldet=true;Spiel.ruf(self,"Da liegt jemand! Seht euch um!",2.5);verdacht(g.global_position);gewahr=.6;break
# ---- Wege ----------------------------------------------------------------
func _zu(p:Vector3,v:float,nah:=.5)->Vector3:
	if p.distance_to(global_position)<nah:return Vector3.ZERO
	if weg_ziel==Vector3.INF or (weg_t<=0.0 and weg_ziel.distance_to(p)>.9) or (wi>=weg.size() and weg_t<=0.0):
		weg_t=randf_range(.35,.6);weg_ziel=p;var m:=get_world_3d().navigation_map;weg=NavigationServer3D.map_get_path(m,global_position,p,true) if NavigationServer3D.map_get_iteration_id(m)>0 else PackedVector3Array();if weg.size()>0 and weg[0].distance_to(global_position)>5.0:weg=PackedVector3Array()
		wi=1 if weg.size()>1 else 0
	var zi:=p
	while wi<weg.size():
		var e:=weg[wi]-global_position;e.y=0
		if e.length()<.38 and wi<weg.size()-1:wi+=1
		else:zi=weg[wi];break
	var d:=zi-global_position;d.y=0;if d.length()<.12:return Vector3.ZERO
	if _steckt>.9:d=d.rotated(Vector3.UP,_kreis*1.2);if _steckt>2.0:_kreis=-_kreis;_steckt=0.0
	return d.normalized()*v
func _lauf_blick(v:Vector3)->void:if v.length()>.3:ziel_blick=atan2(-v.x,-v.z)
func _ruhen(dt:float)->Vector3:
	dreh_tempo=5.0;ducken_soll=false
	if streife.size()>1:
		if streife_warte>0.0:
			streife_warte-=dt;if fmod(streife_warte,3.0)<dt:ziel_blick+=randf_range(-.9,.9)
			return Vector3.ZERO
		var p:Vector3=streife[si];var v:=_zu(p,1.25,.45)
		if v==Vector3.ZERO:si=(si+1)%streife.size();streife_warte=randf_range(2.0,5.0);weg_ziel=Vector3.INF
		_lauf_blick(v);return v
	if heim!=Vector3.INF and heim.distance_to(global_position)>.8:var v:=_zu(heim,1.4,.5);_lauf_blick(v);return v
	ziel_blick=heim_blick;return Vector3.ZERO
func _nachsehen(dt:float)->Vector3:
	dreh_tempo=6.0;_such_t-=dt;var v:=_zu(letzte,1.7,1.2)
	if v==Vector3.ZERO:
		if fmod(_such_t,1.6)<dt:ziel_blick+=randf_range(-1.6,1.6)
		_such_t-=dt*.6
	else:_lauf_blick(v)
	if sieht:schau(letzte)
	if _such_t<=0.0:a=A.RUHE;gewahr=minf(gewahr,.35);weg_ziel=Vector3.INF;Spiel.ruf(self,["Nichts. Wohl eine Katze.","Alles ruhig.","Hab mich wohl verhört."].pick_random(),2.2)
	return v
var _such_p:Array=[]
func _suchen(dt:float)->Vector3:
	dreh_tempo=7.0;_such_t-=dt
	if _such_p.is_empty():
		_such_p=[letzte];for i in 4:var w:=randf()*TAU;_such_p.append(NavigationServer3D.map_get_closest_point(get_world_3d().navigation_map,letzte+Vector3(cos(w),0,sin(w))*randf_range(4.0,11.0)))
	var v:=_zu(_such_p[0],2.6,1.0)
	if v==Vector3.ZERO:
		streife_warte-=dt;if streife_warte<=0.0:_such_p.pop_front();streife_warte=1.4;ziel_blick+=randf_range(-1.8,1.8)
	else:_lauf_blick(v)
	if _such_t<=0.0:a=A.RUHE;gewahr=.3;weg_ziel=Vector3.INF
	return v
# ---- Kampf ---------------------------------------------------------------
func _kampf(dt:float,d:float)->Vector3:
	var s:=_sp();if s.ko:a=A.SUCHE;_such_t=4.0;return Vector3.ZERO
	if folgt_nicht and heim!=Vector3.INF and s.global_position.distance_to(heim)>46.0:a=A.RUHE;gewahr=0.0;return Vector3.ZERO
	if is_in_group("wache"):
		var st:=Spiel.fahndung
		if st>=3 and waffe=="faust":waffe_nehmen("pistole");munition=999
		if st<3 and s.z!=Spieler.Z.AUTO:return _verhaften(dt,d)
		if s.z==Spieler.Z.AUTO and s.auto and s.auto.linear_velocity.length()<1.8 and d<26.0:return _rausholen(dt)
	return _schiessen(dt,d) if waffe=="pistole" else _pruegeln(dt,d)
func _zug_holen()->bool:
	am_zug=am_zug.filter(func(x):return is_instance_valid(x) and not x.ko and x.a==A.KAMPF)
	if self in am_zug:return true
	if am_zug.size()<2:am_zug.append(self);return true
	return false
func _pruegeln(dt:float,d:float)->Vector3:
	var s:=_sp();dreh_tempo=9.0;ducken_soll=false;var p:=s.global_position if sicht_t<2.0 else letzte
	if s.z==Spieler.Z.AUTO:
		schau(p);return _zu(p,tempo_max,3.2)
	if aushol>0.0:
		aushol-=dt;schau(p)
		if aushol<=0.0 and _taumel<=0.0:
			_kombi+=1;var hart:=waffe=="brecheisen";schlage("hieb" if hart else ("schlag2" if _kombi%2==0 else "schlag1"),schad_nah*(1.5 if hart else 1.0),1.7 if hart else 1.4,s);cool=randf_range(1.1,2.1);am_zug.erase(self)
		return (p-global_position).normalized()*(2.6 if d>.95 else 0.0)   # ganz heran, damit die Faust trifft und nicht davor endet
	# Ausweichen: Mancher sieht den Schlag kommen und macht einen Schritt zurueck oder zur Seite
	_weich_t-=dt
	if _weich_t>0.0:
		if _weich_t>1.6:return _weich_ri*4.4
	elif d<1.7 and not s._schlag.is_empty() and _taumel<=0.0:
		_weich_t=.6
		if randf()<[.10,.24,.36][Einstellungen.schwer]:_weich_t=1.88;var w:=(global_position-p);w.y=0;_weich_ri=(w.normalized()+w.normalized().cross(Vector3.UP)*randf_range(-.9,.9)).normalized()
	var dran:=_zug_holen()
	if d>(1.45 if dran else 3.4)+(.0 if d<6.0 else 0.0):
		var v:=_zu(p,tempo_max if d>4.0 else 3.0,1.1);if d<6.0:schau(p)
		else:_lauf_blick(v)
		return v
	schau(p)
	if dran:
		if cool<=0.0 and _taumel<=0.0 and s.unverwundbar<=0.0:aushol=.50;Spiel.hud.warnung(self)
		return Vector3.ZERO if d<1.25 else (p-global_position).normalized()*1.6
	# warten und den Spieler umkreisen
	var q:=(global_position-p);q.y=0;var tan:=q.normalized().cross(Vector3.UP)*_kreis;if randf()<dt*.25:_kreis=-_kreis
	return tan*1.1+q.normalized()*(1.2 if d<2.6 else 0.0)
var _kombi:=0;var _weich_t:=0.0;var _weich_ri:=Vector3.ZERO
func trifft(o:Object)->bool:return o is Spieler or (o is Passant and false)
func _deckung_finden(s:Spieler)->Vector3:
	var sp:=get_world_3d().direct_space_state;var m:=get_world_3d().navigation_map;var best:=Vector3.INF;var bw:=1e9
	for i in 14:
		var w:=randf()*TAU;var r:=randf_range(1.5,10.0);var p:=NavigationServer3D.map_get_closest_point(m,global_position+Vector3(cos(w)*r,0,sin(w)*r));if absf(p.y-global_position.y)>1.5:continue
		var ds:=p.distance_to(s.global_position);if ds<6.0 or ds>30.0:continue
		var zu:=not sp.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP*.7,s.brust(),1)).is_empty();var offen:=sp.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP*1.5,s.brust(),1)).is_empty()
		if not zu or not offen:continue
		var besetzt:=false
		for g in get_tree().get_nodes_in_group("gegner"):if g!=self and not g.ko and (g.global_position.distance_to(p)<1.5 or (g.get("_deck_p") as Vector3).distance_to(p)<1.5):besetzt=true
		if besetzt:continue
		var k:=p.distance_to(global_position)+absf(ds-13.0)*.35;if k<bw:bw=k;best=p
	return best
func _schiessen(dt:float,d:float)->Vector3:
	var s:=_sp();dreh_tempo=10.0;_deck_t-=dt;var v:=Vector3.ZERO;_hoch=maxf(0.0,_hoch-dt)
	if d<1.5 and s.z!=Spieler.Z.AUTO and cool<=0.0:ducken_soll=false;schlage("schlag1",schad_nah,1.4);cool=1.6;schau(s.global_position);return Vector3.ZERO
	if _deck_t<=0.0:_deck_t=randf_range(6.0,11.0);_deck_p=_deckung_finden(s);weg_ziel=Vector3.INF
	var in_deckung:=false
	if _deck_p!=Vector3.INF:
		v=_zu(_deck_p,4.2,.45);in_deckung=v==Vector3.ZERO
	elif sicht_t>1.2 or d>22.0:v=_zu(letzte,3.2,6.0 if sicht_t<1.0 else 1.5)
	elif d<7.0:v=(global_position-s.global_position).normalized()*1.6
	if v.length()>2.0 and sicht_t>.8:_lauf_blick(v)
	else:schau(s.global_position if sicht_t<1.5 else letzte)
	if in_deckung:
		ducken_soll=_hoch<=0.0
		if _hoch<=0.0 and cool<=0.0 and lade_t<=0.0:_hoch=randf_range(1.5,2.4);cool=.55;_salve=randi_range(2,4)
		if sicht_t>7.0:_deck_p=Vector3.INF;_deck_t=3.0
	else:ducken_soll=false
	if magazin<=0:
		munition=99;if lade():ducken_soll=in_deckung;_hoch=0.0
	if lade_t<=0.0 and cool<=0.0 and geduckt<.3 and _taumel<=0.0 and sieht and _schuss_t<=0.0 and _zielm>.8:
		if _salve<=0:_salve=randi_range(2,4)
		_feuer(d);_salve-=1;cool=randf_range(.26,.42) if _salve>0 else randf_range(1.0,1.9);if _salve<=0:_hoch=minf(_hoch,.25)
	return v
func _feuer(d:float)->void:
	var s:=_sp();var chance:=treff*clampf(1.25-d/38.0,.25,1.0)*(.55 if Vector3(s.velocity.x,0,s.velocity.z).length()>3.0 else 1.0)*(.6 if s.z==Spieler.Z.AUTO else 1.0);var zi:=s.brust()
	if randf()>chance:zi+=Vector3(randf_range(-1,1),randf_range(-.4,.9),randf_range(-1,1)).normalized()*randf_range(.55,1.2)
	var alt:float=WAFFEN.pistole.schaden;magazin-=1;_schuss_t=.24;var von:=muendung();var ri:=(zi-von).normalized();fig.tu("pistole_schuss",1.9,false,.02,.12);Wirkung.muendungsfeuer(von,ri);Ton.spiele3d("schuss",von,2.0,randf_range(.95,1.05),70.0);alt=schad_fern
	var h:=get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(von,von+ri*80.0,1|2|4|8,[get_rid()]));var e:Vector3=h.position if not h.is_empty() else von+ri*80.0;Wirkung.spur(von,e)
	if h.is_empty():return
	var o:Object=h.collider
	if o is Spieler:o.schaden(alt,self,"schuss",h.position)
	elif o is Fahrzeug:
		o.schaden(alt,self,"schuss",h.position);if (o as Fahrzeug).fahrer==s:s.schaden(alt*.6,self,"schuss",h.position)
	elif o is Passant or o is Gegner:pass
	else:Wirkung.einschlag(h.position,h.normal);Ton.spiele3d("einschlag",h.position,-8.0,randf_range(.9,1.2))
func _verhaften(dt:float,d:float)->Vector3:
	var s:=_sp();dreh_tempo=9.0;schau(s.global_position);ducken_soll=false
	if _ruf_t<=0.0 and d<16.0:_ruf_t=randf_range(5.0,8.0);Spiel.ruf(self,["Stehen bleiben!","Hände, wo ich sie sehen kann!","Im Namen der Stadt: Halt!"].pick_random(),2.0)
	if d<1.75 and sieht:
		if Vector3(s.velocity.x,0,s.velocity.z).length()<1.2 and s._schlag_t<=0.0:
			_fest_t+=dt;Spiel.hud.festnahme(_fest_t/2.6)
			if _fest_t>2.6:_fest_t=0.0;Spiel.verhaftet()
		else:
			_fest_t=maxf(0.0,_fest_t-dt*1.5)
			if Spiel.fahndung>=2 and cool<=0.0:aushol=0.0;schlage("schlag2",7.0,1.4);cool=1.5
		return Vector3.ZERO if d<1.1 else (s.global_position-global_position).normalized()*1.4
	_fest_t=0.0;var v:=_zu(s.global_position if sicht_t<2.5 else letzte,5.0,1.0);if d>5.0:_lauf_blick(v)
	return v
## Zur Fahrertuer laufen und den Spieler aus dem stehenden Auto ziehen
func _rausholen(dt:float)->Vector3:
	var s:=_sp();var f:=s.auto;dreh_tempo=9.0;ducken_soll=false;var q:=f.global_transform*Vector3(-float(f.d.W)-.55,0,-.2);var l:=Vector2(q.x-global_position.x,q.z-global_position.z).length()
	if _ruf_t<=0.0:_ruf_t=randf_range(4.0,7.0);Spiel.ruf(self,["Aussteigen! Sofort!","Motor aus! Hände ans Lenkrad!"].pick_random(),2.0)
	if l<1.35 or global_position.distance_to(f.global_position)<1.9:
		schau(f.global_position);_fest_t+=dt;Spiel.hud.festnahme(_fest_t/1.5);if _fest_t>1.5:_fest_t=0.0;s.aussteigen(true)
		return Vector3.ZERO
	_fest_t=0.0;var v:=_zu(q,5.2,.5);_lauf_blick(v);return v
func _fest(_dt:float)->Vector3:
	if ziel_ort!=Vector3.INF:
		var v:=_zu(ziel_ort,ziel_tempo,.35);if v==Vector3.ZERO:ziel_ort=Vector3.INF
		_lauf_blick(v);return v
	return Vector3.ZERO
var ziel_ort:=Vector3.INF;var ziel_tempo:=1.4
func gehe_zu(p:Vector3,v:=1.4)->void:a=A.FEST;ziel_ort=p;ziel_tempo=v;weg_ziel=Vector3.INF
func schaden(m:float,durch:Node3D,wie:="schlag",ort:=Vector3.ZERO)->void:
	if ko or a==A.FEST:return
	super.schaden(m,durch,wie,ort);aushol=0.0;cool=maxf(cool,.5)
	if not ko:
		Ton.stimme(self,"schmerz")
		if durch is Spieler:letzte=durch.global_position;alarm()
	if is_in_group("wache") and durch is Spieler:Spiel.vergehen("wache",global_position)
func umfallen(d:Node3D,w:String)->void:
	super.umfallen(d,w);am_zug.erase(self);if _mesh and waffe=="pistole" and not is_in_group("wache"):Spiel.fallen_lassen("munition",global_position)
	remove_from_group("aktiv")
