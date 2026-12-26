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
var lib:=AnimationLibrary.new();var info:={}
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
	a.optimize(.012,.012,4);lib.add_animation(name,a);info[name]=inf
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
