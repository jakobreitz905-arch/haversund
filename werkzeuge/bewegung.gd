extends SceneTree
# Baut die Bewegungsbibliotheken: m (Mann), f (Frau) aus Rocketbox-Bewegungsaufnahmen, k (Kampf und Koerpereinsatz) aus UAL1.
# Aufruf: godot --headless --path spiel -s werkzeuge/bewegung.gd -- m|f|k
const R:="/home/user/lager/rocketbox/anim/"
const UAL:="/home/user/lager/quaternius/UAL1_Standard.glb"
const Z:="res://figuren/"
const FPS:=30.0
const RUHE:={"stehen1":"idle_neutral_01","stehen2":"idle_neutral_03","stehen3":"idle_breathe_01","umsehen":"idle_look_around_01","warten":"idle_waiting_01","nervoes":"idle_nervous_01",
"reden1":"gestic_talk_neutral_01","reden2":"gestic_talk_neutral_02","reden3":"gestic_talk_neutral_03","reden4":"gestic_talk_relaxed_01","reden_eifrig":"gestic_talk_excited_01","reden_wut":"gestic_talk_angry_01","reden_traurig":"gestic_talk_sad_01",
"hoeren1":"gestic_listen_neutral_01","hoeren2":"gestic_listen_neutral_02","telefon":"cell_phone_talk_01","tippen":"cell_phone_textmessage","sitzen1":"sit_chair_idle_neutral_01","sitzen2":"sit_chair_breathe_01","sitzen_um":"sit_chair_idle_look_around",
"tisch1":"sit_table_idle_neutral_01","tisch2":"sit_table_breathe_01","trinken_steh":"drink_idle","zeitung":"newspaper_hand_idle","arbeiten":"work_mid","arbeit_tisch":"work_table","tanzen":"dancing_neutral","akten":"documents_idle","hocken":"crouch_idle","schirm":"umbrella_idle_01","anlehnen":"social_loafing_right"}
const EINMAL:={"ja":"gestic_listen_accept_01","nein":"gestic_listen_deny_01","schulter":"gestic_shrug_01","lachen":"gestic_laugh_low","denken":"gestic_thoughtful_01","hinsetzen":"sit_down_chair_01","aufstehen":"sit_stand_up_chair_01","trinken":"drink_drinking","winken":"wave_01","jubeln":"cheer_01","klatschen":"claphands_01","notiz":"documents_note","foto":"take_picture","klopfen":"knock_door","lauschen":"listen_door","tuer":"try_door_inwards","hocken_rein":"crouch_in","hocken_raus":"crouch_out","gaehnen":"idle_yawn_01","strecken":"idle_stretch_arms_01"}
const LAUF:={"gehen":"walk_neutral_01","gehen2":"walk_neutral_02","gehen3":"walk_neutral_03","schlendern":"walk_stroll_01","eilig":"walk_fast_01","langsam":"walk_slow_01","joggen":"run_slow_01","laufen":"run_neutral_01","sprint":"run_fast_01","betrunken":"walk_drunk","verletzt":"walk_bruised"}
const K_RUHE:={"duck_ruhe":"Crouch_Idle_Loop","fahren":"Driving_Loop","hocke_arbeit":"Fixing_Kneeling","sprung_luft":"Jump_Loop","pistole_ziel":"Pistol_Aim_Neutral","pistole_hoch":"Pistol_Aim_Up","pistole_tief":"Pistol_Aim_Down","pistole_ruhe":"Pistol_Idle_Loop","schieben":"Push_Loop","schwimmen":"Swim_Fwd_Loop","schwimm_ruhe":"Swim_Idle_Loop","waffe_ruhe":"Sword_Idle","sitzen_ual":"Sitting_Idle_Loop"}
const K_EINMAL:={"treffer1":"Hit_Chest","treffer2":"Hit_Head","greifen":"Interact","aufheben":"PickUp_Table","sprung_start":"Jump_Start","sprung_ende":"Jump_Land","pistole_laden":"Pistol_Reload","pistole_schuss":"Pistol_Shoot","schlag1":"Punch_Jab","schlag2":"Punch_Cross","rolle":"Roll","hieb":"Sword_Attack","tod":"Death01"}
const K_LAUF:={"duck_geh":"Crouch_Fwd_Loop","trab":"Jog_Fwd_Loop","renn":"Sprint_Loop","geh_ual":"Walk_Loop"}
var KN:Array[String]=[]
var ziel:Skeleton3D;var zi:Array[int]=[];var zp:Array[int]=[];var zpos:Array[Vector3]=[];var zr:Array[Quaternion]=[];var zg:Array[Transform3D]=[];var bein_z:=.8
var lib:=AnimationLibrary.new();var info:={};var roh:={}
const Y180:=Quaternion(0,1,0,0)
func finde(n:Node,k:String)->Array:
	var r:=[]
	if n.is_class(k):r.append(n)
	for c in n.get_children():r.append_array(finde(c,k))
	return r
func _init()->void:
	KN=["Bip01","Bip01 Pelvis","Bip01 Spine","Bip01 Spine1","Bip01 Spine2","Bip01 Neck","Bip01 Head"]
	for s in ["L","R"]:
		for b in ["Clavicle","UpperArm","Forearm","Hand"]:KN.append("Bip01 %s %s"%[s,b])
		for f in 5:for g in ["","1","2"]:KN.append("Bip01 %s Finger%d%s"%[s,f,g])
		for b in ["Thigh","Calf","Foot","Toe0"]:KN.append("Bip01 %s %s"%[s,b])
	var art:String=OS.get_cmdline_user_args()[0]
	var w:Node=(load(Z+("Female_Adult_04" if art=="f" else "Male_Adult_20")+".scn") as PackedScene).instantiate();ziel=w.get_node("Skelett")
	for n in KN:
		var i:=ziel.find_bone(n);assert(i>=0,n);zi.append(i);zp.append(KN.find(ziel.get_bone_name(ziel.get_bone_parent(i))) if ziel.get_bone_parent(i)>=0 else -1);zpos.append(ziel.get_bone_rest(i).origin);zr.append(ziel.get_bone_rest(i).basis.get_rotation_quaternion());zg.append(ziel.get_bone_global_rest(i))
	bein_z=ziel.motion_scale
	if art=="k":ual()
	else:
		for n in LAUF:rocket(art,n,LAUF[n],1)
		for n in RUHE:rocket(art,n,RUHE[n],2)
		for n in EINMAL:rocket(art,n,EINMAL[n],0)
		for n in ABGELEITET:abgeleitet(n,ABGELEITET[n])
	var e:=ResourceSaver.save(lib,Z+"bewegung_%s.res"%art,ResourceSaver.FLAG_COMPRESS);var f:=FileAccess.open(Z+"bewegung_%s.json"%art,FileAccess.WRITE);f.store_string(JSON.stringify(info));f.close()
	print("Bibliothek ",art,": ",info.size()," Bewegungen, Fehler ",e," Groesse ",FileAccess.get_file_as_bytes(Z+"bewegung_%s.res"%art).size()/1024," KB");w.free();quit()
# --- Rocketbox: Drehungen direkt uebernehmen
func rocket(art:String,name:String,datei:String,modus:int)->void:
	var p:=R+art+"_"+datei+".fbx"
	if not FileAccess.file_exists(p):
		for alt in [datei+"_01",datei.trim_suffix("_01"),datei.replace("_01","_02")]:
			if FileAccess.file_exists(R+art+"_"+alt+".fbx"):p=R+art+"_"+alt+".fbx";break
	if not FileAccess.file_exists(p):print("FEHLT ",p);return
	var d:=FBXDocument.new();var st:=FBXState.new();d.append_from_file(p,st);var s:=d.generate_scene(st,30.0);var ap:AnimationPlayer=finde(s,"AnimationPlayer")[0];var sk:Skeleton3D=finde(s,"Skeleton3D")[0];var a:Animation=ap.get_animation(ap.get_animation_list()[0])
	var rs:={};var ps:={}
	for i in a.get_track_count():
		var pf:=a.track_get_path(i);if pf.get_subname_count()==0:continue
		var b:=str(pf.get_subname(0))
		if a.track_get_type(i)==Animation.TYPE_ROTATION_3D:rs[b]=i
		elif a.track_get_type(i)==Animation.TYPE_POSITION_3D:ps[b]=i
	var bein:float=sk.get_bone_rest(sk.find_bone("Bip01 L Calf")).origin.length()+sk.get_bone_rest(sk.find_bone("Bip01 L Foot")).origin.length()
	var T:=a.length
	if modus==2:T=minf(T,12.0) # lange Aufnahmen kuerzen, die Naht wird ueberblendet
	elif modus==0:T=minf(T,9.0)
	var n:=maxi(2,int(round(T*FPS)));var rot:Array=[];var pos:PackedVector3Array=[];var ruh:Array[Quaternion]=[]
	for k in KN:ruh.append(sk.get_bone_rest(sk.find_bone(k)).basis.get_rotation_quaternion())
	for i in n+1:
		var t:=T*i/n;var q:Array[Quaternion]=[]
		for k in KN.size():
			var v:Quaternion=a.rotation_track_interpolate(rs[KN[k]],t) if rs.has(KN[k]) else ruh[k]
			q.append((Y180*v) if k==0 else v)
		rot.append(q);var pp:Vector3=a.position_track_interpolate(ps["Bip01"],t) if ps.has("Bip01") else sk.get_bone_rest(0).origin;pos.append(Vector3(-pp.x,pp.y,-pp.z)/bein)
	s.free();fertig(name,rot,pos,T,modus)
# --- Vorwaertskinematik auf dem Zielskelett (Einheit: Beinlaenge)
func fk(q:Array,p:Vector3)->Array[Transform3D]:
	var g:Array[Transform3D]=[]
	for k in KN.size():
		var t:=Transform3D(Basis(q[k] as Quaternion),p if k==0 else zpos[k]/bein_z);g.append(t if zp[k]<0 else g[zp[k]]*t)
	return g
func fertig(name:String,rot:Array,pos:PackedVector3Array,T:float,modus:int)->void:
	var n:=rot.size()-1;var inf:={"l":T,"schleife":modus>0};var laenge:=T;var li:=KN.find("Bip01 L Foot");var re:=KN.find("Bip01 R Foot");var lz:=KN.find("Bip01 L Toe0")
	var fehl:=0.0
	for k in KN.size():fehl=maxf(fehl,(rot[0][k] as Quaternion).angle_to(rot[n][k]))
	var start:=Vector3(pos[0].x,0,pos[0].z)
	if modus==1:
		var weg:=pos[n]-pos[0];weg.y=0;var d:PackedFloat32Array=[];var tief:=9.0
		for i in n+1:
			pos[i]-=weg*(float(i)/n);var g:=fk(rot[i],pos[i]);d.append(-(g[li].origin.z-g[re].origin.z));tief=minf(tief,minf(g[li].origin.y,g[re].origin.y))
		# Tempo aus dem Standfuss (fuer Bewegungen, die auf der Stelle aufgenommen sind)
		var rz:=KN.find("Bip01 R Toe0");var sw:=0.0;var sg:=0.0;var hm:=9.0;var gp:Array=[]
		for i in n+1:gp.append(fk(rot[i],pos[i]));hm=minf(hm,minf(gp[i][lz].origin.y,gp[i][rz].origin.y))
		for i in n:
			for f in [lz,rz]:
				if gp[i][f].origin.y<hm+.03/bein_z and gp[i+1][f].origin.y<hm+.03/bein_z:sw+=(gp[i+1][f].origin.z-gp[i][f].origin.z)*n/T;sg+=1.0
		var fusstempo:=sw/maxf(sg,1.0)
		var mx:=0;for i in n:if d[i]>d[mx]:mx=i
		var anz:=0;for i in n:
			var v:=d[(i-1+n)%n];var w:=d[(i+1)%n];if d[i]>v and d[i]>=w and d[i]>d[mx]*.6:anz+=1
		anz=maxi(anz,1);laenge=float(anz)
		# Mittelwert der Lage entfernen, damit die Figur ueber dem Ursprung laeuft
		var m:=Vector3.ZERO;for i in n:m+=pos[i]/n
		var r2:Array=[];var p2:PackedVector3Array=[]
		for i in n+1:r2.append(rot[(i+mx)%n]);p2.append(pos[(i+mx)%n]-Vector3(m.x,0,m.z))
		rot=r2;pos=p2;inf["tempo"]=weg.length()/T if weg.length()>.2 else fusstempo;inf["takt"]=anz/T;inf["l"]=laenge
		print("%-12s Lauf  %.2fs Schritte %d Tempo %.2f (Fuss %.2f) m/s Takt %.2f Naht %.1f Grad Fuss tief %.3f Spreizung %.2f"%[name,T,anz,inf.tempo*bein_z,fusstempo*bein_z,inf.takt,rad_to_deg(fehl),tief*bein_z,d[mx]*bein_z])
	else:
		for i in n+1:pos[i]-=start
		if modus==2 and fehl>.05:
			# weiche Naht: Ende auf den Anfang ueberblenden
			var u:=mini(int(FPS*.9),n/3)
			for i in u+1:
				var f:=smoothstep(0.0,1.0,float(i)/u);var j:=n-u+i
				for k in KN.size():rot[j][k]=(rot[j][k] as Quaternion).slerp(rot[0][k],f)
				pos[j]=pos[j].lerp(pos[0],f)
		var g:=fk(rot[0],pos[0]);print("%-12s %s %.2fs Naht %.1f Grad Fuss %.3f Huefte %.2f"%[name,"Ruhe" if modus==2 else "einm",T,rad_to_deg(fehl),minf(g[li].origin.y,g[re].origin.y)*bein_z,pos[0].y*bein_z])
	var a:=Animation.new();a.length=laenge;a.loop_mode=Animation.LOOP_LINEAR if modus>0 else Animation.LOOP_NONE;a.step=1.0/FPS
	for k in KN.size():
		var fest:=true
		for i in n+1:if (rot[i][k] as Quaternion).angle_to(rot[0][k])>.0025:fest=false;break
		var t:=a.add_track(Animation.TYPE_ROTATION_3D);a.track_set_path(t,NodePath("Skelett:"+KN[k]))
		if fest:a.rotation_track_insert_key(t,0.0,rot[0][k])
		else:for i in n+1:a.rotation_track_insert_key(t,laenge*i/n,rot[i][k])
	var tp:=a.add_track(Animation.TYPE_POSITION_3D);a.track_set_path(tp,NodePath("Skelett:Bip01"));for i in n+1:a.position_track_insert_key(tp,laenge*i/n,pos[i])
	a.optimize(.012,.012,4);lib.add_animation(name,a);info[name]=inf;roh[name]=[rot,pos,laenge,inf]
# --- UAL1 auf das Zielskelett umrechnen
func rahmen(p:Vector3,s:Vector3)->Basis:
	var x:=p.normalized();var z:=x.cross(s).normalized();return Basis(x,z.cross(x).normalized(),z)
func ual()->void:
	var d:=GLTFDocument.new();var st:=GLTFState.new();d.append_from_file(UAL,st);var s:=d.generate_scene(st,30.0);var ap:AnimationPlayer=finde(s,"AnimationPlayer")[0];var sk:Skeleton3D=finde(s,"Skeleton3D")[0]
	var karte:={"Bip01":"pelvis","Bip01 Pelvis":"pelvis","Bip01 Spine":"pelvis","Bip01 Spine1":"spine_02","Bip01 Spine2":"spine_03","Bip01 Neck":"neck_01","Bip01 Head":"Head"}
	for a in [["L","l"],["R","r"]]:
		for b in [["Clavicle","clavicle"],["UpperArm","upperarm"],["Forearm","lowerarm"],["Hand","hand"],["Thigh","thigh"],["Calf","calf"],["Foot","foot"],["Toe0","ball"]]:karte["Bip01 %s %s"%[a[0],b[0]]]=b[1]+"_"+a[1]
		var fi:=["thumb","index","middle","ring","pinky"]
		for f in 5:for g in 3:karte["Bip01 %s Finger%d%s"%[a[0],f,["","1","2"][g]]]="%s_0%d_%s"%[fi[f],g+1,a[1]]
	# Ausrichtung je Knochen in der T-Haltung: Richtung zum Kind und eine Querrichtung
	var sg:=func(n:String)->Transform3D:return sk.get_bone_global_rest(sk.find_bone(n))
	var tg:=func(n:String)->Transform3D:return zg[KN.find(n)]
	var QF:Array[Quaternion]=[]
	for n in KN:
		var sn:String=karte[n];var q:=Quaternion.IDENTITY;var sd:=Vector3.ZERO;var td:=Vector3.ZERO;var ss:=Vector3.ZERO;var ts:=Vector3.ZERO;var kurz:=n.trim_prefix("Bip01 ");var se:=kurz.substr(0,1);var ue:="l" if se=="L" else "r"
		if n in ["Bip01","Bip01 Pelvis","Bip01 Spine","Bip01 Spine1","Bip01 Spine2","Bip01 Neck","Bip01 Head"]:
			QF.append(Quaternion.IDENTITY);continue # Rumpf: beide aufrecht, Blick geradeaus
		if kurz.ends_with("Clavicle"):sd=sg.call("upperarm_"+ue).origin-sg.call("clavicle_"+ue).origin;td=tg.call("Bip01 %s UpperArm"%se).origin-tg.call(n).origin;QF.append(Quaternion.IDENTITY);continue
		elif kurz.ends_with("UpperArm"):sd=sg.call("lowerarm_"+ue).origin-sg.call(sn).origin;td=tg.call("Bip01 %s Forearm"%se).origin-tg.call(n).origin
		elif kurz.ends_with("Forearm"):sd=sg.call("hand_"+ue).origin-sg.call(sn).origin;td=tg.call("Bip01 %s Hand"%se).origin-tg.call(n).origin
		elif kurz.ends_with("Hand"):
			sd=sg.call("middle_01_"+ue).origin-sg.call(sn).origin;td=tg.call("Bip01 %s Finger2"%se).origin-tg.call(n).origin
			ss=sg.call("index_01_"+ue).origin-sg.call("pinky_01_"+ue).origin;ts=tg.call("Bip01 %s Finger1"%se).origin-tg.call("Bip01 %s Finger4"%se).origin
		elif kurz.contains("Finger"):
			var f:=kurz.substr(8);var bi:=ziel.find_bone(n);var ch:=ziel.get_bone_children(bi);td=(ziel.get_bone_global_rest(ch[0]).origin-tg.call(n).origin) if ch.size()>0 else tg.call(n).origin-ziel.get_bone_global_rest(ziel.get_bone_parent(bi)).origin
			var sb:=sk.find_bone(sn);var sc:=sk.get_bone_children(sb);sd=sk.get_bone_global_rest(sc[0]).origin-sg.call(sn).origin;if f.begins_with("x"):pass
		elif kurz.ends_with("Thigh"):sd=sg.call("calf_"+ue).origin-sg.call(sn).origin;td=tg.call("Bip01 %s Calf"%se).origin-tg.call(n).origin
		elif kurz.ends_with("Calf"):sd=sg.call("foot_"+ue).origin-sg.call(sn).origin;td=tg.call("Bip01 %s Foot"%se).origin-tg.call(n).origin
		elif kurz.ends_with("Foot"):sd=sg.call("ball_"+ue).origin-sg.call(sn).origin;td=tg.call("Bip01 %s Toe0"%se).origin-tg.call(n).origin;sd.y=0;td.y=0
		elif kurz.ends_with("Toe0"):sd=Vector3(0,0,1);td=Vector3(0,0,-1)
		sd=Y180*sd;ss=Y180*ss
		if ss!=Vector3.ZERO:q=(rahmen(sd,ss)*rahmen(td,ts).inverse()).get_rotation_quaternion()
		else:q=Quaternion(td.normalized(),sd.normalized())
		QF.append(q)
	var bein_s:float=(sg.call("calf_l").origin-sg.call("thigh_l").origin).length()+(sg.call("foot_l").origin-sg.call("calf_l").origin).length()
	var rq:Array[Quaternion]=[];for n in KN:rq.append((Y180*(sg.call(karte[n]).basis.get_rotation_quaternion())).normalized())
	var tr:Array[Quaternion]=[];for k in KN.size():tr.append(zg[k].basis.get_rotation_quaternion())
	var alle:=[[K_LAUF,1],[K_RUHE,2],[K_EINMAL,0]];var fuss:=["foot_l","foot_r","ball_l","ball_r"];var zf:=["Bip01 L Foot","Bip01 R Foot","Bip01 L Toe0","Bip01 R Toe0"]
	for gr in alle:
		for name in gr[0]:
			var a:Animation=ap.get_animation(gr[0][name]);var spr:={};var spp:={}
			for i in a.get_track_count():
				var b:=str(a.track_get_path(i).get_subname(0));if a.track_get_type(i)==Animation.TYPE_ROTATION_3D:spr[b]=i
				elif a.track_get_type(i)==Animation.TYPE_POSITION_3D:spp[b]=i
			var T:=a.length;var n:=maxi(2,int(round(T*FPS)));var rot:Array=[];var pos:PackedVector3Array=[]
			for i in n+1:
				var t:=T*i/n;var G:Array[Transform3D]=[]
				for b in sk.get_bone_count():
					var bn:=sk.get_bone_name(b);var r:=sk.get_bone_rest(b);var q:Quaternion=a.rotation_track_interpolate(spr[bn],t) if spr.has(bn) else r.basis.get_rotation_quaternion();var p:Vector3=a.position_track_interpolate(spp[bn],t) if spp.has(bn) else r.origin
					var l:=Transform3D(Basis(q),p);var pa:=sk.get_bone_parent(b);G.append(l if pa<0 else G[pa]*l)
				var gz:Array[Quaternion]=[];var lok:Array[Quaternion]=[]
				for k in KN.size():
					var gs:Quaternion=(Y180*G[sk.find_bone(karte[KN[k]])].basis.get_rotation_quaternion()).normalized()
					gz.append((gs*rq[k].inverse()*QF[k]*tr[k]).normalized());lok.append(gz[k] if zp[k]<0 else (gz[zp[k]].inverse()*gz[k]).normalized())
				# Hueftmitte und Bodenkontakt angleichen
				var hs:=Y180*((G[sk.find_bone("thigh_l")].origin+G[sk.find_bone("thigh_r")].origin)*.5)/bein_s;var g:=fk(lok,Vector3.ZERO);var ho:=(g[KN.find("Bip01 L Thigh")].origin+g[KN.find("Bip01 R Thigh")].origin)*.5;var pp:=hs-ho
				var ls:=9.0;var lz:=9.0
				for j in 4:
					ls=minf(ls,(G[sk.find_bone(fuss[j])].origin.y-sg.call(fuss[j]).origin.y)/bein_s);var zk:=KN.find(zf[j]);lz=minf(lz,g[zk].origin.y+pp.y-zg[zk].origin.y/bein_z)
				pp.y+=ls-lz;rot.append(lok);pos.append(pp)
			fertig(name,rot,pos,T,gr[1])
	s.free()
# --- Abgeleitete Bewegungen: Grundbewegung plus Haende und Fuesse auf festen Bahnen (zwei Gelenke je Glied)
## Name: [Grundbewegung, Dauer in s (0 = wie Grundbewegung), Bilder, Schleife]
const ABGELEITET:={"sitz_boden":["sitzen1",0.0,0,true],"sitz_strand":["sitzen2",0.0,0,true],"rad":["stehen2",1.0,24,true],"rad_steh":["stehen3",0.0,0,true],"tragen":["gehen2",0.0,0,true],"tragen_steh":["stehen2",0.0,0,true],"schirm_geh":["gehen2",0.0,0,true],"schirm_steh":["stehen2",0.0,0,true],"lesen":["stehen1",0.0,0,true],"sitz_lesen":["sitzen1",0.0,0,true],"leine":["schlendern",0.0,0,true],"angeln":["stehen3",0.0,0,true],"sitz_angeln":["sitzen1",0.0,0,true],"fegen":["stehen2",2.4,40,true],"akkordeon":["stehen1",4.0,60,true],"gitarre":["stehen2",4.0,80,true],"liegen":["stehen3",0.0,0,true],"kick":["stehen2",1.0,24,false],"filmen":["stehen1",0.0,0,true],"malen":["stehen1",6.0,72,true],"rudern":["sitzen1",2.6,40,true],"hilfe":["stehen2",1.6,32,true],"tisch_trinken":["tisch1",9.0,80,true],"zapfen":["stehen2",5.0,50,true]}
func m(x:float,y:float,z:float)->Vector3:return Vector3(x,y,z)/bein_z
## Glied mit zwei Gelenken: Ende e erreicht ziel, Mitte knickt Richtung pol. hand: {vor, hoch} fuer die Ausrichtung der Hand
func glied(q:Array,p:Vector3,o:String,mi:String,e:String,ziel_:Vector3,pol:Vector3,vor:=Vector3.ZERO,hoch:=Vector3.UP)->void:
	var io:=KN.find(o);var im:=KN.find(mi);var ie:=KN.find(e);var g:=fk(q,p);var S:=g[io].origin;var l1:=S.distance_to(g[im].origin);var l2:=g[im].origin.distance_to(g[ie].origin);var D:=ziel_-S;var l:=clampf(D.length(),absf(l1-l2)+.01,(l1+l2)*.998);var ri:=D.normalized()
	var a:=(l1*l1-l2*l2+l*l)/(2.0*l);var h:=sqrt(maxf(l1*l1-a*a,0.0));var pv:=pol-S;pv=(pv-ri*pv.dot(ri)).normalized();var M:=S+ri*a+pv*h;var E:=S+ri*l
	var go:=Quaternion((g[im].origin-S).normalized(),(M-S).normalized())*g[io].basis.get_rotation_quaternion();var vater:=g[zp[io]].basis.get_rotation_quaternion();q[io]=(vater.inverse()*go).normalized()
	var gm:=go*(q[im] as Quaternion);gm=Quaternion((gm*zpos[ie]).normalized(),(E-M).normalized())*gm;q[im]=(go.inverse()*gm).normalized()
	if vor!=Vector3.ZERO:
		var se:=e.get_slice(" ",1);var hr:=zg[ie];var v0:=(zg[KN.find("Bip01 %s Finger2"%se)].origin-hr.origin).normalized();var h0:=(zg[KN.find("Bip01 %s Finger1"%se)].origin-zg[KN.find("Bip01 %s Finger4"%se)].origin).normalized()
		var B:=Basis.looking_at(vor.normalized(),hoch.normalized())*Basis.looking_at(v0,h0).inverse()*hr.basis;q[ie]=(gm.inverse()*B.get_rotation_quaternion()).normalized()
func arm(q:Array,p:Vector3,se:String,ziel_:Vector3,vor:Vector3,hoch:Vector3,pol:=Vector3.ZERO)->void:
	var s:=1.0 if se=="R" else -1.0;glied(q,p,"Bip01 %s UpperArm"%se,"Bip01 %s Forearm"%se,"Bip01 %s Hand"%se,ziel_,pol if pol!=Vector3.ZERO else m(s*.55,.75,.25),vor,hoch)
func fuss(q:Array,p:Vector3,se:String,ziel_:Vector3,neig:float,pol:Vector3)->void:
	glied(q,p,"Bip01 %s Thigh"%se,"Bip01 %s Calf"%se,"Bip01 %s Foot"%se,ziel_,pol);var i:=KN.find("Bip01 %s Foot"%se);var g:=fk(q,p);var soll:=Quaternion(Vector3.RIGHT,neig)*zg[i].basis.get_rotation_quaternion();q[i]=(g[zp[i]].basis.get_rotation_quaternion().inverse()*soll).normalized()
## Finger beugen: 0 offen, 1 Faust
func faust(q:Array,se:String,w:float)->void:
	var h0:=(zg[KN.find("Bip01 %s Finger1"%se)].origin-zg[KN.find("Bip01 %s Finger4"%se)].origin).normalized();var s:=1.0 if se=="R" else -1.0
	for f in range(1,5):
		for t in ["","1","2"]:var i:=KN.find("Bip01 %s Finger%d%s"%[se,f,t]);q[i]=(zr[i]*Quaternion((zg[i].basis.inverse()*h0).normalized(),s*w*1.15)).normalized()
## Rumpf neigen (nach vorn positiv), Kopf haelt den Blick
func neige(q:Array,w:float,kopf:=1.0)->void:
	q[0]=Quaternion(Vector3.RIGHT,-w)*(q[0] as Quaternion);var i:=KN.find("Bip01 Head");var g:=fk(q,Vector3.ZERO);var gr:=g[i].basis.get_rotation_quaternion();q[i]=(g[zp[i]].basis.get_rotation_quaternion().inverse()*Quaternion(Vector3.RIGHT,w*kopf)*gr).normalized()
func huefte(q:Array,ziel_:Vector3)->Vector3:
	var g:=fk(q,Vector3.ZERO);return ziel_-(g[KN.find("Bip01 L Thigh")].origin+g[KN.find("Bip01 R Thigh")].origin)*.5
func abgeleitet(name:String,d:Array)->void:
	if not roh.has(d[0]):print("FEHLT Grundbewegung ",d[0]);return
	var b:Array=roh[d[0]];var nb:int=(b[0] as Array).size()-1;var n:int=d[2] if d[2]>0 else nb;var rot:=[];var pos:PackedVector3Array=[]
	for i in n+1:
		var u:=float(i)/n;var k:=mini(int(round(u*nb)),nb) if d[2]==0 else int(round(pingpong(u*2.0,1.0)*mini(nb,45)));var q:Array[Quaternion]=[];for x in b[0][k]:q.append(x)
		var p:Vector3=b[1][k];rot.append(q);pos.append(_haltung(name,u,q,p))
	var inf:={"l":(float(d[1]) if d[1]>0.0 else float(b[2])),"schleife":d[3]}
	for x in ["tempo","takt"]:if b[3].has(x) and d[2]==0:inf[x]=b[3][x]
	var a:=Animation.new();a.length=inf.l;a.loop_mode=Animation.LOOP_LINEAR if d[3] else Animation.LOOP_NONE;a.step=1.0/FPS
	if d[3]:for k in KN.size():rot[n][k]=rot[0][k]
	for k in KN.size():
		var fest:=true;for i in n+1:if (rot[i][k] as Quaternion).angle_to(rot[0][k])>.0025:fest=false;break
		var t:=a.add_track(Animation.TYPE_ROTATION_3D);a.track_set_path(t,NodePath("Skelett:"+KN[k]))
		if fest:a.rotation_track_insert_key(t,0.0,rot[0][k])
		else:for i in n+1:a.rotation_track_insert_key(t,float(inf.l)*i/n,rot[i][k])
	if d[3]:pos[n]=pos[0]
	var tp:=a.add_track(Animation.TYPE_POSITION_3D);a.track_set_path(tp,NodePath("Skelett:Bip01"));for i in n+1:a.position_track_insert_key(tp,float(inf.l)*i/n,pos[i])
	a.optimize(.012,.012,4);lib.add_animation(name,a);info[name]=inf;print("%-14s abgeleitet %.2fs %d Bilder"%[name,inf.l,n])
## Mass des Fahrrads (Meter, Mitte zwischen den Raedern, Blick nach -Z): Tretlager, Kurbel, Griffe. Muss zur Vorlage "rad_..." passen
const TRET:=Vector3(0,.285,.11);const KURBEL:=.165
func _haltung(name:String,u:float,q:Array[Quaternion],p:Vector3)->Vector3:
	var w:=u*TAU
	match name:
		"rad":
			neige(q,.24);p=huefte(q,m(0,1.045,.275))+m(.008*sin(w),0,0)
			for se in ["R","L"]:
				var s:=1.0 if se=="R" else -1.0;var f:=w+(0.0 if se=="R" else PI);var pd:=TRET+Vector3(s*.115,cos(f)*KURBEL,-sin(f)*KURBEL);fuss(q,p,se,(pd+Vector3(0,.115,.10))/bein_z,-.10-.16*cos(f+.9),m(s*.17,.8,-1.4))
				arm(q,p,se,m(s*.285,1.085,-.075),Vector3(s*.10,-.45,-.90),Vector3(-s,.15,0),m(s*.75,.70,.35));faust(q,se,.85)
		"rad_steh":
			neige(q,.16);p=huefte(q,m(0,.90,.02))
			for se in ["R","L"]:
				var s:=1.0 if se=="R" else -1.0;fuss(q,p,se,m(s*.20,.095,.06 if se=="L" else -.02),0.0,m(s*.35,.6,-1.4));arm(q,p,se,m(s*.285,1.085,-.075),Vector3(s*.10,-.45,-.90),Vector3(-s,.15,0),m(s*.75,.70,.35));faust(q,se,.85)
		"tragen","tragen_steh":
			neige(q,-.05)
			for se in ["R","L"]:var s:=1.0 if se=="R" else -1.0;arm(q,p,se,m(s*.235,.98,-.30),Vector3(-s*.15,-.10,-1.0),Vector3(-s*.75,.65,0),m(s*.42,.62,.22));faust(q,se,.45)
		"lesen","sitz_lesen":
			var y:=1.20 if name=="lesen" else .92;var z:=-.36 if name=="lesen" else -.44
			for se in ["R","L"]:var s:=1.0 if se=="R" else -1.0;arm(q,p,se,m(s*.285,y+.008*sin(w*2.0),z),Vector3(-s*.25,.35,-.9),Vector3(-s*.2,1,.3),m(s*.55,y-.45,.05));faust(q,se,.8)
			var i:=KN.find("Bip01 Head");q[i]=(q[i] as Quaternion)*Quaternion.IDENTITY;neige(q,.0);var g:=fk(q,Vector3.ZERO);q[i]=(g[zp[i]].basis.get_rotation_quaternion().inverse()*Quaternion(Vector3.UP,.16*sin(w))*Quaternion(Vector3.RIGHT,-.24)*g[i].basis.get_rotation_quaternion()).normalized()
		"schirm_geh","schirm_steh":arm(q,p,"R",m(.17,1.17,-.21),Vector3(-.55,.10,-.8),Vector3(.02,1,-.12),m(.40,.75,.10));faust(q,"R",1.0)
		"sitz_boden","sitz_strand":
			var zu:=name=="sitz_strand";p=huefte(q,m(0,.125,.12));neige(q,-.30 if zu else .10,.7)
			for se in ["R","L"]:
				var s:=1.0 if se=="R" else -1.0;fuss(q,p,se,m(s*(.13 if zu else .15),.085,(-.70 if zu and se=="L" else -.47)),0.0,m(s*.42,1.3,-.55))
				if zu:arm(q,p,se,m(s*.30,.045,.42),Vector3(s*.45,-.12,.9),Vector3(0,1,0),m(s*.62,.45,.60));faust(q,se,.1)
				else:arm(q,p,se,m(s*.17,.475+.006*sin(w),-.36),Vector3(-s*.35,-.45,-.85),Vector3(-s*.2,.9,-.3),m(s*.60,.30,.05));faust(q,se,.3)
		"leine":arm(q,p,"R",m(.25,.93,-.20),Vector3(0,-.45,-.9),Vector3(-.35,.85,-.3),m(.45,.8,.35));faust(q,"R",.9)
		"angeln","sitz_angeln":
			var y:=1.02 if name=="angeln" else .74;var z:=0.0 if name=="angeln" else -.20;var zu:=.02*sin(w*3.0)
			arm(q,p,"R",m(.10,y+zu,-.27+z),Vector3(-.65,-.05,-.75),Vector3(0,.42,-.9),m(.45,y-.3,.15));faust(q,"R",1.0);arm(q,p,"L",m(-.05,y+.14+zu*1.6,-.42+z),Vector3(.75,-.10,-.6),Vector3(0,.42,-.9),m(-.45,y-.3,.05));faust(q,"L",.9)
		"fegen":
			neige(q,.20,.3);var x:=.34*sin(w);var spitze:=Vector3(x+.05,.04,-.80);var oben:=Vector3(.16-x*.10,1.27,-.20);var ri:=(oben-spitze).normalized();var unten:=oben-ri*.42
			arm(q,p,"R",oben/bein_z,ri.cross(Vector3.RIGHT)*-1.0+Vector3(-.6,0,0),ri,m(.60,1.0,.20));faust(q,"R",1.0);arm(q,p,"L",unten/bein_z,ri.cross(Vector3.RIGHT)*-1.0+Vector3(.6,0,0),ri,m(-.60,.75,.10));faust(q,"L",1.0)
		"akkordeon":
			var zug:=.5+.5*sin(w*2.0);p+=m(.02*sin(w),0,0);q[0]=Quaternion(Vector3.BACK,.03*sin(w))*q[0]
			arm(q,p,"R",m(.235,1.10+.01*sin(w*8.0),-.24),Vector3(-.25,.10,-1),Vector3(-.2,1,0),m(.62,.85,.05));faust(q,"R",.45+.12*sin(w*8.0));arm(q,p,"L",m(-.225-.17*zug,1.10-.03*zug,-.24+.05*zug),Vector3(.25,.10,-1),Vector3(.2,1,0),m(-.70,.85,.05));faust(q,"L",.55)
		"gitarre":
			p+=m(.02*sin(w),0,0);var an:=sin(w*8.0);arm(q,p,"R",m(.10+.01*an,1.00+.055*an,-.215),Vector3(-.80,-.35,-.35),Vector3(.1,.7,-.6),m(.62,1.05,.05));faust(q,"R",.35)
			var gr:=.05*signf(sin(w*2.0))*smoothstep(0.0,.25,absf(sin(w*2.0)));arm(q,p,"L",m(-.40-gr,1.20+gr*.35,-.235),Vector3(.35,.55,-.70),Vector3(-.6,.7,.2),m(-.60,.80,-.05));faust(q,"L",.75)
		"liegen":
			q[0]=Quaternion(Vector3.RIGHT,PI*.5-.06)*q[0];p=huefte(q,m(0,.155,0));var at:=.006*sin(w*2.0)
			fuss(q,p,"R",m(.11,.10,-.82),PI*.5-.25,m(.18,1.0,-.45));fuss(q,p,"L",m(-.14,.095,-.46),.05,m(-.20,1.2,-.40))
			for se in ["R","L"]:var s:=1.0 if se=="R" else -1.0;arm(q,p,se,m(s*.10,.17+at,.77),Vector3(-s,.10,.15),Vector3(0,.1,1),m(s*.75,.18,.60));faust(q,se,.2)
		"kick":
			var a:=smoothstep(.0,.35,u)*(1.0-smoothstep(.35,.52,u));var v:=smoothstep(.35,.52,u)*(1.0-smoothstep(.62,1.0,u));neige(q,.10*a-.16*v);p.y-=.012;fuss(q,p,"L",m(-.10,.09,0),0.0,m(-.12,.5,-1.2));fuss(q,p,"R",m(.09,.09+.24*a+.30*v,.36*a-.62*v),-.75*a+.35*v,m(.12,.55,-1.3))
			arm(q,p,"L",m(-.42-.12*v,.98+.18*v,-.12*a-.30*v),Vector3(-.4,-.3,-.8),Vector3(0,1,0));arm(q,p,"R",m(.42,.95+.1*a,.10*v-.18*a),Vector3(.4,-.4,-.7),Vector3(0,1,0))
		"filmen":
			for se in ["R","L"]:var s:=1.0 if se=="R" else -1.0;arm(q,p,se,m(s*.085,1.50+.006*sin(w*2.0),-.36),Vector3(-s*.20,.62,-.75),Vector3(-s,.10,.10),m(s*.50,1.0,-.05));faust(q,se,.55)
		"malen":
			var x:=.10+.10*sin(w*2.0);var y:=1.30+.07*sin(w*5.0);arm(q,p,"R",m(x,y,-.50),Vector3(-.15,.10,-1),Vector3(-.3,1,0),m(.50,.90,.05));faust(q,"R",.65);arm(q,p,"L",m(-.20,1.05,-.27),Vector3(.75,.05,-.6),Vector3(0,.1,-1),m(-.45,.75,.1));faust(q,"L",.4)
		"rudern":
			var c:=cos(w);neige(q,.18+.36*c,.55)
			for se in ["R","L"]:var s:=1.0 if se=="R" else -1.0;arm(q,p,se,m(s*.20,.84+.07*sin(w),-.38-.30*c),Vector3(0,-.15,-1),Vector3(-s,.10,0),m(s*.50,.60,.30));faust(q,se,1.0);fuss(q,p,se,m(s*.13,.12,-.78),.30,m(s*.18,1.0,-.60))
		"hilfe":
			p+=m(0,.04*sin(w*2.0),0)
			for se in ["R","L"]:var s:=1.0 if se=="R" else -1.0;var f:=w*2.0+(0.0 if se=="R" else PI);arm(q,p,se,m(s*(.36+.12*sin(f)),1.72+.14*cos(f),-.12),Vector3(-s*.2,1,-.2),Vector3(-s,0,.3),m(s*.9,1.35,.1));fuss(q,p,se,m(s*.12,.12,.14*sin(f)),-.5,m(s*.14,.6,-1.0))
		"tisch_trinken":
			var t:=smoothstep(.30,.38,u)*(1.0-smoothstep(.56,.66,u));var sit:=fk(q,p);var mund:=(sit[KN.find("Bip01 Head")].origin*bein_z)+Vector3(.03,.03,-.15);var ab:=Vector3(.20,.80,-.42);var o:Vector3=ab.lerp(mund+Vector3(.03,-.05,-.03),t);arm(q,p,"R",o/bein_z,Vector3(-.75,.12+.4*t,-.55),Vector3(0,1,.35*t),m(.55,.70,-.05));faust(q,"R",.8)
		"zapfen":
			var t:=smoothstep(.10,.22,u)*(1.0-smoothstep(.62,.74,u));arm(q,p,"R",m(.16,1.28-.10*t,-.40+.10*t),Vector3(-.2,-.1,-1),Vector3(0,1,.4*t),m(.55,.9,.1));faust(q,"R",.9);arm(q,p,"L",m(-.10,1.05,-.40),Vector3(.5,0,-.85),Vector3(0,1,0),m(-.5,.75,.1));faust(q,"L",.75)
	return p
