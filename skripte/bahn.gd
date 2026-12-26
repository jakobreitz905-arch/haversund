class_name Bahn extends AnimatableBody3D
## Die Hafenbahn pendelt auf der Straße "Am Kai"
var p:PackedVector3Array=[];var s:=60.0;var ri:=1.0;var v:=0.0;var L:=0.0;var halt:=0.0;var stopps:=[24.0,118.0,238.0,356.0,452.0];var da:=false;var bild:MeshInstance3D;var _n:=0;var _ton:AudioStreamPlayer3D;var gast:Array[Figur]=[]
func aufbauen(w:Welt)->void:
	collision_layer=4;collision_mask=0;sync_to_physics=false;var li:Array=[]
	for x in w.daten.strassen:if x.name=="Am Kai":
		for q in x.p:
			var v2:=Vector2(q[0],q[1]);if li.is_empty() or v2.distance_to(li[li.size()-1])>1.0:li.append(v2)
	var q2:=Netz.kuerze(PackedVector2Array(li),12.0,12.0)
	for i in q2.size():
		if i>0:var n:=int(q2[i].distance_to(q2[i-1])/4.0)+1;for k in range(1,n+1):var u:=q2[i-1].lerp(q2[i],float(k)/n);p.append(Vector3(u.x,w.hoehe(u.x,u.y),u.y))
		else:p.append(Vector3(q2[0].x,w.hoehe(q2[0].x,q2[0].y),q2[0].y))
	L=Netz.l3(p);bild=MeshInstance3D.new();bild.mesh=load("res://stadt/vorlagen/bahn.res");bild.set_instance_shader_parameter("lack",Color(.55,.07,.05));bild.set_instance_shader_parameter("lichter",Vector4.ZERO);bild.visibility_range_end=360.0;add_child(bild)
	var k:=CollisionShape3D.new();var b:=BoxShape3D.new();b.size=Vector3(2.24,3.2,13.2);k.shape=b;k.position.y=1.75;add_child(k);da=true;_setze()
func _setze()->void:
	var a:=Verkehr.punkt(p,s-4.2);var b:=Verkehr.punkt(p,s+4.2);var x:=(b-a).normalized();global_transform=Transform3D(Basis.looking_at(-x*ri,Vector3.UP),(a+b)*.5)
func _physics_process(dt:float)->void:
	if not da or Spiel.spieler==null:return
	_n+=1;if halt>0.0:
		halt-=dt;if halt<=0.0 and global_position.distance_to(Spiel.spieler.global_position)<70.0:Ton.spiele3d("bahnglocke",global_position+Vector3.UP*2.0,-2.0,1.0,90.0)
		return
	var soll:=8.0
	for x in stopps:
		var d:float=(x-s)*ri;if d>.0 and d<16.0:
			soll=minf(soll,maxf(.5,sqrt(2.0*1.5*d)));if d<.25:halt=7.0;s+=ri*.3;v=0.0;return
	if (s>L-9.0 and ri>0.0) or (s<9.0 and ri<0.0):ri=-ri;halt=8.0;v=0.0;_setze();reset_physics_interpolation();return
	if _n%6==0:
		_frei=true;_schieb=false;var f:=-global_basis.z*-1.0;var alle:Array=get_tree().get_nodes_in_group("leute");alle.append(Spiel.spieler);alle.append_array(Spiel.verkehr.autos)
		for m in alle:
			if not is_instance_valid(m):continue
			var d:Vector3=m.global_position-global_position;var a:=d.dot(f);if a>5.0 and a<20.0 and absf(d.dot(f.cross(Vector3.UP)))<(2.0 if m is Fahrzeug else 1.5):
				_frei=false;if m is Fahrzeug:_schieb=true
				break
		if not _frei and _bim<=0.0:_bim=3.0;Ton.spiele3d("bahnglocke",global_position+Vector3.UP*2.0,0.0,1.0,90.0)
		var c:=get_viewport().get_camera_3d();var nah:=c!=null and c.global_position.distance_to(global_position)<70.0
		if nah and _ton==null and Ton.hat("bahnfahrt"):_ton=Ton.schleife("bahnfahrt",self,-60.0,75.0);_ton.play()
		elif not nah and _ton:_ton.queue_free();_ton=null
		bild.set_instance_shader_parameter("lichter",Vector4(1.0 if Zeit.lampen>.015 else 0.0,0,0,0))
	_bim-=dt;_steht=_steht+dt if not _frei else 0.0
	if not _frei:soll=1.3 if _schieb and _steht>6.0 else 0.0 # Autos auf den Gleisen werden nach einer Weile sanft beiseite geschoben
	v=move_toward(v,soll,dt*(2.6 if soll<v else 1.1));s+=v*ri*dt;_setze();if _ton:_ton.volume_db=linear_to_db(clampf(v/9.0,.002,.8));_ton.pitch_scale=.8+v*.03
var _frei:=true;var _schieb:=false;var _steht:=0.0;var _bim:=0.0
func schaden(_m:float,_d:Node3D,_a:="",_o:=Vector3.ZERO)->void:pass
