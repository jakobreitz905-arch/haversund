class_name Tuer extends Node3D
## Haustuer, die sich oeffnet, wenn jemand davorsteht
var d:Dictionary;var blatt:Node3D;var k:CollisionShape3D;var w:=0.0;var ri:=1.0;var zu_bis:=Callable();var grund:="Abgeschlossen.";var _t:=0.0;var offen:=false;var fest:=false;var _hin:=0.0;var _schwung:=0.0
static func neu(x:Dictionary)->Tuer:
	var t:=Tuer.new();t.d=x;t.name="Tuer_"+x.name;t.position=Vector3(x.p[0],x.p[1],x.p[2]);t.rotation.y=x.dreh;t._bau();return t
func _bau()->void:
	blatt=Node3D.new();add_child(blatt);var m:=MeshInstance3D.new();m.mesh=load("res://stadt/vorlagen/tuer%d.res"%(0 if int(d.art)==0 else 1));m.scale=Vector3(float(d.b)-.03,(float(d.h)-.02)/(2.26 if int(d.art)==0 else 2.10),1.0);m.position.x=.015;m.visibility_range_end=120.0;blatt.add_child(m);var c:=Color(d.farbe[0],d.farbe[1],d.farbe[2]);m.set_instance_shader_parameter("lack",c.linear_to_srgb())
	var b:=AnimatableBody3D.new();b.sync_to_physics=false;b.collision_layer=8;b.collision_mask=0;k=CollisionShape3D.new();var s:=BoxShape3D.new();s.size=Vector3(float(d.b)-.04,float(d.h),.07);k.shape=s;k.position=Vector3(float(d.b)*.5,float(d.h)*.5,0);b.add_child(k);blatt.add_child(b)
func mitte()->Vector3:return global_transform*Vector3(float(d.b)*.5,0,0)
func gesperrt()->bool:return zu_bis.is_valid() and not zu_bis.call()
func _physics_process(dt:float)->void:
	_t-=dt
	if _t<=0.0:
		_t=.12;var m:=mitte();var s:=Spiel.spieler;if s==null or s.global_position.distance_to(m)>45.0:return
		var nah:=false;var seite:=1.0
		if not gesperrt() and not fest:
			var weit:=2.15 if offen else 1.55;var alle:Array=[s];   # etwas Spielraum, damit die Tuer nicht auf und zu zittert
			alle.append_array(get_tree().get_nodes_in_group("leute"));alle.append_array(get_tree().get_nodes_in_group("gegner"))
			for a in alle:
				if a.ko or a.collision_layer==0 or (a is Passant and a.v<.1 and a!=s):continue   # wer nur daneben steht oder sitzt, haelt sie nicht offen
				var o:Vector3=a.global_position-m;if absf(o.y)<1.6 and Vector2(o.x,o.z).length()<weit:nah=true;seite=1.0 if (global_basis.inverse()*o).z>0.0 else -1.0;break
		if nah and not offen:offen=true;ri=seite;Ton.spiele3d("tuer_auf",m+Vector3.UP,-7.0,randf_range(.92,1.08),22.0)
		elif not nah and offen:offen=false;Ton.spiele3d("tuer_zu",m+Vector3.UP,-7.0,randf_range(.92,1.08),22.0)
	var z:=1.62 if offen else 0.0
	if absf(w-z)>.002:_schwung=lerpf(_schwung,1.0 if offen else .75,1.0-exp(-dt*6.0));w=lerpf(w,z,1.0-exp(-dt*6.5*_schwung));blatt.rotation.y=w*ri;k.disabled=w>.05
	else:_schwung=0.0
