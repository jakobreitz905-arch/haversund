class_name Streifenwagen extends Node
## Fahrer-KI fuer Verfolgungen: folgt der Straße, rammt nicht mit Absicht, setzt zurueck, wenn das Auto feststeckt
var auto:Fahrzeug;var modus:="jagd"  # jagd, flucht, ziel
var ziel:Node3D;var route:PackedVector3Array=[];var ri:=0;var _t:=0.0;var _steck:=0.0;var _rueck:=0.0;var tempo:=17.0;var fertig:=false;var ruhe:=0.0;var ziel_ort:=Vector3.INF
var _halt_t:=0.0;var eng:PackedByteArray=[] # 1 = enger Weg ueber Hof oder Hafenflaeche
static func neu(a:Fahrzeug,m:="jagd")->Streifenwagen:
	var s:=Streifenwagen.new();s.auto=a;s.modus=m;a.add_child(s);a.befreien();a.fahrer=null;a.verkehr={"ki":true};return s
func _physics_process(dt:float)->void:
	if not is_instance_valid(auto) or auto.leben<=0.0 or auto.gehoert_spieler:queue_free();return
	auto.verkehr={"ki":true};auto.frei=true;_t-=dt;var p:=auto.global_position;var vor:=-auto.global_basis.z;var v:=auto.linear_velocity.dot(vor);var zp:=ziel_ort
	if modus=="jagd" and ziel and is_instance_valid(ziel):zp=ziel.global_position
	if zp==Vector3.INF or ruhe>0.0:ruhe-=dt;auto.steuern(-.6 if v>.5 else 0.0,0.0,v<2.0);return
	var d:=p.distance_to(zp);var direkt:=modus=="jagd" and d<38.0 and _frei(p,zp)
	if _t<=0.0 and not direkt and modus!="flucht":_t=1.6 if modus=="jagd" else 9.0;_route(p,zp)
	var q:=zp
	if direkt:
		var zv:Vector3=ziel.velocity if ziel is CharacterBody3D else Vector3.ZERO;if ziel is Spieler and (ziel as Spieler).auto:zv=(ziel as Spieler).auto.linear_velocity
		q=zp+zv*clampf(d/22.0,0.0,1.2)
	else:
		while ri<route.size()-1 and Vector2(route[ri].x-p.x,route[ri].z-p.z).length()<(2.6+absf(v)*.16 if _eng(ri) else 5.0+absf(v)*.42):ri+=1
		if route.size()>0:q=route[mini(ri,route.size()-1)]
		if modus!="jagd" and ri>=route.size()-1 and p.distance_to(q)<7.0:fertig=true;auto.steuern(-1.0 if v>1.0 else 0.0,0,true);return
	var l:=auto.global_transform.affine_inverse()*q;var w:=atan2(l.x,-l.z);var lenk:=clampf(w*1.9,-1.0,1.0);var soll:=tempo*clampf(1.15-absf(w)*1.25,.28,1.0)
	if not direkt and _eng(ri):soll=minf(soll,7.5)
	if not direkt and ri<route.size()-1:
		var a:=(route[ri]-p);a.y=0;var b:=route[mini(ri+2,route.size()-1)]-route[ri];b.y=0;if b.length()>.5 and a.length()>.5:var k:=a.normalized().angle_to(b.normalized());if a.length()<8.0+absf(v)*1.1:soll=minf(soll,lerpf(tempo,6.0,clampf(k/1.2,0.0,1.0)))
	var abst:=4.5 if (ziel is Spieler and (ziel as Spieler).auto) else 9.0
	if direkt and d<abst+absf(v)*.45:soll=0.0 if d<abst else minf(soll,6.0)
	if _rueck>0.0:_rueck-=dt;auto.steuern(-1.0,-lenk,false);return
	if soll>3.0 and absf(v)<.8:_steck+=dt
	else:_steck=maxf(0.0,_steck-dt*2.0)
	if _steck>1.6:_steck=0.0;_rueck=1.3
	auto.steuern(clampf((soll-v)*.45,-1.0,1.0),lenk,false);_halt_t=_halt_t+dt if absf(v)<1.0 else 0.0
func steht()->bool:return _halt_t>.35
func _frei(a:Vector3,b:Vector3)->bool:
	var q:=PhysicsRayQueryParameters3D.create(a+Vector3.UP*.8,b+Vector3.UP*.8,1);return auto.get_world_3d().direct_space_state.intersect_ray(q).is_empty()
func _route(p:Vector3,z:Vector3)->void:
	var n:=Spiel.netz;var e:=n.naechste_spur(p,-auto.global_basis.z);var i:int=e[0];route=[];ri=0;var q:PackedVector3Array=n.spuren[i].p;var s:=0.0
	for k in range(1,q.size()):
		s+=q[k].distance_to(q[k-1]);if s>e[1]+4.0:route.append(q[k])
	var ze:=n.naechste_spur(z);var zs:Dictionary=n.spuren[ze[0]];if ze[0]!=i or ze[1]<e[1]:
		var letzte_s:=i
		for r in n.route(n.spuren[i].b,zs.a):
			route.append_array(n.bogen(letzte_s,r));route.append_array(n.spuren[r].p);letzte_s=r
		if letzte_s!=ze[0]:route.append_array(n.bogen(letzte_s,ze[0]))
		q=zs.p;s=0.0;route.append(q[0])
		for k in range(1,q.size()):s+=q[k].distance_to(q[k-1]);if s<=ze[1]+2.0:route.append(q[k])
	else:
		var r2:PackedVector3Array=[];for k in route:if k.distance_to(z)<p.distance_to(z)+4.0:r2.append(k)
		route=r2
	if modus=="ziel":route.append(z)
	# Hof, Hafenflaeche: der erste und der letzte Abschnitt laufen um Gebaeude herum
	eng=PackedByteArray();eng.resize(route.size())
	if route.size()>0 and p.distance_to(route[0])>6.0 and not _frei(p,route[0]):
		var w:=_quer(p,route[0]);if w.size()>0:var e2:=PackedByteArray();e2.resize(w.size());e2.fill(1);e2.append_array(eng);eng=e2;w.append_array(route);route=w
	if route.size()>1 and (modus=="ziel" or modus=="jagd"):
		var a:=route[route.size()-(2 if modus=="ziel" else 1)]
		if a.distance_to(z)>8.0 and not _frei(a,z):
			var w:=_quer(a,z);if w.size()>0:var e2:=PackedByteArray();e2.resize(w.size());e2.fill(1);eng.append_array(e2);route.append_array(w)
func _eng(i:int)->bool:return i<eng.size() and eng[i]==1
## Weg ueber freie Flaechen, mit Abstand zu Hausecken
func _quer(a:Vector3,b:Vector3)->PackedVector3Array:
	var o:PackedVector3Array=[];if Navi.aktuell==null or a.distance_to(b)>150.0:return o
	var w:=Navi.aktuell.weg(a,b);if w.size()<2 or w[w.size()-1].distance_to(b)>9.0:return o
	for i in range(1,w.size()-1):
		var e:=w[i]-w[i-1];var f:=w[i+1]-w[i];e.y=0;f.y=0;if e.length()<.3 or f.length()<.3:continue
		var q:=e.normalized()-f.normalized();o.append(w[i]+(q.normalized()*2.1 if q.length()>.12 else Vector3.ZERO))
	o.append(w[w.size()-1]);return o
