class_name Puppe extends Node
## Fallphysik: Wer k. o. geht, faellt als Gliederpuppe, passend zu Schlag, Schuss oder Aufprall, und bleibt an Bordsteinen und Kanten liegen.
## Beim Aufwachen geht der Koerper weich in die normale Bewegung ueber.
const MAX:=9
## Knochen, Ende, Halbmesser, Gewicht, Gelenk ("" lose, k Kugel, s Scharnier, h Huefte und Ruecken), Spielraum in Grad (Kugel: Schwenk, Drehung; sonst von, bis um die Querachse; nachmessen mit beugung())
const TEILE:=[["Pelvis","Spine1",.125,14.0,"",0,0],["Spine1","Neck",.135,20.0,"h",-10,34],["Head","",.105,5.0,"k",26,24],
	["L UpperArm","L Forearm",.050,2.6,"k",70,40],["L Forearm","L Hand",.043,2.0,"s",-115,6],["R UpperArm","R Forearm",.050,2.6,"k",70,40],["R Forearm","R Hand",.043,2.0,"s",-115,6],
	["L Thigh","L Calf",.075,8.0,"h",-95,9],["L Calf","L Foot",.055,4.2,"s",-3,110],["R Thigh","R Calf",.075,8.0,"h",-95,9],["R Calf","R Foot",.055,4.2,"s",-3,110]]
static var alle:Array[Puppe]=[]
var fig:Figur;var sim:PhysicalBoneSimulator3D;var teile:Array[PhysicalBone3D]=[];var t:=0.0;var _ende:=-1.0
## v: Geschwindigkeit des ganzen Koerpers; stoss: Kraftstoss an der getroffenen Stelle. Falsch, wenn schon viele liegen oder niemand zusieht.
static func los(f:Figur,v:Vector3,stoss:Vector3,ort:Vector3)->bool:
	alle=alle.filter(func(p):return is_instance_valid(p) and not p.is_queued_for_deletion())
	if f==null or not f.is_inside_tree() or f.fern>60.0 or alle.size()>=MAX or f.has_meta("puppe"):return false
	var p:=Puppe.new();p.fig=f;f.set_meta("puppe",p);f.add_child(p);p._bauen(v,stoss,ort);alle.append(p);return true
static func von(f:Figur)->Puppe:
	var p:Variant=f.get_meta("puppe") if f and f.has_meta("puppe") else null;return p if is_instance_valid(p) else null
func _knochen(n:String)->Transform3D:return fig.sk.global_transform*fig.sk.get_bone_global_pose(fig.sk.find_bone("Bip01 "+n))
func _bauen(v:Vector3,stoss:Vector3,ort:Vector3)->void:
	sim=PhysicalBoneSimulator3D.new();fig.sk.add_child(sim);var nah:PhysicalBone3D=null;var nd:=1e9;var quer:=fig.global_basis.x.normalized()
	for e:Array in TEILE:
		var g:=_knochen(e[0]);g.basis=g.basis.orthonormalized();var ende:Vector3=_knochen(e[1]).origin if e[1]!="" else g.origin+g.basis*(g.basis.inverse()*Vector3.UP)*.17
		if e[0]=="Head":ende=g.origin+(g.origin-_knochen("Neck").origin).normalized()*.17
		var l:=maxf(g.origin.distance_to(ende),.08);var ri:=(ende-g.origin)/l;var b:=PhysicalBone3D.new();b.bone_name="Bip01 "+e[0];b.name="K_"+String(e[0]).replace(" ","_")
		# Rumpf der Laenge nach (y), Gelenkachse am Knochenanfang
		var hilf:=quer if absf(ri.dot(quer))<.9 else Vector3.FORWARD;var by:=Basis(hilf.cross(ri).cross(ri).normalized()*-1.0,ri,Vector3.ZERO);by.z=by.x.cross(by.y);var mitte:=Transform3D(by,g.origin+ri*l*.5);b.body_offset=g.affine_inverse()*mitte
		var j:=Basis()
		if e[4]=="s" or e[4]=="h":var a:=(quer-ri*quer.dot(ri)).normalized();j=Basis(ri,a.cross(ri),a)
		else:j=Basis(ri,by.x,ri.cross(by.x))
		b.joint_offset=mitte.affine_inverse()*Transform3D(j,g.origin)
		var c:=CollisionShape3D.new();var k:=CapsuleShape3D.new();k.radius=e[2];k.height=maxf(l+float(e[2])*.9,float(e[2])*2.05);c.shape=k;b.add_child(c);b.mass=e[3];b.friction=.85;b.bounce=.02;b.linear_damp=.12;b.angular_damp=1.6;b.collision_layer=0;b.collision_mask=1|4|8;b.can_sleep=true
		sim.add_child(b)
		if e[4]=="k":b.joint_type=PhysicalBone3D.JOINT_TYPE_CONE;b.set("joint_constraints/swing_span",float(e[5]));b.set("joint_constraints/twist_span",float(e[6]))
		elif e[4]=="s":b.joint_type=PhysicalBone3D.JOINT_TYPE_HINGE;b.set("joint_constraints/angular_limit_enabled",true);b.set("joint_constraints/angular_limit_lower",float(e[5]));b.set("joint_constraints/angular_limit_upper",float(e[6]))
		elif e[4]=="h":
			b.joint_type=PhysicalBone3D.JOINT_TYPE_6DOF
			for x in [["x",-14.0,14.0],["y",-16.0,16.0],["z",0.0,0.0]]:
				b.set("joint_constraints/%s/angular_limit_enabled"%x[0],true);b.set("joint_constraints/%s/linear_limit_enabled"%x[0],true)
				if x[0]!="z":b.set("joint_constraints/%s/angular_limit_lower"%x[0],x[1]);b.set("joint_constraints/%s/angular_limit_upper"%x[0],x[2])
			b.set("joint_constraints/z/angular_limit_lower",float(e[5]));b.set("joint_constraints/z/angular_limit_upper",float(e[6]))
		teile.append(b);var d:=mitte.origin.distance_to(ort) if ort!=Vector3.ZERO else (0.0 if e[0]=="Spine1" else 1.0)
		if d<nd:nd=d;nah=b
	sim.physical_bones_start_simulation();_ruhe_b=(fig.sk.global_transform*fig.sk.get_bone_global_pose(fig.sk.find_bone("Bip01 Pelvis"))*teile[0].body_offset).basis.orthonormalized();_quer=quer
	for b in teile:b.linear_velocity=v+Vector3(randf_range(-.2,.2),0,randf_range(-.2,.2));b.angular_velocity=Vector3(randf_range(-1,1),randf_range(-1,1),randf_range(-1,1))
	if stoss.length()>.01 and nah:nah.linear_velocity+=(stoss/nah.mass).limit_length(9.0);teile[1].linear_velocity+=(stoss*.35/teile[1].mass).limit_length(4.0)
## Beugung gegenueber dem Nachbarteil in Grad: Knie (nach hinten positiv), Huefte und Ruecken (nach vorn positiv), Ellbogen (nach vorn positiv)
func beugung()->Dictionary:
	var q:=teile[0].global_basis*(_ruhe_b.inverse()*_quer);var ri:=func(i:int)->Vector3:return teile[i].global_basis.y*(1.0 if i<3 else 1.0)
	var w:=func(a:Vector3,b:Vector3)->float:return rad_to_deg(a.signed_angle_to(b,q))
	return {"knie_l":-w.call(ri.call(7),ri.call(8)),"knie_r":-w.call(ri.call(9),ri.call(10)),"huefte_l":w.call(-ri.call(0),ri.call(7)),"huefte_r":w.call(-ri.call(0),ri.call(9)),"ruecken":-w.call(ri.call(0),ri.call(1)),"arm_l":w.call(ri.call(3),ri.call(4))}
var _ruhe_b:=Basis();var _quer:=Vector3.RIGHT
func mitte()->Vector3:return teile[0].global_position if not teile.is_empty() else fig.global_position
func _physics_process(dt:float)->void:
	t+=dt
	if _ende>=0.0:
		_ende+=dt/.55;sim.influence=1.0-smoothstep(0.0,1.0,_ende)
		if _ende>=1.0:sim.physical_bones_stop_simulation();sim.queue_free();fig.remove_meta("puppe");queue_free()
		return
	for b in teile:   # Notbremse gegen Ausreisser der Physik
		if b.linear_velocity.length()>16.0:b.linear_velocity=b.linear_velocity.limit_length(16.0)
		if b.angular_velocity.length()>14.0:b.angular_velocity=b.angular_velocity.limit_length(14.0)
	# Der Besitzer bleibt beim Koerper, damit Kamera, Zeugen und Aufwachen den richtigen Ort kennen
	var w:=fig.get_parent() as Node3D
	if w and int(t*60.0)%6==0:
		var m:=mitte();var y:=m.y-.12;if Welt.aktuell:y=maxf(Welt.aktuell.boden_y(m.x,m.z),m.y-.45)
		if m.is_finite():w.global_position=Vector3(m.x,y,m.z)
## Weich zurueck in die normale Bewegung
func aufstehen(sofort:=false)->void:
	if sofort:sim.physical_bones_stop_simulation();sim.free();fig.remove_meta("puppe");queue_free()
	elif _ende<0.0:_ende=0.0
