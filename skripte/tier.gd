class_name Tier extends Node3D
## Tiere: weiden, laufen an der Leine, picken im Hof, schwimmen und gehen Leuten aus dem Weg. Sie werden nie verletzt.
enum V {WEIDE,LEINE,WASSER,FOLGT,PFAD,RUHE}
static var _szenen:={}
var art:="";var sk:Skeleton3D;var ap:AnimationPlayer;var info:Dictionary;var gr:Array;var v:=0.0;var verhalten:=V.WEIDE;var fern:=30.0
var a:=Vector3.ZERO;var b:=Vector3.ZERO;var ziel:=Vector3.INF;var besitzer:Node3D;var pfad:PackedVector3Array=[];var tempo:=1.0;var scheu:=3.0;var ton:="";var netz:Array=[]
var _t:=0.0;var _tun:="stehen";var _n:=0;var _rest:=0.0;var _flieht:=0.0;var _sitz:=0.0;var _bell:=0.0;var _y:=0.0;var _neig:=0.0;var _seite:=1.0;var fest_y:=-999.0;var _anim:="";signal da
static func neu(n:String)->Tier:
	if not _szenen.has(n):_szenen[n]=load("res://figuren/tiere/%s.scn"%n)
	var t:=Tier.new();t.art=n;t.name="T_"+n;var w:Node3D=_szenen[n].instantiate();t.info=w.get_meta("info");t.gr=w.get_meta("groesse")
	for k in ["Skelett","Spieler"]:var q:=w.get_node(k);w.remove_child(q);q.owner=null;t.add_child(q)
	w.free();t.sk=t.get_node("Skelett");t.ap=t.get_node("Spieler");t.ap.root_node=NodePath("..");t._n=randi()%8;t._seite=1.0 if randf()<.5 else -1.0;t.add_to_group("tiere");t.tree_entered.connect(Uebergang.neu.bind(t),CONNECT_ONE_SHOT|CONNECT_DEFERRED)
	for m in t.sk.get_children():if m is MeshInstance3D:m.visibility_range_end=190.0;t.netz.append(m)
	if n.begins_with("Dog"):t.ton="hund"
	elif n.begins_with("Sheep"):t.ton="schaf"
	elif n.begins_with("Goat"):t.ton="ziege"
	elif n.begins_with("Cow"):t.ton="kuh"
	elif n.begins_with("Horse"):t.ton="pferd"
	elif n.contains("Duck") or n.contains("Goose"):t.ton="ente"
	elif n.contains("Rooster"):t.ton="hahn"
	elif n.contains("Chicken"):t.ton="huhn"
	return t
func deckung(x:float)->void:for m in netz:m.set_instance_shader_parameter("toenung",Color(1,1,1,x))
func setze(p:Vector3,d:=0.0)->void:global_position=p;rotation.y=d;_y=p.y;reset_physics_interpolation()
func kopf()->Vector3:return global_position+Vector3.UP*float(gr[3])*.9-global_basis.z*float(gr[2])*.38
func hals()->Vector3:return Vector3(0,float(gr[3])*.74,-float(gr[2])*.24)
func spiele(n:String,s:=1.0,blend:=.3)->void:
	if not info.has(n):n="stehen"
	ap.speed_scale=s;if n==_anim:return
	_anim=n;ap.play(n,blend);if n in ["stehen","grasen","picken"]:ap.seek(randf()*ap.current_animation_length)
func an_leine(p:Passant)->void:
	besitzer=p;verhalten=V.LEINE;scheu=0.0;setze(p.global_position+p.global_basis*Vector3(.75,0,-.5),p.rotation.y);Requisit.seil(p.fig,"R","leine_hund",self,Vector3.INF,hals(),Vector3(0,0,-.02))
	Spiel.punkt(self,"Streicheln",streicheln,1.7,func():return Spiel.fahndung==0 and verhalten==V.LEINE,-.2);tree_exiting.connect(_punkt_weg)
func _punkt_weg()->void:
	for d in Spiel.punkte.duplicate():if d.get("node",null)==self:Spiel.punkt_weg(d)
func streicheln()->void:
	var s:=Spiel.spieler;s.fig.tu("greifen",.8);_sitz=5.0;laut(-4.0,1.1)
	if besitzer is Passant and is_instance_valid(besitzer):besitzer._warte=4.0;besitzer.schau(s.global_position);Spiel.ruf(besitzer,["Der mag dich. Der mag sonst nur Leberwurst.","Vorsicht, der sabbert vor Freude.","Er heißt Kapitän. Er hört auf nichts, aber mit Würde.","Na, da hast du einen Freund fürs Leben. Oder bis zur nächsten Laterne.","Sie ist acht. In Hundejahren ist sie Bürgermeisterin."][randi()%5],3.6)
func laut(db:=-6.0,h:=1.0)->void:if ton!="":Ton.spiele3d("t_"+ton,global_position+Vector3.UP*.5,db,h*randf_range(.92,1.08),60.0)
func _boden(x:float,z:float)->float:
	if verhalten==V.WASSER:return -.02+.03*sin(Time.get_ticks_msec()*.0013+x)
	return fest_y if fest_y>-900.0 else Welt.aktuell.boden_y(x,z)
func erschrecke(vor:Vector3)->void:
	if verhalten in [V.LEINE,V.PFAD,V.FOLGT] or _flieht>0.0:return
	_flieht=randf_range(3.0,5.0);var d:=global_position-vor;d.y=0;d=d.normalized().rotated(Vector3.UP,randf_range(-.5,.5));var w:=global_position+d*randf_range(8,16)*(1.0 if gr[3]>.5 else .45);ziel=_rein(w);if randf()<.5:laut(-5.0)
func _rein(p:Vector3)->Vector3:
	if verhalten in [V.WEIDE,V.WASSER] and a!=b:p.x=clampf(p.x,minf(a.x,b.x),maxf(a.x,b.x));p.z=clampf(p.z,minf(a.z,b.z),maxf(a.z,b.z))
	return p
func _physics_process(dt:float)->void:
	_n+=1
	if _n%12==0:var c:=get_viewport().get_camera_3d();if c:fern=c.global_position.distance_to(global_position)
	if fern>70.0:
		if _n%3!=0:return
		dt*=3.0
	_t-=dt;_flieht-=dt;_bell-=dt;var soll:=0.0;var z:=Vector3.INF;var sp:=Spiel.spieler;var p:=global_position
	match verhalten:
		V.LEINE:
			if not is_instance_valid(besitzer):queue_free();return
			var m:=besitzer as Passant;var vo:=Vector3(-sin(m.rotation.y),0,-cos(m.rotation.y));z=m.global_position+vo.cross(Vector3.UP)*.78+vo*(.55 if m.v>.2 else .35);var d:=z-p;d.y=0;soll=clampf(m.v+d.length()*1.6-.25,0.0,3.4) if d.length()>(.18 if m.v>.2 else .7) else 0.0
			if m.v<.1 and soll==0.0:_sitz+=dt
			elif _sitz<4.0 or m.v>.2:_sitz=0.0
			if m.ko or m.t==Passant.T.FLIEHT:soll=minf(soll*1.4,4.5)
		V.FOLGT:
			if is_instance_valid(besitzer):
				z=besitzer.global_position+(p-besitzer.global_position).normalized()*1.5;var d:=z-p;d.y=0;soll=clampf(d.length()*1.3,0.0,6.2) if d.length()>.9 else 0.0;_sitz=_sitz+dt if soll==0.0 else 0.0
		V.PFAD:
			if pfad.size()>0:
				z=pfad[0];soll=tempo;if Vector2(z.x-p.x,z.z-p.z).length()<.5:pfad.remove_at(0);if pfad.is_empty():soll=0.0;da.emit()
		V.RUHE:pass
		_:
			if ziel!=Vector3.INF:
				z=ziel;soll=(float(info.laufen.tempo)*1.55 if info.has("laufen") else 1.2) if _flieht>0.0 else float(info.gehen.tempo if info.has("gehen") else .5)*.85
				if verhalten==V.WASSER:soll=.45 if _flieht<=0.0 else 1.4
				if Vector2(z.x-p.x,z.z-p.z).length()<.6 or _t<-14.0:ziel=Vector3.INF;soll=0.0;_t=randf_range(5.0,20.0);_flieht=0.0;_tun=["grasen","grasen","stehen"][randi()%3] if info.has("grasen") else (["picken","picken","stehen"][randi()%3] if info.has("picken") else "stehen")
			elif _t<=0.0:
				_t=8.0;var w:=randf_range(2.0,9.0)*(1.0 if gr[3]>.5 else .35);var d:=randf()*TAU;ziel=_rein(p+Vector3(sin(d)*w,0,cos(d)*w));if fern<45.0 and randf()<.25:laut()
			if sp and _flieht<=0.0 and _n%8==0 and scheu>0.0:
				var e:=sp.global_position.distance_to(p);if e<scheu*(.55 if sp.velocity.length()<1.8 else 1.0):erschrecke(sp.global_position)
	if soll>0.0 and z!=Vector3.INF:
		var d:=z-p;d.y=0;var ri:=atan2(-d.x,-d.z);var ab:=angle_difference(rotation.y,ri);rotation.y+=clampf(ab,-dt*(4.5 if gr[3]<.9 else 2.6),dt*(4.5 if gr[3]<.9 else 2.6));soll*=clampf(1.25-absf(ab)*.55,.18,1.0);_sitz=0.0
	v=move_toward(v,soll,dt*(3.5 if soll>v else 5.0))
	if v>.01:
		var np:=p+Vector3(-sin(rotation.y),0,-cos(rotation.y))*v*dt;_y=_boden(np.x,np.z);np.y=lerpf(p.y,_y,1.0-exp(-dt*12.0));global_position=np
		if gr[2]>.8 and _n%3==0 and verhalten!=V.WASSER:
			var f:=Vector3(-sin(rotation.y),0,-cos(rotation.y))*float(gr[2])*.3;_neig=atan2(_boden(np.x+f.x,np.z+f.z)-_boden(np.x-f.x,np.z-f.z),float(gr[2])*.6)
		rotation.x=lerpf(rotation.x,_neig,1.0-exp(-dt*6.0))
	elif verhalten==V.WASSER:global_position.y=_boden(p.x,p.z)
	_bewege()
	if verhalten==V.LEINE and _bell<=0.0 and _n%20==0:
		_bell=randf_range(14.0,60.0);if fern<40.0:
			for o in Spiel.leute.nahe(p,7.0):if is_instance_valid(o) and o.hund and o.hund!=self:laut(-5.0);_bell=6.0;break
func _bewege()->void:
	if verhalten==V.WASSER and info.has("schwimmen"):spiele("schwimmen",clampf(.5+v*1.4,.5,2.2));return
	if v>.08:
		var lg:=float(info.gehen.tempo);var ll:=float(info.laufen.tempo) if info.has("laufen") else 9.0
		if v>(lg*1.35+ll*.25) and info.has("laufen"):spiele("laufen",v/ll)
		else:spiele("gehen",v/lg)
	elif _sitz>2.6 and info.has("sitzen"):spiele("sitzen",1.0,.5)
	else:spiele(_tun if verhalten==V.WEIDE else "stehen",1.0,.4)
func _process(dt:float)->void:
	_rest+=dt;var alle:=1 if fern<16.0 else (2 if fern<34.0 else (4 if fern<80.0 else 10))
	if (Engine.get_process_frames()+int(get_instance_id()&7))%alle!=0:return
	ap.advance(_rest);_rest=0.0
