class_name Regen extends Node3D
## Fallender Regen und Tropfenringe rund um die Kamera, dazu Gewitter mit Blitz und Donner
const TROPFEN:=3400
const RINGE:=260
var _st:MultiMeshInstance3D;var _ri:MultiMeshInstance3D;var _ms:ShaderMaterial;var _mr:ShaderMaterial
var _fall:=0.0;var _drift:=Vector2.ZERO;var _uhr:=0.0;var _bis_blitz:=5.0;var _folge:Array=[];var _folge_t:=0.0;var _donner:=-1.0;var _nah:=1.0
func _ready()->void:
	var a:=ArrayMesh.new();var d:=[];d.resize(Mesh.ARRAY_MAX);d[Mesh.ARRAY_VERTEX]=PackedVector3Array([Vector3(-.5,0,0),Vector3(.5,0,0),Vector3(.5,1,0),Vector3(-.5,1,0)]);d[Mesh.ARRAY_INDEX]=PackedInt32Array([0,1,2,0,2,3]);a.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,d)
	var b:=PlaneMesh.new();b.size=Vector2.ONE
	_ms=ShaderMaterial.new();_ms.shader=load("res://shader/regen.gdshader");_mr=ShaderMaterial.new();_mr.shader=load("res://shader/tropfen.gdshader")
	_st=_bau(a,TROPFEN,_ms);_ri=_bau(b,RINGE,_mr)
func _bau(m:Mesh,n:int,mat:ShaderMaterial)->MultiMeshInstance3D:
	var mm:=MultiMesh.new();mm.transform_format=MultiMesh.TRANSFORM_3D;mm.mesh=m;mm.instance_count=n
	for i in n:mm.set_instance_transform(i,Transform3D())
	var x:=MultiMeshInstance3D.new();x.multimesh=mm;x.material_override=mat;x.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;x.custom_aabb=AABB(Vector3(-3000,-100,-3000),Vector3(6000,400,6000));x.physics_interpolation_mode=Node.PHYSICS_INTERPOLATION_MODE_OFF;x.visible=false;add_child(x);return x
func _process(dt:float)->void:
	var r:=Zeit.regen;var an:=r>.02;_st.visible=an;_ri.visible=an
	if an:
		var w:=Vector2(Zeit.wind.x,Zeit.wind.y)*(1.6+Zeit.sturm*3.2);_fall=fmod(_fall+dt*9.0,100000.0);_drift+=w*dt;_uhr=fmod(_uhr+dt,3000.0)
		var g:float=[.45,.75,1.0,1.0][Einstellungen.stufe];_st.multimesh.visible_instance_count=int(TROPFEN*g*clampf(r*1.1,.15,1.0));_ri.multimesh.visible_instance_count=int(RINGE*g*clampf(r*1.1,.15,1.0))
		_ms.set_shader_parameter("fall",_fall);_ms.set_shader_parameter("drift",_drift);_ms.set_shader_parameter("neigung",w);_ms.set_shader_parameter("staerke",.55+.45*r);_mr.set_shader_parameter("uhr",_uhr);_mr.set_shader_parameter("staerke",.55+.45*r)
	_gewitter(dt)
func _gewitter(dt:float)->void:
	if _donner>0.0:
		_donner-=dt;if _donner<=0.0:Ton.spiele("donner",lerpf(-13.0,-2.0,_nah),randf_range(.88,1.08))
	if not _folge.is_empty():
		_folge_t+=dt;var v:=0.0
		for i in range(_folge.size()-1):
			if _folge_t>=_folge[i][0] and _folge_t<_folge[i+1][0]:v=lerpf(_folge[i][1],_folge[i+1][1],(_folge_t-_folge[i][0])/(_folge[i+1][0]-_folge[i][0]))
		Zeit.blitz=v*_nah
		if _folge_t>=_folge[_folge.size()-1][0]:_folge=[];Zeit.blitz=0.0
	elif Zeit.sturm>.5:
		_bis_blitz-=dt
		if _bis_blitz<=0.0:blitz(randf_range(.35,1.0))
## Zwei bis drei kurze Entladungen, der Donner folgt je nach Entfernung
func blitz(nah:float)->void:
	_nah=nah;_bis_blitz=randf_range(6.0,15.0);_folge_t=0.0;_folge=[[0.0,0.0],[.03,1.0],[.09,.25],[.13,.8],[.22,.15]]
	if randf()<.6:_folge.append_array([[.30,.55],[.42,.1]])
	_folge.append([.75,0.0]);_donner=lerpf(3.4,.35,nah)
