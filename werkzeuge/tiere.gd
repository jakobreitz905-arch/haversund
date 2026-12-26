extends SceneTree
# Baut spielfertige Tiere samt Bewegungen aus den Rocketbox-Dateien (MIT, Microsoft).
# Die Sammlung enthaelt nur Skelette. Gehen, Laufen, Grasen, Picken, Sitzen und Schwimmen werden hier berechnet:
# Fuesse laufen auf festen Bahnen, die Beine folgen ueber zwei Gelenke.
# Aufruf: godot --headless --path spiel -s werkzeuge/tiere.gd
const R:="/home/user/lager/rocketbox/tiere/"
const Z:="res://figuren/tiere/"
const N:=24
var halsan:="Neck";var schweif:=Basis() # Schultern haengen am untersten Halswirbel: Hals erst darueber beugen
var sk:Skeleton3D;var g:Array[Transform3D]=[];var vor:="";var vogel:=false
func finde(n:Node,k:String)->Array:
	var r:=[]
	if n.is_class(k):r.append(n)
	for c in n.get_children():r.append_array(finde(c,k))
	return r
func welt_lage(n:Node3D,bis:Node)->Transform3D:
	var t:=n.transform;var p:=n.get_parent()
	while p and p!=bis:
		if p is Node3D:t=(p as Node3D).transform*t
		p=p.get_parent()
	return t
func _init()->void:
	for n in DirAccess.get_directories_at(R):tier(n)
	quit()
func kn(n:String)->int:return sk.find_bone(vor+n)
func tier(name:String)->void:
	var o:=R+name+"/";var fbx:="";for f in DirAccess.get_files_at(o):if f.ends_with(".fbx"):fbx=o+f
	var d:=FBXDocument.new();var st:=FBXState.new();d.append_from_file(fbx,st);var s:=d.generate_scene(st,30.0);var alt:Skeleton3D=finde(s,"Skeleton3D")[0];var mi:MeshInstance3D=finde(s,"MeshInstance3D")[0];var skin:=mi.skin;vogel=name.begins_with("Bird")
	var F:=Transform3D(Basis(Vector3.UP,PI),Vector3.ZERO)*welt_lage(alt,s);var zu:PackedInt32Array=[]
	for i in skin.get_bind_count():var b:=skin.get_bind_name(i);zu.append(alt.find_bone(b) if b!="" else skin.get_bind_bone(i))
	var MB:Transform3D=alt.get_bone_global_rest(zu[0])*skin.get_bind_pose(0)
	sk=Skeleton3D.new();sk.name="Skelett";g.clear();vor=alt.get_bone_name(1).trim_suffix("Pelvis")
	for i in alt.get_bone_count():var q:=F*alt.get_bone_global_rest(i);g.append(Transform3D(q.basis.orthonormalized(),q.origin))
	for i in alt.get_bone_count():
		sk.add_bone(alt.get_bone_name(i));var p:=alt.get_bone_parent(i);if p>=0:sk.set_bone_parent(i,p)
		var r:=(g[p].affine_inverse()*g[i]) if p>=0 else g[i];sk.set_bone_rest(i,r);sk.set_bone_pose(i,r)
	var nskin:=Skin.new();for i in skin.get_bind_count():nskin.add_named_bind(alt.get_bone_name(zu[i]),g[zu[i]].affine_inverse())
	var im:=ImporterMesh.new();var tr:=F*MB;var trn:=tr.basis.orthonormalized();var lo:=Vector3.INF;var hi:=-Vector3.INF
	for i in mi.mesh.get_surface_count():
		var A:Array=mi.mesh.surface_get_arrays(i);var v:PackedVector3Array=A[Mesh.ARRAY_VERTEX];var n:PackedVector3Array=A[Mesh.ARRAY_NORMAL]
		for k in v.size():v[k]=tr*v[k];n[k]=(trn*n[k]).normalized();lo=lo.min(v[k]);hi=hi.max(v[k])
		A[Mesh.ARRAY_VERTEX]=v;A[Mesh.ARRAY_NORMAL]=n;A[Mesh.ARRAY_TANGENT]=null
		for k in [Mesh.ARRAY_COLOR,Mesh.ARRAY_TEX_UV2,Mesh.ARRAY_CUSTOM0,Mesh.ARRAY_CUSTOM1]:A[k]=null
		var sf:=SurfaceTool.new();sf.create_from_arrays(A);sf.generate_tangents();A=sf.commit_to_arrays()
		var m:=ShaderMaterial.new();m.shader=load("res://shader/figur.gdshader");m.set_shader_parameter("farbe",load("res://figuren/tex/T_%s_f.webp"%name));m.set_shader_parameter("normale",load("res://figuren/tex/T_%s_n.webp"%name))
		im.add_surface(Mesh.PRIMITIVE_TRIANGLES,A,[],{},m,"fell",A[Mesh.ARRAY_BONES].size()/A[Mesh.ARRAY_VERTEX].size()/8*Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS)
	im.generate_lods(60.0,25.0,[]);var am:=im.get_mesh();var gr:=hi-lo;am.custom_aabb=AABB(Vector3(lo.x-gr.z*.4,lo.y-.2,lo.z-gr.z*.4),Vector3(gr.x+gr.z*.8,gr.y+.6,gr.z*1.8))
	var w:=Node3D.new();w.name=name;w.add_child(sk);sk.owner=w;var nm:=MeshInstance3D.new();nm.name="Koerper";nm.mesh=am;nm.skin=nskin;sk.add_child(nm);nm.owner=w;nm.skeleton=NodePath("..");nm.gi_mode=GeometryInstance3D.GI_MODE_DISABLED
	var ap:=AnimationPlayer.new();ap.name="Spieler";w.add_child(ap);ap.owner=w;var lib:=AnimationLibrary.new();var info:={}
	if vogel:_vogel(lib,info,name)
	else:_vierbeiner(lib,info,name)
	ap.add_animation_library("",lib);ap.callback_mode_process=AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL;w.set_meta("info",info);w.set_meta("groesse",[gr.x,gr.y,gr.z,hi.y])
	var ps:=PackedScene.new();ps.pack(w);var e:=ResourceSaver.save(ps,Z+name+".scn",ResourceSaver.FLAG_COMPRESS);print("%s: %d Dreiecke, %.2v, %s, Fehler %d"%[name,mi.mesh.surface_get_arrays(0)[Mesh.ARRAY_INDEX].size()/3,gr,info,e]);s.free();w.free()
# ---- Haltungen ---------------------------------------------------------------
## Pose: dr = {Knochen: Drehung im Weltraum relativ zum Vater}, fest = {Knochen: absolute Drehung}; liefert lokale Drehungen
func pose(dr:Dictionary,fest:Dictionary,wurzel:Vector3,wr:=Basis())->Array:
	var ab:Array[Basis]=[];var ng:Array[Transform3D]=[];var lo:=[]
	for i in sk.get_bone_count():
		var p:=sk.get_bone_parent(i);var n:=sk.get_bone_name(i).trim_prefix(vor);var a:Basis=(ab[p] if p>=0 else wr)
		if fest.has(n):a=fest[n]
		elif dr.has(n):a=a*(dr[n] as Basis)
		ab.append(a);var or_:Vector3=(ng[p].origin+ab[p]*(g[i].origin-g[p].origin)) if p>=0 else wr*g[i].origin+wurzel
		ng.append(Transform3D(a*g[i].basis,or_));lo.append((ng[p].basis.inverse()*ng[i].basis).get_rotation_quaternion() if p>=0 else ng[i].basis.get_rotation_quaternion())
	return [lo,ng]
func x(w:float)->Basis:return Basis(Vector3.RIGHT,w)
func y(w:float)->Basis:return Basis(Vector3.UP,w)
## Bein in der Ebene vor/zurueck: liefert absolute Drehungen fuer Ober- und Unterschenkel, so dass das Fussgelenk bei ziel liegt
func bein(a:String,b:String,c:String,huefte:Vector3,ziel:Vector3)->Array:
	var A:=g[kn(a)].origin;var B:=g[kn(b)].origin;var C:=g[kn(c)].origin;var p:=func(v:Vector3)->Vector2:return Vector2(v.z,v.y)
	var l1:float=(p.call(B-A) as Vector2).length();var l2:float=(p.call(C-B) as Vector2).length();var h:Vector2=p.call(huefte);var t:Vector2=p.call(ziel);var r:=t-h;var l:=clampf(r.length(),absf(l1-l2)+.001,(l1+l2)*.999);r=r.normalized()*l
	var knick:=signf((p.call(B-A) as Vector2).cross(p.call(C-A) as Vector2));var ca:=clampf((l1*l1+l*l-l2*l2)/(2.0*l1*l),-1.0,1.0);var kn_:=h+r.rotated(-knick*acos(ca)).normalized()*l1
	var w1:float=(p.call(B-A) as Vector2).angle_to(kn_-h);var w2:float=(p.call(C-B) as Vector2).angle_to(h+r-kn_)
	return [x(-w1),x(-w2)] # Drehung um x: (z,y)-Winkel laeuft gegenlaeufig
func schreibe(lib:AnimationLibrary,name:String,l:Array,T:float,schleife:=true)->void:
	var a:=Animation.new();a.length=T;a.loop_mode=Animation.LOOP_LINEAR if schleife else Animation.LOOP_NONE;var n:=l.size()-1
	for i in sk.get_bone_count():
		var fest:=true;for k in n+1:if (l[k][0][i] as Quaternion).angle_to(l[0][0][i])>.004:fest=false;break
		var tr:=a.add_track(Animation.TYPE_ROTATION_3D);a.track_set_path(tr,NodePath("Skelett:"+sk.get_bone_name(i)))
		if fest:a.rotation_track_insert_key(tr,0.0,l[0][0][i])
		else:for k in n+1:a.rotation_track_insert_key(tr,T*k/n,l[k][0][i])
	var tp:=a.add_track(Animation.TYPE_POSITION_3D);a.track_set_path(tp,NodePath("Skelett:"+sk.get_bone_name(0)));for k in n+1:a.position_track_insert_key(tp,T*k/n,(l[k][1][0] as Transform3D).origin)
	lib.add_animation(name,a)
## Fussbahn: ph 0..1; Stand (vorn nach hinten) dann Schwung. Liefert [Versatz nach vorn, Hub]
func bahn(ph:float,schritt:float,hub:float,stand:float)->Vector2:
	ph=fposmod(ph,1.0)
	if ph<stand:return Vector2(schritt*(.5-ph/stand),0.0)
	var u:=(ph-stand)/(1.0-stand);return Vector2(schritt*(-.5+smoothstep(0.0,1.0,u)),hub*sin(u*PI))
func _gang(name:String,schritt:float,hub:float,stand:float,phasen:Array,wipp:float,hals:float,kopf_n:String)->Array:
	var l:=[];var hh:=g[kn("L Thigh")].origin.y
	for k in N+1:
		var u:=float(k)/N;var w:=Vector3(0,-hh*.02+wipp*cos(u*TAU*2.0),0);var fest:={};var dr:={halsan:x(hals+.05*sin(u*TAU*2.0)),"Tail":schweif*y(.22*sin(u*TAU))}
		var roll:=Basis(Vector3.BACK,.02*sin(u*TAU));var ps:=pose(dr,{},w,roll);var ng:Array[Transform3D]=ps[1]
		for j in 4:
			var se:String=["L","R","L","R"][j];var hinten:=j<2;var kno:=[se+" Thigh",se+" Calf",se+" Foot",se+" Toe0"] if hinten else [se+" UpperArm",se+" Forearm",se+" Hand",se+" Finger0"]
			if kn(kno[0])<0:continue
			var b:=bahn(u+float(phasen[j]),schritt,hub,stand);var z:=g[kn(kno[2])].origin+Vector3(0,b.y,-b.x);var q:=bein(kno[0],kno[1],kno[2],ng[kn(kno[0])].origin,z);fest[kno[0]]=q[0];fest[kno[1]]=q[1]
			var k2:=clampf(b.y/maxf(hub,.001),0.0,1.0);fest[kno[2]]=x(-.75*k2 if hinten else -1.0*k2);fest[kno[3]]=x(-.4*k2)
		l.append(pose(dr,fest,w,roll))
	return l
func _vierbeiner(lib:AnimationLibrary,info:Dictionary,name:String)->void:
	halsan="Neck1" if kn("Neck1")>=0 else "Neck";schweif=x(1.15) if name.begins_with("Horse") else Basis()
	var hh:=g[kn("L Thigh")].origin.y;var hund:=name.begins_with("Dog")
	var s:=hh*.82;var l:=_gang(name,s,hh*.13,.64,[0.0,.5,.75,.25],hh*.012,-.05,"Head");schreibe(lib,"gehen",l,1.0);info["gehen"]={"tempo":s/.64,"takt":1.0} # tempo = Weg je Umlauf
	s=hh*1.35;l=_gang(name,s,hh*.27,.42,[0.0,.5,.5,0.0],hh*.045,-.16,"Head");schreibe(lib,"laufen",l,1.0);info["laufen"]={"tempo":s/.42,"takt":1.0}
	# Stehen: Atem, Ohren, Kopf und Schwanz
	l=[]
	for k in N*2+1:
		var u:=float(k)/(N*2);var dr:={halsan:x(.03*sin(u*TAU)),"Head":y(.30*sin(u*TAU))*x(.05*sin(u*TAU*2.0)),"Tail":schweif*y((.55 if hund else .30)*sin(u*TAU*(8.0 if hund else 3.0)))};l.append(pose(dr,{},Vector3(0,-hh*.004*(1.0-cos(u*TAU*2.0)),0)))
	schreibe(lib,"stehen",l,6.0);info["stehen"]={"l":6.0}
	# Grasen bzw. Schnueffeln: Hals so weit senken, bis das Maul am Boden ist
	var maul:=kn("Xtra Mouth") if kn("Xtra Mouth")>=0 else kn("Head");var hw:=0.0;var hals_n:=[];var schaf:=name.begins_with("Sheep");for n in ["Neck","Neck1","Neck2"]:if kn(n)>=0:hals_n.append(n)
	var ant:={};for n in hals_n:ant[n]=float({"Neck":.30,"Neck1":.55}.get(n,0.0)) if schaf else .8/hals_n.size()
	for k in 130:
		hw=k*.02;var dr:={};for n in hals_n:dr[n]=x(-hw*float(ant[n]))
		dr["Head"]=x(-hw*.14)
		if (pose(dr,{},Vector3.ZERO)[1][maul] as Transform3D).origin.y<hh*.13:break
	l=[]
	for k in N*2+1:
		var u:=float(k)/(N*2);var dr:={};var a:=hw*(.94+.06*sin(u*TAU*5.0));for n in hals_n:dr[n]=y(.16*sin(u*TAU)/hals_n.size())*x(-a*float(ant[n]))
		dr["Head"]=x(-hw*.14+.10*sin(u*TAU*9.0));dr["Tail"]=schweif*y((.5 if hund else .35)*sin(u*TAU*(7.0 if hund else 4.0)));var ng:Array[Transform3D]=pose(dr,{"L Clavicle":Basis(),"R Clavicle":Basis()},Vector3.ZERO)[1];var fest:={"L Clavicle":Basis(),"R Clavicle":Basis()}
		for se in ["L","R"]:var q:=bein(se+" UpperArm",se+" Forearm",se+" Hand",ng[kn(se+" UpperArm")].origin,g[kn(se+" Hand")].origin);fest[se+" UpperArm"]=q[0];fest[se+" Forearm"]=q[1];fest[se+" Hand"]=Basis();fest[se+" Finger0"]=Basis()
		l.append(pose(dr,fest,Vector3.ZERO))
	schreibe(lib,"grasen",l,7.0);info["grasen"]={"l":7.0}
	if hund:
		# Sitzen: Rumpf vorn hoch, Hinterbeine gefaltet
		l=[];var fa:=g[kn("L Thigh")].origin;var li:=g[kn("L UpperArm")].origin;var nei:=.62;var W:=Vector3.ZERO
		for k in N*2+1:
			var u:=float(k)/(N*2);var rb:=x(nei);var hp:=rb*fa;W=Vector3(0,hh*.44-hp.y,g[kn("L Foot")].origin.z-.02*hh-hp.z);var dr:={halsan:x(-nei*.62+.04*sin(u*TAU)),"Head":x(-nei*.25)*y(.35*sin(u*TAU)),"Tail":y(.7*sin(u*TAU*9.0))};var ng:Array[Transform3D]=pose(dr,{},W,rb)[1];var fest:={}
			for se in ["L","R"]:
				var z:=g[kn(se+" Hand")].origin;z.z=ng[kn(se+" UpperArm")].origin.z+.02*hh;var q:=bein(se+" UpperArm",se+" Forearm",se+" Hand",ng[kn(se+" UpperArm")].origin,z);fest[se+" UpperArm"]=q[0];fest[se+" Forearm"]=q[1];fest[se+" Hand"]=Basis();fest[se+" Finger0"]=Basis()
				var fz:=Vector3(0,g[kn(se+" Toe0")].origin.y+hh*.05,ng[kn(se+" Thigh")].origin.z-hh*.10);q=bein(se+" Thigh",se+" Calf",se+" Foot",ng[kn(se+" Thigh")].origin,fz);fest[se+" Thigh"]=q[0];fest[se+" Calf"]=q[1];fest[se+" Foot"]=x(-.95);fest[se+" Toe0"]=Basis()
			l.append(pose(dr,fest,W,rb))
		schreibe(lib,"sitzen",l,6.0);info["sitzen"]={"l":6.0}
func _vogel(lib:AnimationLibrary,info:Dictionary,name:String)->void:
	var hh:=g[kn("L Thigh")].origin.y;var spatz:=name.contains("Sparrow");var hals:=[];for n in ["Neck","Neck1","Neck2","Neck3"]:if kn(n)>=0 and not (n=="Neck" and spatz):hals.append(n)
	if hals.is_empty():hals=["Head"]
	var s:=hh*(1.0 if not spatz else 1.4);var l:=[]
	for k in N+1:
		var u:=float(k)/N;var fest:={};var w:=Vector3(0,hh*.02*cos(u*TAU*2.0),0);var roll:=Basis(Vector3.BACK,.09*sin(u*TAU));var nick:=.16*absf(sin(u*TAU));var dr:={};for n in hals:dr[n]=x((nick-.08)/hals.size())
		dr["Head"]=x(0.0 if spatz else -(nick-.08));dr["Tail"]=y(.2*sin(u*TAU));var ng:Array[Transform3D]=pose(dr,{},w,roll)[1]
		for j in 2:
			var se:String=["L","R"][j];var b:=bahn(u+.5*j,s,hh*.22,.6);var z:=g[kn(se+" Foot")].origin+Vector3(0,b.y,-b.x);var q:=bein(se+" Thigh",se+" Calf",se+" Foot",ng[kn(se+" Thigh")].origin,z);fest[se+" Thigh"]=q[0];fest[se+" Calf"]=q[1];fest[se+" Foot"]=x(-.8*clampf(b.y/(hh*.22),0,1))
		l.append(pose(dr,fest,w,roll))
	schreibe(lib,"gehen",l,1.0);info["gehen"]={"tempo":s/.6,"takt":1.0}
	l=[]
	for k in N*2+1:
		var u:=float(k)/(N*2);var dr:={"Head":y(.7*(smoothstep(.1,.16,u)-smoothstep(.36,.42,u))-.6*(smoothstep(.55,.60,u)-smoothstep(.84,.90,u))),"Tail":y(.25*sin(u*TAU*6.0)*(smoothstep(.42,.46,u)-smoothstep(.52,.56,u)))};l.append(pose(dr,{},Vector3(0,hh*.01*sin(u*TAU*3.0),0)))
	schreibe(lib,"stehen",l,5.0);info["stehen"]={"l":5.0}
	# Picken: Rumpf kippt, Schnabel zum Boden
	var maul:=kn("Mouth") if kn("Mouth")>=0 else kn("Head");var hw:=0.0;var kipp:=1.0 if spatz else .55
	for k in 120:
		hw=k*.03;var dr:={};for n in hals:dr[n]=x(-hw/hals.size())
		var H:=g[kn("L Thigh")].origin;var rb:=x(-kipp);if (pose(dr,{},H-rb*H,rb)[1][maul] as Transform3D).origin.y<hh*.10:break
	l=[]
	for k in N*2+1:
		var u:=float(k)/(N*2);var a:=smoothstep(.04,.14,u)*(1.0-smoothstep(.62,.74,u));var tupf:=a*(.86+.14*sin(u*TAU*8.0));var H:=g[kn("L Thigh")].origin;var rb:=x(-kipp*tupf);var W:=H-rb*H;var dr:={};for n in hals:dr[n]=x(-hw*tupf/hals.size())
		dr["Head"]=y(.5*(smoothstep(.78,.82,u)-smoothstep(.92,.97,u)))*(dr.get("Head",Basis()) as Basis);var fest:={}
		var ng:Array[Transform3D]=pose(dr,{},W,rb)[1]
		for se in ["L","R"]:var q:=bein(se+" Thigh",se+" Calf",se+" Foot",ng[kn(se+" Thigh")].origin,g[kn(se+" Foot")].origin);fest[se+" Thigh"]=q[0];fest[se+" Calf"]=q[1];fest[se+" Foot"]=Basis()
		l.append(pose(dr,fest,W,rb))
	schreibe(lib,"picken",l,3.2);info["picken"]={"l":3.2}
	if name.contains("Duck") or name.contains("Goose"):
		l=[]
		for k in N*2+1:
			var u:=float(k)/(N*2);var fest:={};for j in 2:var se:String=["L","R"][j];var sw:=sin(u*TAU*4.0+PI*j);fest[se+" Thigh"]=x(.5*sw);fest[se+" Calf"]=x(-.5+.4*sw);fest[se+" Foot"]=x(-1.0+.5*sw)
			l.append(pose({"Head":y(.35*sin(u*TAU))},fest,Vector3(0,-hh*.62+hh*.02*sin(u*TAU*2.0),0),x(.03*sin(u*TAU*2.0))))
		schreibe(lib,"schwimmen",l,4.0);info["schwimmen"]={"l":4.0}
