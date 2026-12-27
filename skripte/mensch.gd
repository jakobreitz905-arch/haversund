class_name Mensch extends CharacterBody3D
## Gemeinsame Grundlage fuer Spieler, Gegner und Wache: Koerper, Leben, Treffer, Waffen, Schritte, Stufen
signal getroffen(durch:Node3D,art:String)
signal ko_gegangen
const SCHWERE:=13.5
## Schusswaffen haben ein Magazin. mun: Vorrat, aus dem nachgeladen wird; kugeln: je Schuss; streu: feste Streuung; stoss: Rueckstoss der Kamera
const WAFFEN:={
	"faust":{"name":"Fäuste","schaden":22.0,"weite":1.35,"info":"Immer dabei. Drei Schläge ergeben einen Tritt."},
	"brecheisen":{"name":"Brecheisen","schaden":46.0,"weite":1.75,"preis":35,"info":"Schwer und zuverlässig. Öffnet Kisten und Gespräche."},
	"schlagholz":{"name":"Schlagholz","schaden":38.0,"weite":2.05,"preis":45,"info":"Lange Reichweite, wirft Gegner weiter zurück."},
	"pistole":{"name":"Pistole","schaden":34.0,"weite":70.0,"magazin":12,"takt":.24,"mun":"kugel","kugeln":1,"streu":0.0,"stoss":1.0,"preis":160,"info":"Zwölf Schuss, schnell und genau."},
	"revolver":{"name":"Revolver","schaden":66.0,"weite":80.0,"magazin":6,"takt":.52,"mun":"kugel","kugeln":1,"streu":0.0,"stoss":2.2,"preis":320,"info":"Sechs Schuss mit doppelter Wucht. Nutzt dieselben Patronen wie die Pistole."},
	"flinte":{"name":"Doppelflinte","schaden":17.0,"weite":26.0,"magazin":2,"takt":.42,"mun":"schrot","kugeln":8,"streu":.052,"stoss":3.4,"preis":480,"info":"Zwei Läufe, acht Kugeln je Schuss. Aus der Nähe verheerend, auf Abstand nutzlos."},
	"leuchtpistole":{"name":"Leuchtpistole","schaden":30.0,"weite":60.0,"magazin":1,"takt":.6,"mun":"leucht","kugeln":1,"streu":.006,"stoss":1.6,"preis":210,"info":"Ein Schuss, sehr hell. Blendet Gegner im Umkreis und setzt Autos in Brand."}}
const PATRONEN:={"kugel":{"name":"Patronen","zahl":12,"preis":15},"schrot":{"name":"Schrotpatronen","zahl":8,"preis":18},"leucht":{"name":"Leuchtkugeln","zahl":3,"preis":16}}
var fig:Figur
var leben:=100.0;var leben_max:=100.0;var ko:=false
var waffe:="faust";var magazin:=12;var munition:=0
var _mesh:Node3D;var kaps:CollisionShape3D;var kform:CapsuleShape3D
var _schritt:=0.0;var _sy:=0.0;var _boden_zeit:=0.0;var _schuss_t:=0.0;var _taumel:=0.0;var _schlag_t:=0.0;var _schlag:={};var lade_t:=0.0
var ziel_blick:=0.0            # Winkel, zu dem sich der Koerper dreht
var dreh_tempo:=10.0
var geduckt:=0.0;var ducken_soll:=false
var schrei_t:=0.0
func koerper_bauen(modell:String,schicht:=2)->void:
	collision_layer=schicht;collision_mask=1|2|4|8;floor_snap_length=.34;floor_max_angle=deg_to_rad(52);safe_margin=.02;wall_min_slide_angle=deg_to_rad(8)
	kform=CapsuleShape3D.new();kform.radius=.27;kform.height=1.76;kaps=CollisionShape3D.new();kaps.shape=kform;kaps.position.y=.88;add_child(kaps)
	figur_setzen(modell)
func figur_setzen(modell:String)->void:
	if fig:fig.queue_free()
	fig=Figur.neu(modell,true);add_child(fig);var w:=waffe;waffe="";_mesh=null;waffe_nehmen(w)
func brust()->Vector3:return global_position+Vector3.UP*lerpf(1.28,.72,geduckt)
func kopf()->Vector3:return global_position+Vector3.UP*lerpf(1.62,1.02,geduckt)
func vorn()->Vector3:return -global_basis.z
func waffe_nehmen(n:String)->void:
	if n==waffe:return
	waffe=n;lade_t=0.0;if _mesh:_mesh.queue_free();_mesh=null
	if n=="faust" or fig==null:return
	var m:=MeshInstance3D.new();m.mesh=load("res://stadt/vorlagen/%s.res"%n);m.visibility_range_end=45.0;_mesh=m;fig.hand("R").add_child(m);if is_in_group("spieler"):Uebergang.kamera_nah(m)
	if WAFFEN[n].has("magazin"):m.transform=Transform3D(Basis(Vector3.UP,PI)*Basis(Vector3.RIGHT,.23),Vector3(0,.035,-.005))
	else:m.transform=Transform3D(Basis(Vector3.RIGHT,-.25),Vector3(0,.02,0))
func schusswaffe()->bool:return WAFFEN[waffe].has("magazin")
# Gegner tragen nur die Pistole; die Spielfigur fuehrt fuer jede Waffe eigene Bestaende (spieler.gd)
func mag()->int:return magazin
func mag_setze(n:int)->void:magazin=n
func mag_max()->int:return int(WAFFEN[waffe].get("magazin",0))
func vorrat()->int:return munition
func vorrat_setze(n:int)->void:munition=n
func ladezeit()->float:return 1.0
func waffen_schaden()->float:return float(WAFFEN[waffe].schaden)
func muendung()->Vector3:
	if _mesh and schusswaffe():return _mesh.global_transform*Vector3(0,.04,.43 if waffe=="flinte" else .17)
	return brust()+vorn()*.4
func laerm(weite:float)->void:Spiel.laerm.emit(global_position,weite,self)
# ---- Bewegung ------------------------------------------------------------
func hoehe_setzen(d:float)->void:
	geduckt=d;kform.height=lerpf(1.76,1.12,d);kaps.position.y=kform.height*.5
func kopffrei()->bool:
	var q:=PhysicsRayQueryParameters3D.create(global_position+Vector3.UP*.6,global_position+Vector3.UP*1.78,1,[get_rid()]);return get_world_3d().direct_space_state.intersect_ray(q).is_empty()
## Klettert Bordsteine und Treppenstufen hoch, die Figur folgt weich
func stufe(dt:float)->void:
	var h:=Vector3(velocity.x,0,velocity.z)*dt
	if h.length()<.0008 or not is_on_floor():return
	var ri:=h.normalized();var t:=global_transform
	if not test_move(t,ri*maxf(h.length(),.04)):return
	var hoch:=Vector3.UP*.38;var r:=KinematicCollision3D.new()
	if test_move(t,hoch,r):hoch=r.get_travel()
	t.origin+=hoch;var vor:=ri*maxf(h.length(),.10)
	if test_move(t,vor):return
	t.origin+=vor
	if test_move(t,-hoch,r) and r.get_normal().y>.6:
		var dy:=hoch.y+r.get_travel().y
		if dy>.015 and dy<.38:
			var p:=global_position+Vector3.UP*(dy+.004)+ri*h.length();_sy-=p.y-global_position.y;global_position=p
func bewege(dt:float)->void:
	var war:=is_on_floor();var y0:=global_position.y
	if war:stufe(dt)
	move_and_slide()
	if war and is_on_floor():
		var dy:=global_position.y-y0-0.0
		if absf(dy)>.05 and absf(dy)<.4 and _sy==0.0:_sy=-dy*.8
	_sy=lerpf(_sy,0.0,1.0-exp(-dt*13.0));if absf(_sy)<.002:_sy=0.0
	if fig:fig.position.y=_sy
	# Kisten und Leichtes anschieben
	for i in get_slide_collision_count():
		var k:=get_slide_collision(i);var b:=k.get_collider() as RigidBody3D
		if b and not (b is Fahrzeug):b.apply_impulse(-k.get_normal()*.6*b.mass*dt*8.0,k.get_position()-b.global_position)
var _dreh_v:=0.0
## Drehen mit Schwung: anlaufen, hoechstens so schnell wie ein Mensch, weich auslaufen
func dreh(dt:float)->void:
	var flink:=dreh_tempo>=16.0;var d:=angle_difference(rotation.y,ziel_blick);var soll:=clampf(d*dreh_tempo,-(30.0 if flink else 12.5),30.0 if flink else 12.5)
	_dreh_v=move_toward(_dreh_v,soll,(420.0 if flink or absf(soll)<absf(_dreh_v) or soll*_dreh_v<0.0 else 95.0)*dt)
	if d*_dreh_v>0.0 and absf(_dreh_v*dt)>=absf(d):rotation.y=ziel_blick;_dreh_v=0.0
	else:rotation.y=wrapf(rotation.y+_dreh_v*dt,-PI,PI)
func schau(p:Vector3)->void:var d:=p-global_position;if Vector2(d.x,d.z).length()>.05:ziel_blick=atan2(-d.x,-d.z)
func schritte(dt:float,v:float)->void:
	if not is_on_floor() or v<.5:_schritt=.6;return
	_schritt+=dt*v
	var l:=.72 if v<2.0 else (1.05 if v<4.4 else 1.5)
	if _schritt>l:
		_schritt=0.0;var a:=Welt.aktuell.bodenart(global_position.x,global_position.z) if Welt.aktuell else 2;var innen:=Welt.aktuell and not Welt.aktuell.raum_bei(global_position).is_empty()
		Ton.schritt(global_position,a,innen,clampf(v/6.0,.18,1.0)*(.35 if geduckt>.5 else 1.0))
		if self is Spieler and v>2.0 and not innen and Zeit.nass>.55:Wirkung.pfuetze(global_position+vorn()*.12+Vector3.UP*.03,clampf(v/6.0,.3,1.0)*Zeit.nass)
# ---- Schaden -------------------------------------------------------------
func schaden(m:float,durch:Node3D,art:="schlag",ort:=Vector3.ZERO)->void:
	if ko:return
	leben-=m;getroffen.emit(durch,art);fig.blitz();_wucht=_stossrichtung(durch,ort)*clampf(m/30.0,.35,1.6);_wucht_ort=ort
	if art!="sturz":fig.koerper.stoss(_wucht,clampf(m/45.0,.3,1.0),0.0 if art=="auto" else (1.0 if randf()<.5 else -1.0)*.8)
	if leben<=0.0:leben=0.0;umfallen(durch,art);return
	if art!="sturz" and _taumel<=0.0:
		_taumel=.42 if art=="schlag" else .22;fig.tu("treffer2" if randf()<.5 else "treffer1",1.15)
		if art=="schlag" and durch:var d:=global_position-durch.global_position;d.y=0;velocity+=d.normalized()*1.6
var _wucht:=Vector3.ZERO;var _wucht_ort:=Vector3.ZERO
func _stossrichtung(durch:Node3D,ort:Vector3)->Vector3:
	var d:=vorn()*-1.0
	if durch and is_instance_valid(durch):d=global_position-durch.global_position
	elif ort!=Vector3.ZERO:d=global_position-ort
	d.y=0;return d.normalized() if d.length()>.05 else Vector3.BACK
func umfallen(_durch:Node3D,_art:String)->void:
	ko=true;_schlag={};var v0:=velocity;velocity=Vector3.ZERO;fig.ziele(0.0,0.0);fig.brich_ab();fig.zustand("tod",.12);fig.koerper.faust_menge=0.0
	if _durch is Fahrzeug:v0=(_durch as Fahrzeug)._alt_v*.75+Vector3.UP*clampf((_durch as Fahrzeug)._alt_v.length()*.16,.5,2.8)
	elif _art=="explosion":v0=_wucht*5.0+Vector3.UP*3.6
	Puppe.los(fig,v0,_wucht*({"schuss":46.0,"schlag":62.0}.get(_art,40.0))+Vector3.UP*8.0,_wucht_ort);collision_layer=0;fig.koerper.spricht=false;fig.koerper.blick_ziel=Vector3.INF;fig.koerper.ziel_menge=0.0;ko_gegangen.emit()
	Ton.stimme(self,"ko")
# ---- Nahkampf ------------------------------------------------------------
## art: schlag1, schlag2, hieb. Der Treffer faellt zeitlich passend zur Bewegung
const SCHLAEGE:={"schlag1":{"t":.20,"tempo":1.35,"ende":.46,"glied":"L Hand","hoehe":1.42},"schlag2":{"t":.28,"tempo":1.30,"ende":.62,"glied":"R Hand","hoehe":1.50},"hieb":{"t":.27,"tempo":1.55,"ende":.80,"ab":.12,"glied":"","hoehe":1.3},"tritt":{"t":.30,"tempo":2.05,"ende":.72,"glied":"R Foot","hoehe":.98}}
var _opfer:Node3D=null;var _faust_t:=9.0
func schlage(art:String,schad:float,weite:float,opfer:Node3D=null)->void:
	var d:Dictionary=SCHLAEGE[art];var steht:=is_on_floor() and Vector2(velocity.x,velocity.z).length()<3.4 and geduckt<.3
	fig.tu("kick" if art=="tritt" else art,d.tempo,art=="tritt" or steht,float(d.get("ab",0.0)));_schlag={"t":float(d.t),"schad":schad,"weite":weite,"art":art};_schlag_t=float(d.ende);_opfer=opfer;_faust_t=-float(d.t);fig.koerper.faust_seite=d.glied;Ton.spiele3d("wusch",brust(),-6.0,randf_range(.9,1.15)*(.8 if art=="tritt" else 1.0))
## Faust oder Fuss trifft wirklich den Koerper: Kurz vor und nach dem Treffer fuehrt die Bewegung zum Gegner
func _faust(dt:float)->void:
	_faust_t+=dt;var k:=fig.koerper
	if _faust_t>.16 or k.faust_seite=="" or not is_instance_valid(_opfer):k.faust_menge=0.0;return
	var hin:=_opfer.global_position-global_position;hin.y=0;var l:=hin.length();if l<.3 or l>1.35 or hin.normalized().dot(vorn())<.4:k.faust_menge=0.0;return
	var h:float={"L Hand":1.42,"R Hand":1.50,"R Foot":.98}[k.faust_seite];if _opfer is Mensch:h-=(_opfer as Mensch).geduckt*.45
	k.faust_ziel=_opfer.global_position+Vector3.UP*h-hin.normalized()*(.13 if k.faust_seite!="R Foot" else .20);k.faust_menge=smoothstep(-.15,-.015,_faust_t)*(1.0-smoothstep(.03,.15,_faust_t))
func schlag_takt(dt:float,maske:int)->void:
	_faust(dt)
	_schlag_t=maxf(0.0,_schlag_t-dt);_taumel=maxf(0.0,_taumel-dt);_schuss_t=maxf(0.0,_schuss_t-dt)
	if _schlag.is_empty():return
	_schlag.t-=dt
	if _schlag.t>0.0:return
	var s:=_schlag;_schlag={};var q:=PhysicsShapeQueryParameters3D.new();var k:=SphereShape3D.new();k.radius=.55;q.shape=k;q.transform=Transform3D(Basis(),global_position+Vector3.UP*1.15+vorn()*(float(s.weite)*.62));q.collision_mask=maske;q.exclude=[get_rid()]
	var tr:=false
	for e in get_world_3d().direct_space_state.intersect_shape(q,8):
		var o:Object=e.collider
		if o==null or o==self or not o.has_method("schaden"):continue
		if not trifft(o):continue
		var hin:Vector3=(o as Node3D).global_position-global_position;hin.y=0
		if hin.length()>.35 and hin.normalized().dot(vorn())<.25:continue
		o.schaden(s.schad,self,"schlag",brust()+vorn()*.6);tr=true;Ton.spiele3d("schlag" if s.art!="hieb" or waffe=="faust" else "eisen",(o as Node3D).global_position+Vector3.UP*1.3,0.0,randf_range(.92,1.08));Wirkung.stoss(brust()+vorn()*.62)
		if s.art!="hieb":break
	if tr:schlag_traf()
	elif waffe in ["brecheisen","schlagholz"]:
		var r:=PhysicsRayQueryParameters3D.create(brust(),brust()+vorn()*1.4,1);var h:=get_world_3d().direct_space_state.intersect_ray(r);if not h.is_empty():Ton.spiele3d("eisen",h.position,-4.0,1.1);Wirkung.funken(h.position,h.normal)
func trifft(_o:Object)->bool:return true
func schlag_traf()->void:pass
# ---- Schuss --------------------------------------------------------------
func schuss(ziel:Vector3,streuung:float,maske:int)->Dictionary:
	var w:Dictionary=WAFFEN[waffe if schusswaffe() else "pistole"];mag_setze(mag()-1);_schuss_t=float(w.takt);var von:=muendung();var grund:=(ziel-von).normalized();var laut:={"flinte":[7.0,.72],"revolver":[6.0,.80],"leuchtpistole":[0.0,1.35]}
	fig.tu("pistole_schuss",1.9 if waffe=="pistole" else 1.35,false,.02,.12);Wirkung.muendungsfeuer(von,grund);var kl:Array=laut.get(waffe,[4.0,1.0]);Ton.spiele3d("schuss",von,kl[0],kl[1]*randf_range(.95,1.05),70.0);laerm(48.0)
	var aus:={};var summe:={};var weite:=float(w.weite)+20.0
	for i in int(w.kugeln):
		var st:=streuung+float(w.streu);var ri:=(grund+Vector3(randfn(0,1),randfn(0,1),randfn(0,1))*st).normalized()
		var q:=PhysicsRayQueryParameters3D.create(brust() if von.distance_to(brust())>1.4 else von,von+ri*weite,maske,_ausnahmen());q.hit_from_inside=false;var h:=get_world_3d().direct_space_state.intersect_ray(q);var ende:Vector3=h.position if not h.is_empty() else von+ri*weite;if i<4:Wirkung.spur(von,ende)
		if h.is_empty():continue
		var o:Object=h.collider
		if o and o.has_method("schaden"):
			var m:=waffen_schaden();var kopftreffer:=false;if int(w.kugeln)>1:m*=clampf(1.25-von.distance_to(ende)/float(w.weite),.15,1.0)
			if o is Mensch or o is Passant:kopftreffer=h.position.y>(o as Node3D).global_position.y+lerpf(1.47,.9,o.geduckt if o is Mensch else 0.0);if kopftreffer:m*=2.6 if int(w.kugeln)==1 else 1.3
			h["mensch"]=o is Mensch or o is Passant;h["kopf"]=kopftreffer
			if not summe.has(o):summe[o]=[0.0,h.position]
			summe[o][0]+=m
			if not h.mensch:Wirkung.einschlag(h.position,h.normal)
			if aus.is_empty() or h.mensch and not aus.get("mensch",false) or h.kopf:aus=h
		else:
			Wirkung.einschlag(h.position,h.normal);if i==0:Ton.spiele3d("einschlag",h.position,-6.0,randf_range(.9,1.2))
			if aus.is_empty():aus=h
	for o in summe:if is_instance_valid(o):o.schaden(summe[o][0],self,"schuss",summe[o][1])
	if waffe=="leuchtpistole" and not aus.is_empty():Leuchtkugel.neu(aus.position+(aus.normal as Vector3)*.12,self,aus.collider)
	return aus
## Was die eigenen Schuesse nicht treffen
func _ausnahmen()->Array[RID]:return [get_rid()]
func lade()->bool:
	if not schusswaffe() or lade_t>0.0 or mag()>=mag_max() or vorrat()<=0:return false
	lade_t=fig.tu("pistole_laden",1.45/ladezeit());Ton.spiele3d("laden",brust(),-6.0);return true
func lade_takt(dt:float)->void:
	if lade_t<=0.0:return
	lade_t-=dt
	if lade_t<=0.0:var n:=mini(mag_max()-mag(),vorrat()) if schusswaffe() else 0;mag_setze(mag()+n);vorrat_setze(vorrat()-n);lade_t=0.0
