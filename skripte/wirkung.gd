extends Node3D
## Kleine Effekte: Muendungsfeuer, Funken, Staub, Spritzer, Rauch, Einschussloecher
var _teile:={};var _i:={};var _loch:Array[Decal]=[];var _li:=0;var _licht:OmniLight3D;var _lt:=0.0;var _spur:Array[MeshInstance3D]=[];var _si:=0
var _weich:GradientTexture2D;var _mat:={}
func _ready()->void:
	_weich=GradientTexture2D.new();_weich.width=64;_weich.height=64;_weich.fill=GradientTexture2D.FILL_RADIAL;_weich.fill_from=Vector2(.5,.5);_weich.fill_to=Vector2(.5,0.0);var g:=Gradient.new();g.set_color(0,Color(1,1,1,1));g.set_color(1,Color(1,1,1,0));g.add_point(.45,Color(1,1,1,.55));_weich.gradient=g
	_licht=OmniLight3D.new();_licht.omni_range=7.0;_licht.visible=false;_licht.light_color=Color(1,.72,.38);_licht.shadow_enabled=false;add_child(_licht)
	_bau("splitter",16,.8,Vector2(1.6,4.2),55.0,-9.8,.045,false,4);_bau("qualm",22,2.6,Vector2(1.0,3.4),70.0,1.1,1.15,false,2);_bau("feuer",26,.75,Vector2(2.5,7.5),80.0,1.0,.75,true,2);_bau("pfuetze",9,.42,Vector2(.7,1.9),52.0,-9.8,.032,false,4);_bau("atem",5,1.2,Vector2(.18,.42),14.0,.12,.13,false,3);_bau("funken",14,.35,Vector2(2.0,5.0),40.0,-9.0,.022,true,4);_bau("blasen",12,1.9,Vector2(.25,.9),34.0,.9,.055,false,6);_bau("staub",9,.9,Vector2(.4,1.4),35.0,.3,.22,false,4);_bau("rauch",6,1.3,Vector2(.2,.7),20.0,.5,.16,false,4);_bau("spritzer",22,.7,Vector2(1.6,3.8),32.0,-9.8,.055,false,4);_bau("stoss",6,.22,Vector2(.3,1.0),180.0,0.0,.10,false,3)
	for i in 26:
		var d:=Decal.new();d.size=Vector3(.09,.12,.09);d.texture_albedo=_weich;d.modulate=Color(.03,.03,.03);d.albedo_mix=.95;d.visible=false;d.distance_fade_enabled=true;d.distance_fade_begin=18.0;d.distance_fade_length=8.0;add_child(d);_loch.append(d)
	for i in 6:
		var m:=MeshInstance3D.new();var b:=BoxMesh.new();b.size=Vector3(.014,.014,1.0);m.mesh=b;var sm:=StandardMaterial3D.new();sm.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED;sm.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA;sm.blend_mode=BaseMaterial3D.BLEND_MODE_ADD;m.material_override=sm;m.visible=false;m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;add_child(m);_spur.append(m)
func _bau(n:String,zahl:int,dauer:float,v:Vector2,streu:float,schwer:float,groesse:float,hell:bool,anzahl:int)->void:
	_teile[n]=[];_i[n]=0;var sm:=StandardMaterial3D.new();sm.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED;sm.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA;sm.billboard_mode=BaseMaterial3D.BILLBOARD_PARTICLES;sm.vertex_color_use_as_albedo=true;sm.albedo_texture=_weich;sm.disable_receive_shadows=true;sm.disable_fog=false
	if hell:sm.blend_mode=BaseMaterial3D.BLEND_MODE_ADD
	_mat[n]=sm
	for k in anzahl:
		var p:=CPUParticles3D.new();p.emitting=false;p.one_shot=true;p.explosiveness=.92;p.amount=zahl;p.lifetime=dauer;p.direction=Vector3.UP;p.spread=streu;p.initial_velocity_min=v.x;p.initial_velocity_max=v.y;p.gravity=Vector3(0,schwer,0);p.scale_amount_min=.6;p.scale_amount_max=1.3;p.local_coords=false
		var q:=QuadMesh.new();q.size=Vector2(groesse,groesse);q.material=sm;p.mesh=q;var c:=Curve.new();c.add_point(Vector2(0,.5));c.add_point(Vector2(.3,1.0));c.add_point(Vector2(1,1.6 if not hell else .2));p.scale_amount_curve=c;var gr:=Gradient.new();gr.set_color(0,Color(1,1,1,.9 if hell else .5));gr.set_color(1,Color(1,1,1,0));p.color_ramp=gr;p.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;add_child(p);_teile[n].append(p)
func _los(n:String,ort:Vector3,ri:Vector3,farbe:Color,hell:float)->void:
	var l:Array=_teile[n];var p:CPUParticles3D=l[_i[n]];_i[n]=(_i[n]+1)%l.size();p.global_position=ort;p.direction=ri;var b:=hell*Zeit.vor/maxf(Zeit.belichtung*Zeit.anpassung,.5);(_mat[n] as StandardMaterial3D).albedo_color=Color(farbe.r*b,farbe.g*b,farbe.b*b,farbe.a);p.restart()
func splitter(ort:Vector3)->void:_los("splitter",ort,Vector3.UP,Color(.62,.70,.72,.9),.6)
func explosion(ort:Vector3)->void:
	_los("feuer",ort,Vector3.UP,Color(1,.52,.16),9.0);_los("funken",ort,Vector3.UP,Color(1,.75,.4),7.0);_los("qualm",ort+Vector3.UP*.6,Vector3.UP,Color(.07,.065,.06,.85),.5);splitter(ort)
	_licht.global_position=ort+Vector3.UP;_licht.omni_range=22.0;_licht.light_energy=26.0*Zeit.vor/maxf(Zeit.belichtung,1.0);_licht.visible=true;_lt=.22;get_tree().create_timer(.3).timeout.connect(func():_licht.omni_range=7.0)
## Jeden Effekt einmal kurz zeigen (Vorwaermen beim Laden)
func probe(o:Vector3)->void:
	for n:String in _teile:_los(n,o,Vector3.UP,Color(1,1,1,.02),.01)
	_loch[0].global_position=o;_loch[0].visible=true;var m:=_spur[0];m.global_position=o;m.visible=true;_licht.global_position=o;_licht.light_energy=.01;_licht.visible=true;_lt=.1
	get_tree().create_timer(.4).timeout.connect(func():_loch[0].visible=false;m.visible=false)
## Schritte auf nassem Pflaster und Atem in kalter Luft
func pfuetze(ort:Vector3,s:float)->void:_los("pfuetze",ort,Vector3.UP,Color(.85,.92,1.0,.5*s),.55)
func atem(ort:Vector3,ri:Vector3)->void:_los("atem",ort,ri+Vector3.UP*.25,Color(.9,.94,1.0,.16),.42)
func muendungsfeuer(ort:Vector3,ri:Vector3)->void:
	_los("funken",ort,ri,Color(1,.7,.3),5.0);_los("rauch",ort,ri+Vector3.UP*.3,Color(.8,.8,.8,.35),.45);_licht.global_position=ort+ri*.15;_licht.light_energy=6.0*Zeit.vor/maxf(Zeit.belichtung,1.0);_licht.visible=true;_lt=.05
func funken(ort:Vector3,n:Vector3)->void:_los("funken",ort+n*.02,n,Color(1,.75,.4),4.0)
func stoss(ort:Vector3)->void:_los("stoss",ort,Vector3.UP,Color(.9,.88,.84,.35),.5)
func staub(ort:Vector3,n:Vector3=Vector3.UP)->void:_los("staub",ort,n,Color(.66,.60,.52,.5),.42)
func rauch(ort:Vector3)->void:_los("rauch",ort,Vector3.UP,Color(.30,.30,.32,.5),.35)
func spritzer(ort:Vector3,s:float)->void:_los("spritzer",ort,Vector3.UP,Color(.85,.92,1.0,.6*clampf(s+.3,0,1)),.55)
func blasen(ort:Vector3,s:=1.0)->void:_los("blasen",ort,Vector3.UP,Color(.80,.96,1.0,.75*s),.5)
func einschlag(ort:Vector3,n:Vector3)->void:
	staub(ort+n*.03,n);if randf()<.35:funken(ort,n)
	var d:=_loch[_li];_li=(_li+1)%_loch.size();d.global_position=ort;d.global_basis=Basis(Quaternion(Vector3.UP,n)) if absf(n.dot(Vector3.UP))<.999 else Basis();d.visible=true
func spur(a:Vector3,b:Vector3)->void:
	var l:=a.distance_to(b);if l<2.0:return
	var m:=_spur[_si];_si=(_si+1)%_spur.size();var s:=minf(l*.6,9.0);var r:=(b-a).normalized();m.global_position=a+r*(1.0+s*.5);m.look_at(b,Vector3.UP if absf(r.y)<.98 else Vector3.RIGHT);m.scale=Vector3(1,1,s);var e:=2.2*Zeit.vor/maxf(Zeit.belichtung*Zeit.anpassung,.5);(m.material_override as StandardMaterial3D).albedo_color=Color(e,e*.8,e*.5,.5);m.visible=true
	var t:=create_tween();t.tween_property(m,"global_position",a+r*maxf(l-s*.5,1.0),clampf(l/260.0,.03,.14));t.tween_callback(func():m.visible=false)
func _process(dt:float)->void:
	if _lt>0.0:
		_lt-=dt
		if _lt<=0.0:_licht.visible=false
