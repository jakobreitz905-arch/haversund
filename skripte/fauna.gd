class_name Fauna extends Node3D
## Tiere rund um den Spieler: Weiden, Huehnerhoefe, Enten, Rehe im Wald sowie Moewen und Tauben als ein gemeinsames Netz
const WEIDEN:={"schaf":["Sheep_White_01",10],"kuh":["Cow_Brown_01",7],"pferd":["Horse_Brown_01",4],"ziege":["Goat_White_01",8]}
const ENTEN:=[[-62.0,199.0],[34.0,200.0],[112.0,198.0],[-210.0,306.0]]
const REHE:=[[-90.0,-372.0],[60.0,-405.0],[-180.0,-452.0]]
const GAENSE:=[[-196.0,-108.0]]
## [x, z, Art 0 Moewe 1 Taube, Zahl]
const ORTE:=[[-70.0,189.6,0,7],[-14.0,189.8,0,6],[58.0,189.9,0,7],[122.0,190.0,0,6],[-146.0,262.0,0,6],[-128.0,317.0,0,5],[-222.0,283.0,0,9],[-292.0,281.0,0,9],[-384.0,283.0,0,8],[-452.0,277.0,0,8],[176.0,199.0,0,7],[262.0,200.0,0,6],[-331.0,318.0,0,5],[-331.0,268.0,0,4],
	[-11.0,-19.0,1,9],[15.0,-37.0,1,8],[-2.0,-47.0,1,9],[-21.0,-40.0,1,7],[22.0,-14.0,1,8],[-30.0,-84.0,1,8],[27.0,-70.5,1,7],[-182.0,-118.0,1,7],[-204.0,-136.0,1,6],[2.4,-2.0,1,6],[0.0,-104.0,1,5]]
const KREISE:=[[-10.0,214.0,34.0,13.0,6],[96.0,222.0,26.0,17.0,4],[-300.0,300.0,40.0,14.0,6],[-60.0,350.0,30.0,20.0,4],[230.0,226.0,36.0,18.0,4]]
const MAX:=96
var gruppen:Array=[];var _t:=0.0;var mm:MultiMeshInstance3D;var schwaerme:Array=[];var kreis:Array=[];var _ruf:=0.0
func _ready()->void:
	for k in WEIDEN:
		var p:=Spiel.ort("weide",k+"_a");var q:=Spiel.ort("weide",k+"_b");gruppen.append({"n":k,"a":p+Vector3(3,0,3),"b":q-Vector3(3,0,3),"m":(p+q)*.5,"weit":150.0,"l":[]})
	for o in Spiel.welt.daten.orte:if o.n=="huhn":var p:=Vector3(o.p[0],o.p[1],o.p[2]);gruppen.append({"n":"huhn","a":p-Vector3(2.4,0,2.4),"b":p+Vector3(2.4,0,2.4),"m":p,"weit":62.0,"l":[]})
	for x in [[ENTEN,"ente",7.0,90.0],[REHE,"reh",22.0,120.0],[GAENSE,"gans",6.0,85.0]]:
		for e in x[0]:
			var p:=Vector3(e[0],0,e[1]);if x[1]!="ente":p.y=Spiel.welt.boden_y(p.x,p.z)
			gruppen.append({"n":x[1],"a":p-Vector3(x[2],0,x[2]*.6),"b":p+Vector3(x[2],0,x[2]*.6),"m":p,"weit":x[3],"l":[]})
	mm=MultiMeshInstance3D.new();var m:=MultiMesh.new();m.transform_format=MultiMesh.TRANSFORM_3D;m.use_custom_data=true;m.mesh=_vogelnetz();m.instance_count=MAX;m.visible_instance_count=0;m.custom_aabb=AABB(Vector3(-600,-5,-600),Vector3(1200,120,1200));mm.multimesh=m;var sm:=ShaderMaterial.new();sm.shader=load("res://shader/vogel.gdshader");mm.material_override=sm;mm.extra_cull_margin=100.0;mm.physics_interpolation_mode=Node.PHYSICS_INTERPOLATION_MODE_OFF;add_child(mm)
	for o in ORTE:schwaerme.append({"p":Vector3(o[0],_hoehe(o[0],o[1]),o[1]),"art":o[2],"n":o[3],"an":false,"flug":0.0,"ziel":Vector3.ZERO,"v":[]})
	for k in KREISE:for i in k[4]:kreis.append({"k":k,"w":randf()*TAU,"r":randf_range(.55,1.25),"h":randf_range(-4,5),"s":randf_range(5.0,8.0)*(1.0 if randf()<.8 else -1.0),"ph":randf()*TAU,"schlag":0.0})
	Spiel.laerm.connect(func(o:Vector3,w:float,_wer):if w>20.0:_schreck(o,w*.9))
func _hoehe(x:float,z:float)->float:
	if z>200.0 and ((x<-328.8 and x>-333.2) or (z>337.5 and z<351.0 and x<-325.2 and x>-336.8)):return 3.1
	return Spiel.welt.boden_y(x,z)
func _physics_process(dt:float)->void:
	if Spiel.spieler==null:return
	_t-=dt;if _t>0.0:return
	_t=.5;var p:=Spiel.kamera.c.global_position if Spiel.kamera else Spiel.spieler.global_position;var h:=Zeit.stunde
	for g in gruppen:
		var d:=Vector2(maxf(maxf(minf(g.a.x,g.b.x)-p.x,p.x-maxf(g.a.x,g.b.x)),0.0),maxf(maxf(minf(g.a.z,g.b.z)-p.z,p.z-maxf(g.a.z,g.b.z)),0.0)).length()
		if d<g.weit and g.l.is_empty():_fuelle(g,h)
		elif d>g.weit+18.0 and not g.l.is_empty():
			for x in g.l:if is_instance_valid(x):Uebergang.entferne(x)
			g.l=[]
	for s in schwaerme:
		var d:float=s.p.distance_to(p);var tag:=h>5.6 and h<21.2 and Zeit.regen<.6
		if not s.an and d<95.0 and tag and s.flug<=0.0 and (d>45.0 or not Spiel.verkehr._sichtbar(s.p,95.0) or s.v.is_empty() and not s.has("mal")):_landen(s)
		elif s.an and (d>120.0 or (not tag and d>40.0)):s.an=false;s.v=[]
func _fuelle(g:Dictionary,h:float)->void:
	var n:=0;var arten:Array=[];var nacht:=h<5.0 or h>21.5
	match g.n:
		"huhn":arten=["Bird_Chicken_Brown_01","Bird_Chicken_White_01"];n=5;if nacht:return
		"ente":arten=["Bird_Duck_Male_01","Bird_Duck_Female_01"];n=5
		"gans":arten=["Bird_Goose_White_01","Bird_Goose_Grey_01"];n=5
		"reh":arten=["Deer_Roe_Tabby_01"];n=3
		"kuh":arten=["Cow_Brown_01","Cow_Black_01"];n=7
		_:arten=[WEIDEN[g.n][0]];n=WEIDEN[g.n][1]
	for i in n:
		var a:String=arten[i%arten.size()];if g.n=="huhn" and i==0:a="Bird_Rooster_Brown_01"
		var t:=Tier.neu(a);add_child(t);t.a=g.a;t.b=g.b;t.verhalten=Tier.V.WASSER if g.n=="ente" else Tier.V.WEIDE;var m:Vector3=g.a.lerp(g.b,.5);var u:=Vector3(lerpf(g.a.x,g.b.x,randf()),0,lerpf(g.a.z,g.b.z,randf()));if g.n in ["schaf","kuh"]:u=u.lerp(m,.35)
		u.y=t._boden(u.x,u.z);t.setze(u,randf()*TAU);t.scheu={"schaf":5.5,"kuh":1.6,"pferd":2.2,"ziege":2.0,"huhn":2.6,"ente":4.5,"gans":2.2,"reh":24.0}[g.n];t._t=randf_range(0,12);t._tun=["grasen","picken","stehen"][randi()%3] if t.info.has("grasen") or t.info.has("picken") else "stehen";t.scale=Vector3.ONE*randf_range(.92,1.06);g.l.append(t)
		if g.n in ["ziege","pferd","schaf"]:Spiel.punkt(t,"Streicheln",func():Spiel.spieler.fig.tu("greifen",.8);t.laut(-3.0),2.0 if g.n!="pferd" else 2.4);t.tree_exiting.connect(t._punkt_weg)
# ---- Voegel ----------------------------------------------------------------
func _landen(s:Dictionary)->void:
	s.an=true;s["mal"]=true;s.flug=0.0;s.v=[]
	for i in int(s.n):
		var w:=randf()*TAU;var r:=sqrt(randf())*3.6;var q:Vector3=s.p+Vector3(sin(w)*r,0,cos(w)*r);q.y=_hoehe(q.x,q.z)
		s.v.append({"p":q,"ri":randf()*TAU,"sp":0.0,"ph":randf()*TAU,"am":0.0,"v":Vector3.ZERO,"t":randf()*4.0,"tun":0,"nick":0.0,"o":Vector3(randf_range(-2,2),randf_range(-1,1.5),randf_range(-2,2)),"boden":q,"z":0.0})
func _schreck(o:Vector3,r:float)->void:
	for s in schwaerme:if s.an and s.flug<=0.0 and s.p.distance_to(o)<r:_auf(s,o)
func _auf(s:Dictionary,vor:Vector3)->void:
	s.flug=randf_range(9.0,15.0);s["von"]=s.p;var best:Dictionary={};var l:=schwaerme.filter(func(x):return x!=s and x.art==s.art and not x.an and x.p.distance_to(s.p)<75.0 and x.p.distance_to(vor)>18.0);if l.size()>0:best=l[randi()%l.size()]
	s["nach"]=best;var ab:Vector3=(s.p-vor);ab.y=0;ab=ab.normalized() if ab.length()>.1 else Vector3.FORWARD;s["ab"]=ab;s["dreh"]=1.0 if randf()<.5 else -1.0
	Ton.spiele3d("flattern",s.p+Vector3.UP,-5.0,1.0 if s.art==0 else 1.2,45.0);if s.art==0:Ton.spiele3d("moewe",s.p+Vector3.UP*4,-7.0,randf_range(.95,1.15),70.0)
	for v in s.v:v.t=randf()*.5
func _process(dt:float)->void:
	if Spiel.spieler==null or not mm.is_inside_tree():return
	dt=minf(dt,.05);var m:=mm.multimesh;var n:=0;var cam:=get_viewport().get_camera_3d();if cam==null:return
	var kp:=cam.global_position;var sp:=Spiel.spieler;var sv:=sp.velocity.length();var tag:=smoothstep(5.4,6.2,Zeit.stunde)*(1.0-smoothstep(20.6,21.4,Zeit.stunde));_ruf-=dt
	for s in schwaerme:
		if not s.an:continue
		if s.flug<=0.0:
			var d:float=sp.global_position.distance_to(s.p) if sp.z!=Spieler.Z.AUTO else 99.0
			if d<5.2 and (sv>1.2 or d<2.6):_auf(s,sp.global_position)
			elif Engine.get_process_frames()%15==0:
				for a in Spiel.verkehr.autos:if is_instance_valid(a) and a.global_position.distance_to(s.p)<7.5 and a._alt_v.length()>2.5:_auf(s,a.global_position);break
		else:
			s.flug-=dt
			if s.flug<=0.0:
				var z:Dictionary=s.nach
				if z.size()>0 and not z.an:z.an=true;z["mal"]=true;z.v=s.v;s.v=[];s.an=false;z.flug=0.0;for v in z.v:var w:=randf()*TAU;var r:=sqrt(randf())*3.6;v.boden=z.p+Vector3(sin(w)*r,0,cos(w)*r);v.boden.y=_hoehe(v.boden.x,v.boden.z)
				elif sp.global_position.distance_to(s.p)<9.0:s.flug=5.0
				continue
		for v in s.v:
			if n>=MAX:break
			_vogel(s,v,dt);var b:=Basis(Vector3.UP,v.ri)*Basis(Vector3.RIGHT,v.nick)*Basis(Vector3.BACK,v.z);var g:=1.0 if s.art==0 else .72;m.set_instance_transform(n,Transform3D(b.scaled(Vector3.ONE*g),v.p+Vector3.UP*(.145*g*(1.0-v.sp*.6))));m.set_instance_custom_data(n,Color(v.sp,v.ph,s.art,v.am));n+=1
	if tag>.1 and Zeit.regen<.7:
		for k in kreis:
			if n>=MAX:break
			var c:Array=k.k;if Vector2(c[0]-kp.x,c[1]-kp.z).length()>190.0:continue
			var r:float=float(c[2])*k.r;k.w+=dt*k.s/r;k.schlag-=dt;if k.schlag<-3.0:k.schlag=randf_range(.8,2.6)
			k.ph+=dt*(13.0 if k.schlag>0.0 else 1.0);var o:=Vector3(float(c[0])+cos(k.w)*r,float(c[3])+float(k.h)+sin(k.w*2.3)*1.4,float(c[1])+sin(k.w)*r*.7);var o2:=Vector3(float(c[0])+cos(k.w+.05*signf(k.s))*r,o.y,float(c[1])+sin(k.w+.05*signf(k.s))*r*.7);var f:=(o2-o).normalized()
			m.set_instance_transform(n,Transform3D(Basis(Vector3.UP,atan2(-f.x,-f.z))*Basis(Vector3.BACK,-.42*signf(k.s)),o));m.set_instance_custom_data(n,Color(1.0,k.ph,0.0,.55 if k.schlag>0.0 else .06));n+=1
	m.visible_instance_count=n
func _vogel(s:Dictionary,v:Dictionary,dt:float)->void:
	if s.flug>0.0:
		v.t-=dt;if v.t>0.0:return
		var ges:=14.0;var u:float=1.0-s.flug/ges;var r:=11.0;var m:Vector3=s.von+s.ab*12.0;var w:float=s.dreh*(Time.get_ticks_msec()*.00055)+v.o.x*.12;var z:Vector3=m+Vector3(cos(w)*r,7.5+v.o.y*1.6,sin(w)*r)+v.o
		if s.flug<4.0:var ld:Vector3=s.nach.p if s.nach.size()>0 else s.p;z=ld+v.o*Vector3(1,.3,1)+Vector3.UP*maxf(s.flug*1.6-.6,.1)
		_fliege(v,z,6.5,dt);return
	if v.p.distance_to(v.boden)>.6 and v.sp>.05 or v.p.y>v.boden.y+.25: # noch im Anflug
		_fliege(v,v.boden+Vector3.UP*.02,4.5 if v.p.distance_to(v.boden)>3.0 else 2.2,dt);if v.p.distance_to(v.boden)<.35:v.p=v.boden;v.v=Vector3.ZERO;v.sp=.3
		return
	v.sp=move_toward(v.sp,0.0,dt*3.0);v.am=move_toward(v.am,0.0,dt*3.0);v.z=0.0;v.t-=dt
	if v.t<=0.0:v.tun=randi()%4;v.t=randf_range(.6,3.2);if v.tun==1:v["ri2"]=v.ri+randf_range(-1.6,1.6)
	match int(v.tun):
		0:v.nick=lerpf(v.nick,0.0,1.0-exp(-dt*9.0))
		1:
			v.ri=lerp_angle(v.ri,v.ri2,1.0-exp(-dt*7.0));v.nick=lerpf(v.nick,.05*sin(Time.get_ticks_msec()*.02+v.ph),.5);var q:Vector3=v.p+Vector3(-sin(v.ri),0,-cos(v.ri))*dt*.32
			if Vector2(q.x-s.p.x,q.z-s.p.z).length()>4.2:v.ri2=atan2(-(s.p.x-q.x),-(s.p.z-q.z))
			else:q.y=_hoehe(q.x,q.z);v.p=q;v.boden=q
		_:v.nick=lerpf(v.nick,-.62*maxf(0.0,sin(Time.get_ticks_msec()*.009+v.ph)),1.0-exp(-dt*16.0))
func _fliege(v:Dictionary,z:Vector3,tempo:float,dt:float)->void:
	var d:=z-v.p as Vector3;var soll:=d.normalized()*tempo*clampf(d.length()*.5,.4,1.4);v.v=(v.v as Vector3).lerp(soll,1.0-exp(-dt*2.6));v.p+=v.v*dt;v.sp=move_toward(v.sp,1.0,dt*5.0);v.am=lerpf(v.am,.85 if v.v.y>-.6 else .30,1.0-exp(-dt*5.0));v.ph+=dt*(21.0 if v.v.y>.3 else 14.0)
	var f:Vector3=v.v;if Vector2(f.x,f.z).length()>.2:var ri:=atan2(-f.x,-f.z);var ab:=angle_difference(v.ri,ri);v.ri+=ab*(1.0-exp(-dt*5.0));v.z=lerpf(v.z,clampf(ab*.9,-.7,.7),.1);v.nick=lerpf(v.nick,clampf(f.y*.09,-.4,.5),.1)
func _vogelnetz()->ArrayMesh:
	var st:=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Ringe entlang z (vorn = -z): z, Mitte y, Halbbreite, Halbhoehe, Farbteil
	var R:=[[-.262,.052,.004,.004,2],[-.215,.060,.013,.013,2],[-.205,.066,.030,.030,0],[-.170,.074,.040,.042,0],[-.125,.050,.043,.047,5],[-.050,.018,.066,.062,0],[.045,.010,.060,.056,0],[.130,.022,.030,.028,0],[.175,.028,.038,.010,1],[.255,.022,.060,.004,1]]
	var ecke:=func(i:int,k:int)->Vector3:var w:=TAU*k/7.0;return Vector3(sin(w)*R[i][2],R[i][1]+cos(w)*R[i][3],R[i][0])
	for i in R.size()-1:
		for k in 7:
			var a:Vector3=ecke.call(i,k);var b:Vector3=ecke.call(i,k+1);var c:Vector3=ecke.call(i+1,k);var d:Vector3=ecke.call(i+1,k+1);var hoch:=cos(TAU*(k+.5)/7.0)>.25 and i>=4 and i<8;var teil:int=1 if hoch else int(R[i][4])
			for q in [[a,i],[c,i+1],[b,i],[b,i],[c,i+1],[d,i+1]]:st.set_color(Color(0,teil/8.0,0,0));var mz:=Vector3(0,R[q[1]][1],R[q[1]][0]);st.set_normal(((q[0]-mz) as Vector3).normalized()*Vector3(1,1,.3)+Vector3(0,.001,0));st.add_vertex(q[0])
	# Fluegel: Wurzel, Gelenk, Spitze
	var F:=[[.04,.042,-.085,.075,0.0],[.16,.052,-.105,.070,.3],[.28,.060,-.105,.055,.5],[.42,.056,-.070,.045,.75],[.56,.050,.005,.040,1.0]]
	for s in [-1.0,1.0]:
		for i in F.size()-1:
			var a:=Vector3(F[i][0]*s,F[i][1],F[i][2]);var b:=Vector3(F[i][0]*s,F[i][1]-.006,F[i][3]);var c:=Vector3(F[i+1][0]*s,F[i+1][1],F[i+1][2]);var d:=Vector3(F[i+1][0]*s,F[i+1][1]-.006,F[i+1][3])
			for q in [[a,F[i][4]],[b,F[i][4]],[c,F[i+1][4]],[b,F[i][4]],[d,F[i+1][4]],[c,F[i+1][4]]]:st.set_color(Color(q[1],(3.0 if i==F.size()-2 else 1.0)/8.0,1,0));st.set_normal(Vector3.UP);st.add_vertex(q[0])
	for s in [-1.0,1.0]:
		var a:=Vector3(.022*s,-.03,.0)
		for q in [Vector3(-.004,0,0),Vector3(-.004,-.115,0),Vector3(.004,0,0),Vector3(.004,0,0),Vector3(-.004,-.115,0),Vector3(.004,-.115,0),Vector3(-.012,-.113,-.028),Vector3(0,-.113,.008),Vector3(.012,-.113,-.028)]:st.set_color(Color(0,.5,0,1));st.set_normal(Vector3(0,.7,-.7));st.add_vertex(a+q)
	return st.commit()
