class_name Verkehr extends Node3D
## Autos im Straßenverkehr, geparkte Autos und die Hafenbahn
var netz:Netz;var welt:Welt;var autos:Array[Fahrzeug]=[];var geparkt:={};var genommen:={};var _t:=0.0;var _n:=0;var belegt:={};var bahn:Bahn;var aus:=false
func _init(w:Welt,n:Netz)->void:welt=w;netz=n
func _ready()->void:bahn=Bahn.new();add_child(bahn);bahn.aufbauen(welt)
func dichte()->float:
	var h:=Zeit.stunde;return .22+.78*smoothstep(5.0,7.5,h)*(1.0-smoothstep(19.0,23.5,h))
func _sichtbar(p:Vector3,w:=110.0)->bool:
	return Uebergang.sieht(p,w)
func auto_kommt(p:Vector3,f:Vector3)->bool:
	for a in autos:
		if not is_instance_valid(a):continue
		var d:=p-a.global_position;d.y=0;var l:=d.length();if l>17.0 or l<.1:continue
		var v:=a._alt_v;if v.length()<1.2:continue
		if v.normalized().dot(d/l)>.72 and f.dot(a.global_position-p)>-3.0:return true
	return false
func _physics_process(dt:float)->void:
	if aus or Spiel.spieler==null:return
	_n+=1;for a in autos:if is_instance_valid(a) and not a.frei:_fahre(a,dt)
	_t-=dt;var p:=Spiel.spieler.global_position
	if _letzt.distance_to(p)>60.0:_fuell=.4;_t=0.0
	_letzt=p;_fuell-=dt
	if _t>0.0:return
	_t=.4 if _fuell<=0.0 else .03;var n:=0
	for i in range(autos.size()-1,-1,-1):
		var a:=autos[i];if not is_instance_valid(a):autos.remove_at(i);continue
		var d:=a.global_position.distance_to(p)
		if a.gehoert_spieler or a.has_meta("fest"):
			if d>260.0 and a.fahrer==null and not a.has_meta("fest"):autos.remove_at(i);a.queue_free()
			continue
		if d>215.0 or (d>95.0 and not _sichtbar(a.global_position,220.0)):_freigeben(a);autos.remove_at(i);Uebergang.entferne(a);continue
		if not a.has_meta("park"):n+=1
	if n<int(float(Einstellungen.wert("verkehr"))*dichte()+.4):_erzeuge(p,_fuell>0.0)
	_parken(p)
var _fuell:=0.0;var _letzt:=Vector3.INF
func _erzeuge(p:Vector3,sofort:=false)->void:
	for v in 12:
		var i:=randi()%netz.spuren.size();var s:Dictionary=netz.spuren[i];var q:PackedVector3Array=s.p;var o:=q[randi()%q.size()];var d:=o.distance_to(p);if d<(24.0 if sofort else 48.0) or d>175.0:continue
		if not sofort and d<135.0 and _sichtbar(o,180.0):continue
		if s.typ=="D" and randf()<.5:continue
		var zu:=false
		for a in autos:if is_instance_valid(a) and a.global_position.distance_to(o)<11.0:zu=true
		if zu:continue
		var hf:=o.x>200.0 or Zeit.stunde<6.0;var art:String=["kombi","klein","limousine","kombi","klein","taxi","lieferwagen","rolvering" if hf else "kombi"][randi()%8];var a:=Fahrzeug.neu(art);add_child(a);autos.append(a);setze_auf_spur(a,i,0.0,o);return
func setze_auf_spur(a:Fahrzeug,i:int,s0:float,o:=Vector3.INF)->void:
	a.starr();a.verkehr={"spur":i,"p":netz.spuren[i].p.duplicate(),"s":s0,"v":netz.spuren[i].tempo*.7,"naechste":-1,"knoten":-1,"halt":0.0,"warte":0.0,"i":1,"si":0.0}
	if o!=Vector3.INF:
		var s:=0.0;var q:PackedVector3Array=a.verkehr.p
		for k in range(1,q.size()):
			if q[k-1].distance_to(o)<.1:break
			s+=q[k].distance_to(q[k-1])
		a.verkehr.s=s
	_waehle(a);_lage(a,0.0);a.reset_physics_interpolation()
func _waehle(a:Fahrzeug)->void:
	var v:=a.verkehr;var f:Array=netz.spuren[v.spur].folge;if f.is_empty():v.naechste=-1;return
	v.naechste=f[randi()%f.size()]
	if v.has("route") and (v.route as Array).size()>0:v.naechste=v.route.pop_front()
	var d1:=_ri_ende(netz.spuren[v.spur].p);var d2:Vector3=(netz.spuren[v.naechste].p[1]-netz.spuren[v.naechste].p[0]).normalized();var k:=d1.cross(d2).y;a.blinker=1 if k>.4 else (-1 if k<-.4 else 0)
func _ri_ende(p:PackedVector3Array)->Vector3:return (p[p.size()-1]-p[p.size()-2]).normalized()
static func punkt(p:PackedVector3Array,s:float)->Vector3:
	if s<=0.0:return p[0]+(p[0]-p[1]).normalized()*-s
	for k in range(1,p.size()):
		var d:=p[k].distance_to(p[k-1]);if s<=d:return p[k-1].lerp(p[k],s/maxf(d,.001))
		s-=d
	return p[p.size()-1]+(p[p.size()-1]-p[p.size()-2]).normalized()*s
func _bogen(i:int,j:int)->PackedVector3Array:
	var b:=netz.bogen(i,j);var a:PackedVector3Array=netz.spuren[i].p;b.insert(0,a[a.size()-1]);b.append(netz.spuren[j].p[0]);return b
## Punkt auf dem Weg eines Autos, auch ueber die Naht zwischen Spur und Kurve hinweg: Vorder- und Hinterachse duerfen auf verschiedenen Stuecken stehen
func _auf(v:Dictionary,s:float)->Vector3:
	if s<0.0 and v.has("p0"):return punkt(v.p0,maxf(0.0,float(v.L0)+s))
	var L:float=v.get("L",0.0);if L==0.0:L=Netz.l3(v.p);v["L"]=L
	if s>L and v.naechste>=0:
		if not v.has("pn") or v.get("pn_k",-1)!=v.naechste:v["pn"]=_bogen(v.spur,v.naechste) if v.knoten<0 else netz.spuren[v.naechste].p;v["pn_k"]=v.naechste
		return punkt(v.pn,s-L)
	return punkt(v.p,s)
func _freigeben(a:Fahrzeug)->void:
	for k in belegt.keys():if belegt[k]==a:belegt.erase(k)
func _hindernis(a:Fahrzeug,f:Vector3,weit:float)->float:
	var o:=a.global_position;var L:=float(a.d.L)*.5;var best:=weit
	for b in autos:
		if b==a or not is_instance_valid(b):continue
		var d:=b.global_position-o;d.y=0;var x:=d.dot(f);if x<0.0 or x>weit+4.0:continue
		var q:=absf(d.dot(f.cross(Vector3.UP)));var schraeg:=absf(b.global_basis.z.dot(f));if q<(1.75 if schraeg>.7 else 2.6):
			if b.verkehr.size()>0 and schraeg>.7 and b.global_basis.z.dot(f)>0.0 and q>1.2:continue
			best=minf(best,x-L-float(b.d.L)*.5)
	var sp:=Spiel.spieler;var leute:Array=Spiel.leute.nahe(o+f*(weit*.5),weit*.5+2.0) if Spiel.leute else [];leute.append_array(get_tree().get_nodes_in_group("gegner"));if sp.z!=Spieler.Z.AUTO:leute.append(sp)
	for m in leute:
		if not is_instance_valid(m):continue
		var d:Vector3=m.global_position-o;var x:=d.dot(f);if x<0.0 or x>weit or absf(d.y)>2.5:continue
		var qu:=d.dot(f.cross(Vector3.UP))
		if m is Radler and m.faehrt:
			# Radfahrer mit etwas Abstand ueberholen
			if x<L+13.0 and qu>.6 and qu<2.4:a.verkehr["platz"]=1.2
			if absf(qu+float(a.verkehr.get("quer",0.0)))<1.0:best=minf(best,x-L-1.4)
		elif absf(qu)<1.45:best=minf(best,x-L-.6)
	if bahn and bahn.da:
		var d:=bahn.global_position-o;var x:=d.dot(f);var q:=absf(d.dot(f.cross(Vector3.UP)));if x>-2.0 and x<weit+7.0 and q<8.5 and absf(bahn.global_basis.z.dot(f))<.6:best=minf(best,maxf(0.0,x-L-2.4))
	return best
func _fahre(a:Fahrzeug,dt:float)->void:
	var v:=a.verkehr;if v.is_empty():return
	var f:=-a.global_basis.z;var L:float=v.get("L",0.0);if L==0.0:L=Netz.l3(v.p);v.L=L
	if (_n+int(a.get_instance_id()))%8==0:
		var soll:float=netz.spuren[v.spur].tempo if v.knoten<0 else (4.6 if a.blinker!=0 else 6.2);if v.has("eile"):soll*=v.eile
		var h:=_hindernis(a,f,26.0);if h<24.0:soll=minf(soll,sqrt(maxf(0.0,2.0*3.2*(h-2.2))))
		# Kreuzung: nur einer zur Zeit, wer zuerst kommt
		if v.knoten<0:
			var rest:=L-float(v.s)-float(a.d.L)*.5;var kn:int=netz.spuren[v.spur].b
			if rest<15.0 and v.naechste>=0 and netz.spuren[v.spur].folge.size()>1:
				if belegt.has(kn) and (not is_instance_valid(belegt[kn]) or (belegt[kn] as Fahrzeug).frei):belegt.erase(kn)
				if not belegt.has(kn) or belegt[kn]==a or v.has("eile"):belegt[kn]=a
				else:soll=minf(soll,sqrt(maxf(0.0,2.0*3.0*(rest-.8))));v.warte+=.13;if v.warte>14.0:belegt[kn]=a;v.warte=0.0
		v.soll=soll
		if soll<.4 and h<6.0:
			v.halt+=.13
			if v.halt>5.0 and randf()<.05 and Spiel.spieler.global_position.distance_to(a.global_position)<14.0:a.hupen();v.halt=0.0
		else:v.halt=0.0
	var ist:float=v.v;v.v=move_toward(ist,v.get("soll",5.0),dt*(3.6 if v.get("soll",5.0)<ist else 2.3));a._brems=v.v<ist-.02 or v.v<.3;v.s+=v.v*dt
	if v.s>=L:
		if v.naechste<0:v.s=L;return
		v.s-=L;v["p0"]=v.p;v["L0"]=L;v.erase("pn")
		if v.knoten<0:v.knoten=netz.spuren[v.spur].b;v.p=_bogen(v.spur,v.naechste);v.L=0.0
		else:
			if belegt.get(v.knoten)==a:belegt.erase(v.knoten)
			v.knoten=-1;v.spur=v.naechste;v.p=netz.spuren[v.spur].p.duplicate();v.L=0.0;a.blinker=0;_waehle(a);a.blinker=0;v.warte=0.0
	elif v.knoten<0 and L-float(v.s)<22.0 and v.naechste>=0:
		var d1:=_ri_ende(netz.spuren[v.spur].p);var d2:Vector3=(netz.spuren[v.naechste].p[1]-netz.spuren[v.naechste].p[0]).normalized();var k:=d1.cross(d2).y;a.blinker=1 if k>.4 else (-1 if k<-.4 else 0)
	_lage(a,dt)
func _lage(a:Fahrzeug,dt:float)->void:
	var v:=a.verkehr;var vo:=_auf(v,v.s+float(a.d.radV));var hi:=_auf(v,v.s+float(a.d.radH));var nv:=_auf(v,v.s+float(a.d.radV)+1.2);var x:=(vo-hi).normalized();if x.length()<.5:return
	var pl:float=v.get("platz",0.0);var qa:float=v.get("quer",0.0);var qh:float=v.get("quer_h",0.0)
	if pl>0.0:v["platz"]=pl-dt
	if pl>0.0 or absf(qa)>.001 or absf(qh)>.001:
		qa=move_toward(qa,-.62 if pl>0.0 else 0.0,dt*minf(.75,float(v.v)*.12));qh=lerpf(qh,qa,1.0-exp(-dt*float(v.v)*.5));v["quer"]=qa;v["quer_h"]=qh;var rr:=x.cross(Vector3.UP);vo+=rr*qa;hi+=rr*qh;x=(vo-hi).normalized()
	var alt:=a.global_position;var m:=hi-x*float(a.d.radH);var b:=Basis.looking_at(x,Vector3.UP);a._lw=lerpf(a._lw,clampf(angle_difference(atan2(-x.x,-x.z),atan2(-(nv-vo).x,-(nv-vo).z))*-1.6,-.55,.55),.2);a.global_transform=Transform3D(b,m)
	if dt>0.0:a._alt_v=((m-alt)/dt).limit_length(float(v.v)*1.1+.6);a._rad_dreh+=v.v*dt/float(a.d.rr);a._t+=dt
	var c:=get_viewport().get_camera_3d();var fern:=c.global_position.distance_to(m) if c else 99.0
	if fern<70.0 or _n%6==0:a._rad_bilder(dt)
	if _n%20==0:
		a.licht_an=Zeit.lampen>.015
		if fern<42.0 and a.insasse==null and a.gehoert_spieler==false:_fahrer(a)
		elif fern>60.0 and a.insasse:a.insasse.queue_free();a.insasse=null
		if a._motor==null and fern<40.0 and Ton.hat("motor"):a._toene();a._motor.volume_db=-16.0;a._quietsch.stop()
		elif a._motor and fern>48.0:a._motor.queue_free();a._quietsch.queue_free();a._motor=null;a._quietsch=null
	if a._motor:a._motor.pitch_scale=.75+fmod(v.v,5.5)*.09
	if a.insasse:a.insasse.fern=fern
func _fahrer(a:Fahrzeug,modell:="")->void:
	var l:=Spiel.leute.modelle if a.art!="rolvering" else (Spiel.leute.hafen if Spiel.leute.hafen.size()>0 else Spiel.leute.modelle);if a.art=="wache":l=["Police_Male_03"]
	var f:=Figur.neu(modell if modell!="" else l[randi()%l.size()]);var s:Array=a.d.sitz;f.position=Vector3(-float(s[0]),float(s[1])-.24,-float(s[2])+.08);a.add_child(f);f.spiele("fahren",0.0,1.0,randf());f.netz.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;a.insasse=f
## Das Auto, das auf Parkplatz i steht (l: x, y, z, Drehung)
static func parkauto(i:int,l:Array)->Fahrzeug:
	var a:=Fahrzeug.neu(["kombi","klein","limousine","klein","kombi","lieferwagen"][hash(i*31)%6],hash(i*17)%10);a.transform=Transform3D(Basis(Vector3.UP,l[3]+PI),Vector3(l[0],l[1]+.12,l[2]));return a
func _parken(p:Vector3)->void:
	var n:=0;var pm:=int(float(Einstellungen.wert("verkehr"))*1.7);var pw:=70.0+3.6*float(Einstellungen.wert("verkehr"))
	for i in geparkt.keys():
		var a=geparkt[i]
		if not is_instance_valid(a):geparkt.erase(i);continue
		if a.gehoert_spieler:genommen[i]=true;geparkt.erase(i);a.remove_meta("park");continue
		if a.global_position.distance_to(p)>pw+16.0:autos.erase(a);Uebergang.entferne(a);geparkt.erase(i)
		else:n+=1
	if n>=pm:return
	var L:Array=welt.daten.parken;var kand:=[]
	for i in L.size():
		if geparkt.has(i) or genommen.has(i) or hash(i*7919+Zeit.tag)%100>58:continue
		var o:=Vector3(L[i][0],L[i][1],L[i][2]);var d:=o.distance_to(p);if d<pw and (_erst or (d>30.0 and (d>pw*.72 or not _sichtbar(o,150.0)))):kand.append([d,i,o])
	kand.sort_custom(func(a,b):return a[0]<b[0])
	for k in kand:
		if n>=pm:break
		var i:int=k[1];var zu:=false
		for a in autos:if is_instance_valid(a) and a.global_position.distance_to(k[2])<4.6:zu=true
		if zu:continue
		var a:=parkauto(i,L[i]);add_child(a);a.reset_physics_interpolation();a.set_meta("park",i);autos.append(a);geparkt[i]=a;n+=1
		if not _erst and n%3==0:break
	_erst=false
var _erst:=true
func neu_ordnen()->void:
	## nach einem Ortswechsel
	for a in autos:if is_instance_valid(a) and not a.gehoert_spieler and not a.has_meta("fest"):a.queue_free()
	autos=autos.filter(func(x):return is_instance_valid(x) and (x.gehoert_spieler or x.has_meta("fest")));geparkt.clear();belegt.clear();_erst=true;_t=0.0
## Der Spieler nimmt ein Auto; sitzt jemand drin, steigt die Person aus und laeuft weg
func nimm(a:Fahrzeug)->void:
	var s:=Spiel.spieler
	if a.insasse and a.fahrer==null:
		var m:=a.insasse.modell;var p:=a.ausstieg();a.insasse.queue_free();a.insasse=null;var l:=Passant.neu(m);Spiel.leute.add_child(l);l.setze(p,a.rotation.y);Spiel.leute.leute.append(l);l.t=Passant.T.WEG;l.fliehe.call_deferred(s.global_position);Spiel.ruf(l,["He! Mein Auto!","Hilfe! Diebstahl!","Das ist doch nicht zu fassen!"][randi()%3]);Spiel.vergehen("autodiebstahl",p)
	elif a.has_meta("park") and not a.gestohlen:Spiel.vergehen("autoknacken",a.global_position)
	_freigeben(a);a.gestohlen=true;s.einsteigen(a)
func naechstes_auto(p:Vector3,w:=2.9)->Fahrzeug:
	var b:Fahrzeug=null;var bd:=w
	for a in autos:
		if not is_instance_valid(a) or a.leben<=0.0 or a.has_meta("zu"):continue
		var l:=a.global_transform.affine_inverse()*p;var q:=Vector3(clampf(l.x,-float(a.d.W),float(a.d.W)),0,clampf(l.z,-float(a.d.L)*.42,float(a.d.L)*.42));var e:=Vector2(l.x-q.x,l.z-q.z).length()
		if e<bd-1.3 and a._alt_v.length()<7.0:bd=e+1.3;b=a
	return b
