class_name Koerperspiel extends SkeletonModifier3D
## Feinheiten nach der Bewegung: Blick, Zielen, Drehung der Huefte, Neigung, Blinzeln, Sprechen
var f:Figur
var blick_ziel:=Vector3.INF     # Weltpunkt, den die Figur ansieht
var spricht:=false
var ziel_ri:=Vector3.ZERO       # Weltrichtung der Waffe (nur beim Zielen)
var ziel_menge:=0.0
var unten:=0.0                  # Huefte gegen Oberkoerper verdreht (Winkel)
var neigung:=0.0;var neigung_vor:=0.0 # zur Seite in Kurven, nach vorn beim Beschleunigen und nach hinten beim Bremsen
var _b:=Vector2.ZERO;var _t:=0.0;var _blinz:=2.0;var _kau:=0.0
var ik:=-1;var ih:=-1;var ikf:=-1;var iw:=-1;var i1:=-1;var i2:=-1;var ihr:=-1;var lider:Array[int]=[]
var vk:=Vector3.ZERO;var vh:=Vector3.ZERO;var lauf_l:=Vector3.ZERO;var rng:=RandomNumberGenerator.new()
var lid_rest:Array[Transform3D]=[]
## Haende an Weltpunkte fuehren (Lenkrad, Kante): Menge 0..1
var hand_l:=Vector3.ZERO;var hand_r:=Vector3.ZERO;var faust_seite:="";var faust_ziel:=Vector3.ZERO;var faust_menge:=0.0;var _wank:=Vector2.ZERO;var _wank_v:=Vector2.ZERO;var _dreh:=0.0;var _dreh_v:=0.0;var hand_menge:=0.0;var hand_bezug:Node3D=null;var hand_zeigt:=Vector3.ZERO;var _hm:=0.0
var fuss_l:=0.0;var fuss_r:=0.0;var fuss_menge:=0.0;var fuss_l_ort:=Vector3.INF;var fuss_r_ort:=Vector3.INF;var _fl:=0.0;var _fr:=0.0;var _fm:=0.0 # Fussanpassung an Stufen und Schraegen
var _arm_i:={}
## Getroffen: Der Oberkoerper zuckt in Stossrichtung zurueck und schwingt aus. seite: -1 links, 1 rechts getroffen
func stoss(ri:Vector3,staerke:float,seite:=0.0)->void:
	if f==null:return
	var l:=f.sk.global_basis.inverse()*ri;l.y=0;l=l.normalized();_wank_v+=Vector2(l.z,-l.x)*staerke*9.0;_dreh_v+=seite*staerke*7.0
func einrichten(fig:Figur)->void:
	f=fig;var s:=f.sk;ik=s.find_bone("Bip01 Neck");ih=s.find_bone("Bip01 Head");ikf=s.find_bone("Bip01 MJaw");iw=s.find_bone("Bip01");i1=s.find_bone("Bip01 Spine1");i2=s.find_bone("Bip01 Spine2");ihr=s.find_bone("Bip01 R Hand")
	for n in ["Bip01 LEyeBlinkTop","Bip01 REyeBlinkTop"]:
		var i:=s.find_bone(n);if i>=0:lider.append(i);lid_rest.append(s.get_bone_rest(i))
	vk=s.get_bone_global_rest(ih).basis.inverse()*Vector3.FORWARD;vh=s.get_bone_global_rest(ih).basis.inverse()*Vector3.UP
	var g:=s.get_bone_global_rest(ihr);lauf_l=g.basis.inverse()*(s.get_bone_global_rest(s.find_bone("Bip01 R Finger2")).origin-g.origin).normalized();rng.randomize();_blinz=rng.randf_range(.5,4.0)
func _glied(s:Skeleton3D,ia:int,ib:int,ic:int,ziel:Vector3,pol:Vector3,menge:float)->void:
	var pa:=s.get_bone_global_pose(ia).origin;var pb:=s.get_bone_global_pose(ib).origin;var pc:=s.get_bone_global_pose(ic).origin;var la:=pa.distance_to(pb);var lb:=pb.distance_to(pc);var d:=ziel-pa;var l:=clampf(d.length(),absf(la-lb)+.02,la+lb-.006);var ri:=d.normalized()
	var ca:=clampf((la*la+l*l-lb*lb)/(2.0*la*l),-1.0,1.0);var q:=(pol-ri*pol.dot(ri)).normalized();var e:=pa+(ri*ca+q*sqrt(1.0-ca*ca))*la
	var q1:=Quaternion((pb-pa).normalized(),(e-pa).normalized());_drehe_global(s,ia,Quaternion.IDENTITY.slerp(q1,menge))
	pb=s.get_bone_global_pose(ib).origin;pc=s.get_bone_global_pose(ic).origin;var z2:=pc.lerp(pa+ri*l,menge);var q2:=Quaternion((pc-pb).normalized(),(z2-pb).normalized());_drehe_global(s,ib,q2)
## Beide Fuesse auf den wirklichen Boden stellen: Die Huefte sinkt zum tieferen Fuss, das andere Knie beugt sich
func _fuesse(s:Skeleton3D,dt:float)->void:
	var k:=1.0-exp(-dt*13.0);_fl=lerpf(_fl,clampf(fuss_l,-.34,.34),k);_fr=lerpf(_fr,clampf(fuss_r,-.34,.34),k);_fm=lerpf(_fm,fuss_menge,1.0-exp(-dt*8.0))
	for x in ["L","R"]:
		if not _arm_i.has("b"+x):_arm_i["b"+x]=[s.find_bone("Bip01 %s Thigh"%x),s.find_bone("Bip01 %s Calf"%x),s.find_bone("Bip01 %s Foot"%x)]
	var l:Array=_arm_i.bL;var r:Array=_arm_i.bR;var gl:=s.get_bone_global_pose(l[2]);var gr:=s.get_bone_global_pose(r[2]);fuss_l_ort=s.global_transform*gl.origin;fuss_r_ort=s.global_transform*gr.origin
	if absf(_fl)+absf(_fr)<.012 or _fm<.02:return
	var tief:=minf(0.0,minf(_fl,_fr))*_fm;var w:=s.get_bone_global_pose(iw);w.origin.y+=tief;s.set_bone_global_pose(iw,w)
	for x in [[l,gl,_fl],[r,gr,_fr]]:
		var i:Array=x[0];var g:Transform3D=x[1];_glied(s,i[0],i[1],i[2],g.origin+Vector3.UP*float(x[2])*_fm,Vector3(0,.1,-1.0),1.0)
		var n:=s.get_bone_global_pose(i[2]);n.basis=g.basis;s.set_bone_global_pose(i[2],n)
func _drehe_global(s:Skeleton3D,i:int,q:Quaternion)->void:
	var g:=s.get_bone_global_pose(i);g.basis=Basis(q)*g.basis;s.set_bone_global_pose(i,g)
func _process_modification_with_delta(dt:float)->void:
	var s:=get_skeleton();if s==null or f==null:return
	_t+=dt;var nah:=f.fern<30.0
	if absf(unten)>.01:_drehe_global(s,iw,Quaternion(Vector3.UP,unten));_drehe_global(s,i1,Quaternion(Vector3.UP,-unten))
	if absf(neigung_vor)>.005:_drehe_global(s,iw,Quaternion(Vector3.RIGHT,-neigung_vor));_drehe_global(s,ik,Quaternion(Vector3.RIGHT,neigung_vor*.7))
	if absf(neigung)>.005:_drehe_global(s,iw,Quaternion(Vector3.BACK,neigung))
	if _fm>.01 or fuss_menge>.01:_fuesse(s,dt)
	if ziel_menge>.02 and ziel_ri!=Vector3.ZERO:
		var soll:Vector3=(s.global_basis.inverse()*ziel_ri).normalized()
		for k in 2:
			var ist:=(s.get_bone_global_pose(ihr).basis*lauf_l).normalized();var q:=Quaternion(ist,soll);if q.get_angle()>1.4:q=Quaternion(q.get_axis(),1.4)
			_drehe_global(s,i1 if k==0 else i2,Quaternion.IDENTITY.slerp(q,ziel_menge*(1.0 if k==1 else .6)))
	if _wank_v.length_squared()+_wank.length_squared()+_dreh_v*_dreh_v>.00004:
		_wank_v+=(-_wank*190.0-_wank_v*15.0)*dt;_wank=(_wank+_wank_v*dt).limit_length(.62);_dreh_v+=(-_dreh*170.0-_dreh_v*15.0)*dt;_dreh=clampf(_dreh+_dreh_v*dt,-.5,.5)
		var q:=Quaternion(Vector3.RIGHT,_wank.x)*Quaternion(Vector3.BACK,_wank.y)*Quaternion(Vector3.UP,_dreh)
		for x in [[i1,.35],[i2,.35],[ik,.45]]:_drehe_global(s,x[0],Quaternion.IDENTITY.slerp(q,x[1]))
	if faust_menge>.02:
		var z:=s.global_transform.affine_inverse()*faust_ziel;var bein_:=faust_seite.ends_with("Foot");var k:=faust_seite.left(1);var key:="f"+faust_seite
		if not _arm_i.has(key):_arm_i[key]=[s.find_bone("Bip01 %s %s"%[k,"Thigh" if bein_ else "UpperArm"]),s.find_bone("Bip01 %s %s"%[k,"Calf" if bein_ else "Forearm"]),s.find_bone("Bip01 "+faust_seite)]
		var i:Array=_arm_i[key];_glied(s,i[0],i[1],i[2],z,Vector3(0,.5,-1.0) if bein_ else Vector3(-.5 if k=="L" else .5,-.8,.1),faust_menge)
	_hm=lerpf(_hm,hand_menge,1.0-exp(-dt*14.0))
	if _hm>.02:
		var inv:=s.global_transform.affine_inverse();if hand_bezug and is_instance_valid(hand_bezug):inv=inv*hand_bezug.global_transform
		for x in [["L",hand_l,Vector3(-.6,-.9,.35)],["R",hand_r,Vector3(.6,-.9,.35)]]:
			if not _arm_i.has(x[0]):_arm_i[x[0]]=[s.find_bone("Bip01 %s UpperArm"%x[0]),s.find_bone("Bip01 %s Forearm"%x[0]),s.find_bone("Bip01 %s Hand"%x[0])]
			var i:Array=_arm_i[x[0]];_glied(s,i[0],i[1],i[2],inv*(x[1] as Vector3),x[2],_hm)
		if hand_zeigt!=Vector3.ZERO:_drehe_global(s,ihr,Quaternion((s.get_bone_global_pose(ihr).basis*lauf_l).normalized(),(s.global_basis.inverse()*hand_zeigt).normalized()))
	if not nah:return
	var zb:=Vector2.ZERO
	if blick_ziel!=Vector3.INF:
		var kp:=s.global_transform*s.get_bone_global_pose(ih).origin;var d:=s.global_basis.inverse()*(blick_ziel-kp);var y:=atan2(-d.x,-d.z);var p:=atan2(d.y,Vector2(d.x,d.z).length())
		if absf(y)<2.1:zb=Vector2(clampf(y,-1.15,1.15),clampf(p,-.5,.5))
	_b=_b.lerp(zb,1.0-exp(-dt*5.5))
	if _b.length()>.01 and ziel_menge<.5:
		var ist:=s.get_bone_global_pose(ih).basis*vk;var iy:=atan2(-ist.x,-ist.z);var ip:=atan2(ist.y,Vector2(ist.x,ist.z).length());var a:=clampf(_b.length()*8.0,0.0,1.0);var dy:=(_b.x-iy)*a;var dp:=(_b.y-ip)*a*.8
		for x in [[ik,.4],[ih,.6]]:
			var r:=Basis(Vector3.UP,(_b.x if x[0]==ih else _b.x*.5))*Vector3.RIGHT;_drehe_global(s,x[0],Quaternion(Vector3.UP,dy*x[1])*Quaternion(r,dp*x[1]))
	if f.fern>16.0:return
	_blinz-=dt;var zu:=0.0
	if _blinz<.14:zu=1.0-absf(_blinz-.07)/.07
	if _blinz<=0.0:_blinz=rng.randf_range(1.8,5.5)
	if zu>.05:
		for j in lider.size():_drehe_global(s,lider[j],Quaternion((s.get_bone_global_pose(ih).basis*vk).cross(s.get_bone_global_pose(ih).basis*vh).normalized(),-zu*.62))
	var m:=0.0
	if spricht:m=(.5+.5*sin(_t*17.0+sin(_t*5.3)*2.0))*(.35+.65*absf(sin(_t*2.9+.4*sin(_t*7.1))))
	_kau=lerpf(_kau,m,1.0-exp(-dt*18.0))
	if _kau>.02 and ikf>=0:_drehe_global(s,ikf,Quaternion((s.get_bone_global_pose(ih).basis*vk).cross(s.get_bone_global_pose(ih).basis*vh).normalized(),-_kau*.16))
