class_name Kamera extends Node3D
## Verfolgerkamera mit Schulterblick, Fahrzeugkamera, Regie fuer Gespraeche und Fahrten
enum M {FOLGEN,AUTO,REGIE,FLUG}
var modus:=M.FOLGEN
var c:Camera3D
var ziel:Node3D                 # Spieler oder Fahrzeug
var gier:=0.0;var neig:=-.12
var dreh_punkt:=Vector3.ZERO
var hoehe:=1.55;var weite:=2.9;var seite:=.36;var fov:=60.0
var _w:=2.9;var _f:=60.0;var _s:=.36;var _h:=1.55
var zielen:=false;var geduckt:=false;var schnell:=false;var deckung:=Vector3.ZERO
var schulter:=1.0
var _ruck:=0.0;var _t:=0.0;var _ohne:=0.0
var anpassung:=1.0;var _ap:=1.0;var _apt:=0.0
var regie_p:=Vector3.ZERO;var regie_z:=Vector3.ZERO;var regie_f:=45.0;var _rp:=Vector3.ZERO;var _rz:=Vector3.ZERO;var _regie_weich:=0.0
var flug:Array=[];var _flug_t:=0.0;var flug_dauer:=12.0
var auto_v:=0.0;var _nah:=2.9;var _eng:=0.0;var _an_tuer:=false;var _tuer_t:=0.0
var rundum:=0.0;var _nw:=0.0
var _optik:=CameraAttributesPractical.new();var _schritt:=0.0;var _lauf:=0.0;var _schraeg:=0.0;var _sack:=0.0;var _sack_v:=0.0;var _gier_alt:=0.0
func _ready()->void:
	process_priority=50;physics_interpolation_mode=Node.PHYSICS_INTERPOLATION_MODE_OFF
	c=Camera3D.new();c.near=.07;c.far=2600.0;c.fov=fov;add_child(c);c.make_current();_optik.dof_blur_amount=.055;c.attributes=_optik
	var h:=AudioListener3D.new();c.add_child(h);h.make_current()
func ruck(s:float)->void:_ruck=minf(1.0,_ruck+s)
func vorn()->Vector3:return -c.global_basis.z
func flach()->Vector3:return Vector3(-sin(gier),0,-cos(gier))
func setze(z:Node3D,g:float)->void:ziel=z;gier=g;neig=-.10;dreh_punkt=z.global_position+Vector3.UP*hoehe;_w=weite;modus=M.FOLGEN
## Sofort oder weich auf eine feste Einstellung schalten
func zeige(p:Vector3,z:Vector3,f:=42.0,weich:=0.0)->void:
	if modus!=M.REGIE or weich<=0.0:
		_rp=p if weich<=0.0 else c.global_position;_rz=z if weich<=0.0 else c.global_position+vorn()*4.0
	regie_p=p;regie_z=z;regie_f=f;_regie_weich=weich;modus=M.REGIE
func frei()->void:
	if modus==M.REGIE or modus==M.FLUG:modus=M.AUTO if ziel is Fahrzeug else M.FOLGEN
func _kugel(von:Vector3,nach:Vector3,r:float,aus:Array[RID])->float:
	var q:=PhysicsShapeQueryParameters3D.new();var s:=SphereShape3D.new();s.radius=r;q.shape=s;q.transform=Transform3D(Basis(),von);q.motion=nach-von;q.collision_mask=1|8;q.exclude=aus
	var e:=get_world_3d().direct_space_state.cast_motion(q);return e[0] if e.size()>0 else 1.0
func _process(dt:float)->void:
	dt=minf(dt,.1);_t+=dt
	match modus:
		M.REGIE:_regie(dt)
		M.FLUG:_fliegen(dt)
		M.AUTO:_fahrt(dt)
		_:_folgen(dt)
	var nw:=.3 if modus==M.REGIE or modus==M.FLUG else (.40 if zielen else .58)
	_figur_weg(dt)
	if nw!=_nw:_nw=nw;RenderingServer.global_shader_parameter_set("nah_weg",nw)
	if modus==M.FOLGEN or modus==M.AUTO:_koerpergefuehl(dt)
	_schaerfe()
	if _ruck>.001:
		var k:=_ruck*_ruck*Einstellungen.wackeln;c.rotate_object_local(Vector3.RIGHT,sin(_t*47.0)*.022*k);c.rotate_object_local(Vector3.UP,sin(_t*39.0+1.3)*.022*k);c.rotate_object_local(Vector3.BACK,sin(_t*31.0+2.1)*.03*k);_ruck=maxf(0.0,_ruck-dt*1.9)
	_auge(dt)
## Steht die Kamera in engen Raeumen fast in der Spielfigur, blendet diese als Ganzes kurz aus: keine schwebenden Reste
var _fw:=false;var _fa:=1.0
func _figur_weg(dt:float)->void:
	var s:=Spiel.spieler;if s==null or s.fig==null:return
	var d:=9.0
	if ziel==s and modus==M.FOLGEN and s.z!=Spieler.Z.KO:var o:=s.get_global_transform_interpolated().origin;d=c.global_position.distance_to(Geometry3D.get_closest_point_to_segment(c.global_position,o+Vector3.UP*.3,o+Vector3.UP*1.6))
	if _fw:_fw=d<(.74 if zielen else .98)
	else:_fw=d<(.60 if zielen else .84)
	var a:=move_toward(_fa,0.0 if _fw else 1.0,dt*7.0);if a==_fa and (a>=1.0 or Engine.get_process_frames()%8!=0):return   # ausgeblendet ab und zu nachfassen: Waffe oder Figur koennten gewechselt haben
	_fa=a;s.fig.deckung(a)
	for m in s.traglast():Uebergang.nah_menge(m,a)
## Landung: Die Kamera sackt kurz durch
func sacke(tempo:float)->void:_sack_v-=clampf((tempo-2.5)*.16,0.0,1.1)
## Feine Bewegung aus dem Koerper heraus: Schritte beim Rennen, Neigung in Kurven, Nachgeben beim Landen
func _koerpergefuehl(dt:float)->void:
	var st:=Einstellungen.wackeln;if st<=0.0 or ziel==null:return
	var soll_lauf:=0.0;var soll_schraeg:=0.0;var dg:=wrapf(gier-_gier_alt,-PI,PI)/maxf(dt,.001);_gier_alt=gier
	if modus==M.AUTO:soll_schraeg=clampf(-dg*auto_v*.0012,-.03,.03);_lauf=0.0
	elif ziel is Spieler:
		var s:=ziel as Spieler;var v:=Vector2(s.velocity.x,s.velocity.z).length() if s.is_on_floor() else 0.0;soll_lauf=smoothstep(1.0,6.0,v)*(.2 if zielen else 1.0);_schritt=fmod(_schritt+v*dt*2.1,TAU*2.0)
		soll_schraeg=clampf(-s.velocity.dot(c.global_basis.x)*.0022-dg*v*.0006,-.018,.018)*(.3 if zielen else 1.0)
	_lauf=lerpf(_lauf,soll_lauf,1.0-exp(-dt*5.0));_schraeg=lerpf(_schraeg,soll_schraeg,1.0-exp(-dt*4.0))
	_sack_v+=(-_sack*150.0-_sack_v*17.0)*dt;_sack=clampf(_sack+_sack_v*dt,-.2,.05)
	c.translate_object_local(Vector3(cos(_schritt*.5)*.011*_lauf,sin(_schritt)*.016*_lauf+_sack,0.0)*st);c.rotate_object_local(Vector3.BACK,(_schraeg+cos(_schritt*.5)*.0022*_lauf)*st)
## In Gespraechen und Zwischenszenen ist nur das Gesicht scharf, wie bei einer Filmkamera
func _schaerfe()->void:
	var an:=modus==M.REGIE and Einstellungen.unschaerfe and Einstellungen.stufe>0 and Einstellungen.ist_forward();var e:=_rp.distance_to(_rz);an=an and e<9.0
	if _optik.dof_blur_far_enabled!=an:_optik.dof_blur_far_enabled=an;_optik.dof_blur_near_enabled=an
	if an:_optik.dof_blur_far_distance=e*1.25+.35;_optik.dof_blur_far_transition=e*1.8+2.0;_optik.dof_blur_near_distance=e*.62;_optik.dof_blur_near_transition=e*.35
func _eingabe(dt:float)->void:
	var b:=Eingabe.blick(dt)*(.55 if zielen else 1.0)
	if b.length()>.0002:_ohne=0.0
	else:_ohne+=dt
	gier=wrapf(gier-b.x,-PI,PI);neig=clampf(neig+(b.y if Einstellungen.invertiert else -b.y),-1.15,.95)
func _folgen(dt:float)->void:
	if ziel==null:return
	_eingabe(dt)
	var tp:=ziel.get_global_transform_interpolated().origin
	var h:=1.02 if geduckt else 1.55;_h=lerpf(_h,h,1.0-exp(-dt*8.0))
	var p:=tp+Vector3.UP*_h
	dreh_punkt.x=lerpf(dreh_punkt.x,p.x,1.0-exp(-dt*22.0));dreh_punkt.z=lerpf(dreh_punkt.z,p.z,1.0-exp(-dt*22.0));dreh_punkt.y=lerpf(dreh_punkt.y,p.y,1.0-exp(-dt*11.0))
	if dreh_punkt.distance_to(p)>3.0:dreh_punkt=p
	_tuer_t-=dt
	if _tuer_t<=0.0:
		_tuer_t=.08;_an_tuer=false
		for t:Tuer in Spiel.tueren:
			var o:=t.mitte()-tp;if absf(o.y)<1.5 and o.x*o.x+o.z*o.z<6.3 and not t.gesperrt():_an_tuer=true;break
	_eng=move_toward(_eng,1.0 if _an_tuer and not zielen else 0.0,dt*3.2);var w:=1.35 if zielen else (3.5 if schnell else weite);var innen:=Welt.aktuell!=null and not Welt.aktuell.raum_bei(tp).is_empty();if innen and not zielen:w=minf(w,2.1)
	w=lerpf(w,minf(w,1.75),_eng)
	var s:=.52 if zielen else (.22 if schnell else seite);s*=1.0-_eng;var f:=46.0 if zielen else (68.0 if schnell else (66.0 if innen else fov))
	_w=lerpf(_w,w,1.0-exp(-dt*(10.0 if zielen else 5.0)));_s=lerpf(_s,s*schulter,1.0-exp(-dt*8.0));_f=lerpf(_f,f,1.0-exp(-dt*8.0))
	# Beim Laufen mit dem Controller dreht die Kamera sanft mit
	if (Eingabe.controller or (ziel is Spieler and ziel.z==Spieler.Z.RAD)) and _ohne>.9 and not zielen and ziel is Spieler:
		var v:Vector3=(ziel as Spieler).velocity;v.y=0
		if v.length()>1.2:
			var d:=wrapf(atan2(-v.x,-v.z)-gier,-PI,PI)
			if absf(d)<2.4:gier+=d*dt*.85*minf(1.0,_ohne-.9);neig=lerpf(neig,-.10,dt*.5)
	var b:=Basis(Vector3.UP,gier)*Basis(Vector3.RIGHT,neig);var aus:Array[RID]=[]
	if ziel is CollisionObject3D:aus.append((ziel as CollisionObject3D).get_rid())
	var schul:=dreh_punkt+b.x*_s;var a:=_kugel(dreh_punkt,schul,.16,aus);schul=dreh_punkt+b.x*_s*a
	var hin:=schul+b.z*_w+Vector3.UP*.10;var e:=_kugel(schul,hin,.16,aus)
	# Hindernis: zuegig, aber nicht in einem einzigen Bild heranholen
	var frei_:=maxf(_w*e,.45);_nah=minf(_nah,_w);_nah=lerpf(_nah,frei_,1.0-exp(-dt*(24.0 if frei_<_nah else 4.5)))
	if e<1.0 or _nah<_w-.02:hin=schul+(hin-schul)*(_nah/maxf(_w,.01))
	c.global_transform=Transform3D(b,hin);c.fov=_f
func _fahrt(dt:float)->void:
	if ziel==null:return
	_eingabe(dt)
	var t:=ziel.get_global_transform_interpolated();var vor:=-t.basis.z;var tg:=atan2(-vor.x,-vor.z)
	if _ohne>1.1 and auto_v>1.5 and not zielen:gier=lerp_angle(gier,tg,1.0-exp(-dt*2.6*minf(1.0,_ohne-1.1)));neig=lerpf(neig,-.17,1.0-exp(-dt*1.4))
	neig=clampf(neig,-1.1,.35)
	var p:=t.origin+Vector3.UP*1.45;dreh_punkt=dreh_punkt.lerp(p,1.0-exp(-dt*16.0))
	if dreh_punkt.distance_to(p)>5.0:dreh_punkt=p
	_w=lerpf(_w,3.9 if zielen else 5.2+clampf(auto_v*.045,0.0,1.6),1.0-exp(-dt*(7.0 if zielen else 3.0)));_f=lerpf(_f,50.0 if zielen else 60.0+clampf(auto_v*.55,0.0,16.0),1.0-exp(-dt*(7.0 if zielen else 3.0)));_s=lerpf(_s,-.75 if zielen else 0.0,1.0-exp(-dt*7.0))
	var b:=Basis(Vector3.UP,gier)*Basis(Vector3.RIGHT,neig);var aus:Array[RID]=[(ziel as CollisionObject3D).get_rid()];var hin:=dreh_punkt+b.z*_w+b.x*_s+(b.y*.35 if zielen else Vector3.ZERO);var e:=_kugel(dreh_punkt,hin,.22,aus)
	if e<1.0:hin=dreh_punkt+(hin-dreh_punkt)*e
	c.global_transform=Transform3D(b,hin);c.fov=_f
func _regie(dt:float)->void:
	if _regie_weich>0.0:var k:=1.0-exp(-dt*3.2/_regie_weich);_rp=_rp.lerp(regie_p,k);_rz=_rz.lerp(regie_z,k);c.fov=lerpf(c.fov,regie_f,k)
	else:_rp=regie_p;_rz=regie_z;c.fov=regie_f
	var hauch:=Vector3(sin(_t*.61)*.012,sin(_t*.83+1.0)*.010,sin(_t*.47+2.0)*.012);c.global_position=_rp+hauch
	if _rp.distance_to(_rz)>.05:c.look_at(_rz+hauch*.4,Vector3.UP)
## Kamerafahrt durch eine Liste von [Ort, Ziel]; wird fuer Menue, Vorspann und Messung benutzt
func fliege(l:Array,dauer:float)->void:flug=l;flug_dauer=dauer;_flug_t=0.0;modus=M.FLUG
func _fliegen(dt:float)->void:
	_flug_t+=dt;var n:=flug.size();if n<2:return
	var u:=clampf(_flug_t/flug_dauer,0.0,1.0)*(n-1);var i:=mini(int(u),n-2);var f:=u-i;var g:=func(k:int,j:int)->Vector3:return flug[clampi(k,0,n-1)][j]
	var p:Vector3=(g.call(i,0) as Vector3).cubic_interpolate(g.call(i+1,0),g.call(i-1,0),g.call(i+2,0),f);var z:Vector3=(g.call(i,1) as Vector3).cubic_interpolate(g.call(i+1,1),g.call(i-1,1),g.call(i+2,1),f)
	c.global_position=p;c.fov=58.0;if p.distance_to(z)>.05:c.look_at(z,Vector3.UP)
func flug_fertig()->bool:return _flug_t>=flug_dauer
## Augenanpassung: im Schatten und in Raeumen etwas heller, wie beim menschlichen Auge
func _auge(dt:float)->void:
	_apt-=dt
	if _apt<=0.0 and Welt.aktuell and Welt.aktuell.bereit:
		_apt=.12;var p:=c.global_position;var innen:=not Welt.aktuell.raum_bei(p).is_empty()
		if innen:_ap=clampf(7.5/Zeit.belichtung,.25,6.0)
		else:
			var sonne:=0.0;var r:=Zeit.sonne_ri
			if r.y>.01:
				var sp:=get_world_3d().direct_space_state;var f:=-c.global_basis.z;f.y=0;f=f.normalized() if f.length()>.01 else Vector3.FORWARD
				for x in [Vector3.UP*.4,f*7.0+Vector3.UP*.6,f*16.0+f.cross(Vector3.UP)*5.0+Vector3.UP*1.2,f*16.0-f.cross(Vector3.UP)*5.0+Vector3.UP*1.2]:
					var q:=PhysicsRayQueryParameters3D.create(p+x,p+x+r*150.0,1);if sp.intersect_ray(q).is_empty():sonne+=.25
			else:sonne=.6
			_ap=lerpf(lerpf(1.42,2.2,smoothstep(.05,.45,r.y)),.98,sonne);_ap/=1.0+1.15*maxf(Welt.aktuell.licht_nah-.18,0.0)*clampf(Zeit.lampen*9.0,0.0,1.0)
	anpassung=lerpf(anpassung,_ap,1.0-exp(-dt*1.8));Zeit.anpassung=anpassung
