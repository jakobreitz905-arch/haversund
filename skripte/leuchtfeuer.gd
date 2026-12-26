class_name Leuchtfeuer extends Node3D
## Das drehende Licht des Leuchtturms
static var da:Leuchtfeuer
var _m:Array[MeshInstance3D]=[];var _mat:ShaderMaterial;var _l:SpotLight3D;var _k:MeshInstance3D;var staerke:=0.0
static func an(w:Node3D)->Leuchtfeuer:
	if da and is_instance_valid(da):return da
	da=Leuchtfeuer.new();w.add_child(da);da.global_position=Vector3(-26,26.3,392);return da
static func aus()->void:
	if da and is_instance_valid(da):da.queue_free()
	da=null
func _ready()->void:
	var sh:=Shader.new();sh.code="shader_type spatial;render_mode unshaded,blend_add,depth_draw_never,cull_disabled,shadows_disabled,fog_disabled;uniform float s=1.0;varying vec3 lp;void vertex(){lp=VERTEX;}void fragment(){float l=clamp(-lp.z/420.0,0.0,1.0);float r=abs(dot(normalize(NORMAL),normalize(VIEW)));ALBEDO=vec3(1.0,.90,.68)*s;ALPHA=pow(r,2.2)*pow(1.0-l,1.7)*.32*smoothstep(.0,.004,l);}"
	_mat=ShaderMaterial.new();_mat.shader=sh;var st:=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES);var n:=24
	for i in n:
		var a:=i*TAU/n;var b:=(i+1)*TAU/n;var p:=func(w:float,z:float,r:float)->Vector3:return Vector3(cos(w)*r,sin(w)*r,z)
		var q:=[p.call(a,-.6,.45),p.call(b,-.6,.45),p.call(b,-420.0,15.0),p.call(a,-420.0,15.0)];var na:=Vector3(cos(a),sin(a),0);var nb:=Vector3(cos(b),sin(b),0)
		for x in [[0,na],[1,nb],[2,nb],[0,na],[2,nb],[3,na]]:st.set_normal(x[1]);st.add_vertex(q[x[0]])
	var me:=st.commit()
	for i in 2:var m:=MeshInstance3D.new();m.mesh=me;m.material_override=_mat;m.rotation.y=PI*i;m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;m.extra_cull_margin=50.0;add_child(m);_m.append(m)
	_k=MeshInstance3D.new();var s:=SphereMesh.new();s.radius=.42;s.height=.84;_k.mesh=s;var sm:=StandardMaterial3D.new();sm.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED;_k.material_override=sm;_k.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;add_child(_k)
	_l=SpotLight3D.new();_l.spot_range=170.0;_l.spot_angle=7.0;_l.spot_attenuation=.7;_l.light_color=Color(1,.92,.74);_l.rotation.x=-.12;_l.shadow_enabled=false;add_child(_l)
func _process(dt:float)->void:
	var nacht:=smoothstep(.02,.09,Zeit.lampen);staerke=move_toward(staerke,nacht,dt*.35);visible=staerke>.01;if not visible:return
	rotation.y=wrapf(rotation.y+dt*.42,-PI,PI);var b:=Zeit.vor/maxf(Zeit.belichtung*Zeit.anpassung,1.0);_mat.set_shader_parameter("s",staerke*b*1.5);(_k.material_override as StandardMaterial3D).albedo_color=Color(1,.93,.76)*(b*9.0*staerke);_l.light_energy=staerke*b*26.0
