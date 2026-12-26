class_name Gras extends Node3D
## Rasen rund um die Kamera: Kacheln zu 8 m, die sich zwei Halmfelder teilen (nah dicht, fern schlicht).
## Wo Gras waechst, steht in stadt/rasen.res; Hoehe, Farbe und Wind macht shader/gras.gdshader.
const T:=8.0
static var _felder:=[];static var _mat:ShaderMaterial
var karte:Image;var kacheln:={};var _frei:Array[MultiMeshInstance3D]=[];var _t:=0.0;var _leer:={}
func _ready()->void:
	name="Gras";karte=load("res://stadt/rasen.res")
	if _mat==null:
		_mat=ShaderMaterial.new();_mat.shader=load("res://shader/gras.gdshader");_mat.set_shader_parameter("rasen",ImageTexture.create_from_image(karte))
		_felder=[_feld(1444,15,true),_feld(1296,9,false)]
## Ein Feld aus n Bueschen mit je k Halmen; fein = Halm aus drei Dreiecken, sonst einem
func _feld(n:int,k:int,fein:bool)->MultiMesh:
	var r:=RandomNumberGenerator.new();r.seed=5;var v:PackedVector3Array=[];var c:PackedFloat32Array=[];var ix:PackedInt32Array=[]
	for i in k:
		var w:=r.randf()*TAU;var a:=r.randf()*TAU;var e:=sqrt(r.randf())*.17;var fu:=Vector3(cos(a)*e,0,sin(a)*e);var s:=Vector3(cos(w),0,sin(w));var nei:=Vector3(-s.z,0,s.x)*r.randf_range(-.10,.10)+Vector3(r.randf_range(-.03,.03),0,r.randf_range(-.03,.03))
		var b:=(.0072 if fein else .0105)*r.randf_range(.8,1.25);var h:=.30;var z:=r.randf();var o:=v.size()
		var pu:=[[-b,0.0],[b,0.0],[0.0,1.0]] if not fein else [[-b,0.0],[b,0.0],[-b*.8,.5],[b*.8,.5],[0.0,1.0]]
		for q in pu:v.append(fu+s*float(q[0])+nei*float(q[1])*float(q[1])+Vector3.UP*h*float(q[1]));c.append_array([fu.x,fu.z,z,q[1]])
		for d in ([0,1,2] if not fein else [0,1,2,1,3,2,2,3,4]):ix.append(o+d)
	var ar:=[];ar.resize(Mesh.ARRAY_MAX);ar[Mesh.ARRAY_VERTEX]=v;ar[Mesh.ARRAY_CUSTOM0]=c;ar[Mesh.ARRAY_INDEX]=ix
	var m:=ArrayMesh.new();m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,ar,[],{},Mesh.ARRAY_CUSTOM_RGBA_FLOAT<<Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT);m.surface_set_material(0,_mat)
	var mm:=MultiMesh.new();mm.transform_format=MultiMesh.TRANSFORM_3D;mm.mesh=m;mm.instance_count=n;var g:=int(sqrt(float(n)));var d2:=T/g
	for i in n:mm.set_instance_transform(i,Transform3D(Basis(Vector3.UP,r.randf()*TAU),Vector3(-T*.5+(i%g+r.randf())*d2,0,-T*.5+(i/g+r.randf())*d2)))
	return mm
## Waechst in dieser Kachel ueberhaupt etwas?
func _bewachsen(k:Vector2i)->bool:
	if _leer.has(k):return not _leer[k]
	var n:=0
	for j in 8:for i in 8:
		var x:=int((k.x*T+i+.5+512.0)*2.0);var y:=int((k.y*T+j+.5+512.0)*2.0)
		if x>=0 and y>=0 and x<2048 and y<2048 and karte.get_pixel(x,y).r>.2:n+=1
	_leer[k]=n<2;return n>=2
func _process(dt:float)->void:
	var w:Array=Einstellungen.wert("gras");var c:=get_viewport().get_camera_3d();visible=float(w[1])>0.0 and c!=null and Spiel.welt!=null and Spiel.welt.bereit
	if not visible:return
	if Spiel.spieler:_mat.set_shader_parameter("spieler",Spiel.spieler.global_position)
	_t-=dt;if _t>0.0:return
	_t=.12;_mat.set_shader_parameter("weite",Vector2(w[0],w[1]));var p:=c.global_position;var R:=float(w[1])+T*.72;var m:=Vector2(p.x,p.z);var fern_:=float(w[2])
	var hoch:=p.y-Spiel.welt.hoehe(p.x,p.z)>R   # Kamerafluege weit oben brauchen keinen Rasen
	for k in kacheln.keys():
		if hoch or m.distance_to((Vector2(k)+Vector2(.5,.5))*T)>R+2.0:var x:MultiMeshInstance3D=kacheln[k];x.visible=false;_frei.append(x);kacheln.erase(k)
	if hoch:return
	var a:=int(ceil(R/T));var z0:=Vector2i(floori(p.x/T),floori(p.z/T))
	for j in range(-a,a+1):
		for i in range(-a,a+1):
			var k:=z0+Vector2i(i,j);var o:=(Vector2(k)+Vector2(.5,.5))*T;var d:=m.distance_to(o)
			if d>R or not _bewachsen(k):continue
			var x:MultiMeshInstance3D=kacheln.get(k)
			if x==null:
				x=_frei.pop_back() if not _frei.is_empty() else _neu();kacheln[k]=x;var lo:=1e9;var hi:=-1e9
				for q in [[-.5,-.5],[.5,-.5],[-.5,.5],[.5,.5],[0,0]]:var y:float=Spiel.welt.hoehe(o.x+q[0]*T,o.y+q[1]*T);lo=minf(lo,y);hi=maxf(hi,y)
				x.transform=Transform3D(Basis(Vector3.UP,PI*.5*float(absi(k.x*7+k.y*13)%4)),Vector3(o.x,0,o.y));x.custom_aabb=AABB(Vector3(-T*.55,lo-.6,-T*.55),Vector3(T*1.1,hi-lo+1.8,T*1.1));x.visible=true
			var f:MultiMesh=_felder[0 if d<fern_ else 1];if x.multimesh!=f:x.multimesh=f
func _neu()->MultiMeshInstance3D:
	var x:=MultiMeshInstance3D.new();x.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;x.gi_mode=GeometryInstance3D.GI_MODE_DISABLED;x.physics_interpolation_mode=Node.PHYSICS_INTERPOLATION_MODE_OFF;add_child(x);return x
