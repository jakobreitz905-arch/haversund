class_name Radler extends Passant
## Radfahrer: faehrt am rechten Rand der Fahrspur, wartet an Kreuzungen, stuerzt, wenn ihn etwas trifft, und ist danach ein gewoehnlicher Passant
const RADIUS:=.345
var faehrt:=true;var rad:Node3D;var rv:Node3D;var rh:Node3D;var kurbel:Node3D;var spur:=-1;var weg:PackedVector3Array=[];var s:=0.0;var L:=0.0;var naechste:=-1;var kreuzung:=false;var tempo_rad:=4.6;var _dreh:=0.0;var _bremse:=99.0;var _eile:=0.0;var _klingel:=0.0;var _stand:=0.0;var _off:=.8;var _rx:=Vector3.FORWARD
static func neu_rad(modell:String,farbe:int)->Radler:
	var r:=Radler.new();Passant._bau(r,modell);r.name="R_"+modell;r.rad=rad_bauen(farbe);r.fig.add_child(r.rad);r.rv=r.rad.get_node("V");r.rh=r.rad.get_node("H");r.kurbel=r.rad.get_node("K");r.tempo_rad=randf_range(3.9,5.6);r.ansprechbar=false;return r
static func rad_bauen(farbe:int)->Node3D:
	var k:=Node3D.new();k.name="Rad";k.add_child(Requisit.mesh("radl%d"%farbe,90.0));for x in [["V",-.54],["H",.54]]:var m:=Requisit.mesh("radl_rad",70.0);m.name=x[0];m.position=Vector3(0,RADIUS,x[1]);k.add_child(m)
	var t:=Requisit.mesh("radl_kurbel",45.0);t.name="K";t.position=Vector3(0,.285,.11);k.add_child(t);return k
func auf_spur(i:int,s0:float)->void:
	spur=i;weg=Spiel.netz.spuren[i].p;s=s0;L=Spiel.netz.spuren[i].l;kreuzung=false;_pn=[];_versatz();_off=_off_z;_waehle();t=T.WEG;v=tempo_rad;fig.spiele("rad",0.0,1.0,randf());_lage(0.0);reset_physics_interpolation()
var _off_z:=0.0;var _pn:PackedVector3Array=[]
## Punkt voraus, auch ueber die Naht zwischen Spur und Kurve hinweg
func _auf(u:float)->Vector3:
	if u<=L or naechste<0:return Verkehr.punkt(weg,u)
	if _pn.is_empty():_pn=Spiel.netz.spuren[naechste].p if kreuzung else Spiel.verkehr._bogen(spur,naechste)
	return Verkehr.punkt(_pn,u-L)
func _versatz()->void:
	var x:Dictionary=Spiel.netz.spuren[spur];var st:Dictionary=Spiel.welt.daten.strassen[x.s];_off_z=float(st.fahr)-.5-(2.12 if st.name=="Am Kai" else float(st.fahr)*.5)
func _waehle()->void:var f:Array=Spiel.netz.spuren[spur].folge;naechste=f[randi()%f.size()] if f.size()>0 else -1
func _physics_process(dt:float)->void:
	if not faehrt:super(dt);return
	_n+=1;_gruss=maxf(0.0,_gruss-dt);_klingel-=dt;_eile-=dt
	if _n%10==0:var c:=get_viewport().get_camera_3d();if c:fern=c.global_position.distance_to(global_position);fig.fern=fern
	if _n%6==0:_voraus()
	var soll:=tempo_rad*(1.7 if _eile>0.0 else (1.0 if not kreuzung else .8));soll=minf(soll,sqrt(maxf(0.0,2.0*2.4*(_bremse-1.0))))
	if not kreuzung and naechste>=0 and Spiel.netz.spuren[spur].folge.size()>1:
		var rest:=L-s;var bl=Spiel.verkehr.belegt.get(Spiel.netz.spuren[spur].b)
		if rest<9.0 and bl!=null and is_instance_valid(bl) and _stand<4.0 and _eile<=0.0:soll=minf(soll,sqrt(maxf(0.0,4.6*(rest-.6))))
	if soll<.5:_stand+=dt
	elif v>2.0:_stand=0.0
	v=move_toward(v,soll,dt*(3.4 if soll<v else 1.5));s+=v*dt
	if s>=L:
		s-=L;_pn=[]
		if kreuzung:kreuzung=false;spur=naechste;weg=Spiel.netz.spuren[spur].p;L=Spiel.netz.spuren[spur].l;_versatz();_waehle()
		elif naechste<0:s=L
		else:kreuzung=true;weg=Spiel.verkehr._bogen(spur,naechste);L=Netz.l3(weg)
	_lage(dt)
func _lage(dt:float)->void:
	_off=move_toward(_off,_off_z,dt*.9);var a:=_auf(s);var b:=_auf(s+1.1);var x:=(b-a);if x.length()<.05:return
	x=x.normalized();var fl:=Vector3(x.x,0,x.z).normalized();var o:=(a+b)*.5+fl.cross(Vector3.UP)*_off;o.y=(a.y+b.y)*.5;var gier:=atan2(-fl.x,-fl.z)
	if dt>0.0:
		var alt:=rotation.y;rotation.y=lerp_angle(rotation.y,gier,1.0-exp(-dt*9.0));global_position=Vector3(lerpf(global_position.x,o.x,1.0-exp(-dt*12.0)),o.y,lerpf(global_position.z,o.z,1.0-exp(-dt*12.0)));fig.rotation.z=lerpf(fig.rotation.z,clampf(angle_difference(alt,rotation.y)/dt*v*.075,-.3,.3),1.0-exp(-dt*5.0));fig.rotation.x=atan2(x.y,Vector2(x.x,x.z).length())
	else:global_position=o;rotation.y=gier
	_y=o.y;_dreh=fmod(_dreh+v*dt/RADIUS,TAU)
	if fern<75.0:
		if v>.45:fig.spiele("rad",.25,clampf(v/4.4,.35,1.5))
		else:fig.spiele("rad_steh",.3)
		rv.rotation.x=-_dreh;rh.rotation.x=-_dreh
		if fig.ap.current_animation.ends_with("/rad"):kurbel.rotation.x=-TAU*fig.ap.current_animation_position/maxf(fig.ap.current_animation_length,.01)
## Was ist auf den naechsten Metern im Weg?
func _voraus()->void:
	_bremse=99.0;var f:=Vector3(-sin(rotation.y),0,-cos(rotation.y));var o:=global_position;var re:=f.cross(Vector3.UP);var sp:=Spiel.spieler
	for l in Spiel.leute.nahe(o+f*4.0,5.0):
		if not is_instance_valid(l) or l==self or l.ko:continue
		var d:Vector3=l.global_position-o;var x:=d.dot(f);if x>.3 and x<9.0 and absf(d.dot(re))<(.75 if not l is Radler else .6):_bremse=minf(_bremse,x-.6)
	for a in Spiel.verkehr.autos:
		if not is_instance_valid(a):continue
		var d:Vector3=a.global_position-o;var x:=d.dot(f);if x<0.0 or x>15.0:continue
		var q:=absf(d.dot(re));var hl:=float(a.d.L)*.5;var laengs:=absf(a.global_basis.z.dot(f));if q<float(a.d.W)*laengs+hl*(1.0-laengs)+.42:_bremse=minf(_bremse,x-hl*laengs-float(a.d.W)*(1.0-laengs)-.8)
	if sp and sp.z!=Spieler.Z.AUTO:
		var d:=sp.global_position-o;var x:=d.dot(f)
		if x>.2 and x<10.0 and absf(d.dot(re))<.9:
			_bremse=minf(_bremse,x-.7);if _klingel<=0.0:_klingel=6.0;Ton.spiele3d("klingel",o+Vector3.UP,-6.0,randf_range(.95,1.05),45.0)
			if _bremse<1.4 and _gruss<=0.0:_gruss=10.0;Spiel.ruf(self,["Bahn frei, bitte!","Ich bremse auch für Fußgänger. Ungern.","Klingeling! Hab ich doch gesagt.","Links ist noch die halbe Straße frei."][randi()%4])
	fig.koerper.blick_ziel=sp.kopf() if sp and fern<7.0 and v<1.0 else Vector3.INF
func weiche(_f:Fahrzeug,_vor:Vector3)->void:
	if not faehrt:super(_f,_vor)
	else:_eile=2.0
func fliehe(vor:Vector3)->void:
	if faehrt:
		if _eile<=0.0 and randf()<.4:Ton.stimme(self,"schreck")
		_eile=9.0;return
	super(vor)
## Vom Rad fallen; das Rad bleibt liegen
func sturz()->void:
	if not faehrt:return
	faehrt=false;ansprechbar=true;var w:=rad.global_transform;fig.remove_child(rad);var k:=rad;Spiel.leute.add_child(k);k.global_transform=w;fig.rotation=Vector3.ZERO;fig.spiele("stehen2",.2);knoten=-1;letzter=-1;v=0.0;pfad=[];t=T.STEHT;Ton.spiele3d("eisen",global_position,-8.0,1.4)
	var z:=Transform3D(w.basis*Basis(Vector3.BACK,1.42),Vector3(w.origin.x,Welt.aktuell.boden_y(w.origin.x,w.origin.z)+.16,w.origin.z)+w.basis.x*.35);var tw:=k.create_tween();tw.tween_property(k,"global_transform",z,.4).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD);tw.tween_interval(70.0);tw.tween_callback(k.queue_free)
func schaden(m:float,durch:Node3D,art_:="schlag",o:=Vector3.ZERO)->void:
	sturz();super(m,durch,art_,o)
