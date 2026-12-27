extends Node
## Spielt das Spiel selbststaendig: laeuft mit nachgeahmten Eingaben zu den Zielen, redet, kaempft und faehrt.
## Aufruf: godot --headless --fixed-fps 60 --path . res://test/bot.tscn -- [ab=0] [bis=8] [zeit=900] [spring=1] [unsterblich=1]
var st:Node;var opt:={"ab":0,"bis":8,"zeit":900.0,"spring":0,"unsterblich":1,"bilder":0,"fuss":0};var t:=0.0;var _alt:="";var weg:PackedVector3Array=[];var wi:=0;var _wz:=Vector3.INF;var _wt:=0.0;var _steckt:=0.0;var _ap:=Vector3.ZERO;var _druck:={};var _n:=0;var fehler:=0;var _am:=-1;var _tt:=0.0;var _k:=0.0;var fest_n:=0;var _fe:=0.0;var _au_t:=0.0;var _ki:Streifenwagen;var _bild:=0;var _bt:=0.0;var _jt:=0.0
func _ready()->void:
	if OS.get_environment("STUMM3D")!="":get_viewport().disable_3d=true;if OS.get_environment("BOTNAME")=="":get_window().content_scale_size=Vector2i(160,90)
	process_mode=Node.PROCESS_MODE_ALWAYS;process_physics_priority=-100
	for a in OS.get_cmdline_user_args():var q:=a.split("=");if q.size()==2:opt[q[0]]=float(q[1])
	st=load("res://szenen/start.tscn").instantiate();add_child(st);await get_tree().process_frame
	while not (Spiel.menue and Spiel.menue.offen and Spiel.menue.seite=="haupt"):await get_tree().process_frame
	print("Hauptmenue nach ",Time.get_ticks_msec()," ms");DirAccess.remove_absolute("user://spielstand.json");Spiel.neuer_stand()
	if int(opt.ab)>0:
		Spiel.stand.auftrag=int(opt.ab);if int(opt.ab)>=5:Spiel.stand.besitz=["faust","brecheisen"]
		if int(opt.ab)>=7:Spiel.stand.besitz=["faust","brecheisen","pistole"];Spiel.stand.munition=40
		Spiel.stand.stunde=9.0;Spiel.stand.ort=[-128.5,2.3,186.0];Spiel.stand.blick=-1.5
		await st.beginnen(false)
		if opt.has("cp"):Spiel.auftraege.cpd={"nr":int(opt.ab),"ort":Spiel.boden(opt.x,opt.z)+Vector3.UP*.1 if opt.has("x") else Spiel.spieler.global_position,"blick":deg_to_rad(float(opt.get("blick",0))),"stunde":float(opt.get("stunde",12))}
		if opt.has("x"):Spiel.spieler.versetze(Spiel.boden(opt.x,opt.z)+Vector3.UP*.1,0.0)
		if opt.has("cp"):Zeit.setze(float(opt.get("stunde",12)));Spiel.auftraege.start_weg();Spiel.auftraege.starte(int(opt.ab),int(opt.cp))
	else:
		await st.figurwahl();await get_tree().create_timer(.5).timeout;Spiel.menue.gewaehlt.emit("figur")
		while not Spiel.laeuft:await get_tree().process_frame
	print("Spiel laeuft, Auftrag ",Spiel.stand.auftrag);t=0.0;_am=int(Spiel.stand.auftrag)
	for m in OS.get_environment("MERKE").split(",",false):Folgen.merke(m)
	if OS.get_environment("KAP")!="":await _kapitel(OS.get_environment("KAP"))
## Ein Kapitel des zweiten Teils wirklich spielen: KAP=h3 MERKE=pakt,beweis WAHL=0,2 bot.sh name ab=8 bis=9 zeit=400
var kap:="";var kap_n:=0;var schaden_s:=0.0;var _lp:=100.0;var _wnr:=0
func _kapitel(id:String)->void:
	if id.begins_with("z"):Spiel.stand.auftrag=mini(6,int(Spiel.neben.finde(id).get("bis_auftrag",6)));_am=Spiel.stand.auftrag;Spiel.auftraege.start_weg()
	Einstellungen.set_meta("keine_ereignisse",true)
	for m in OS.get_environment("MERKE").split(",",false):Folgen.merke(m)
	var q:=Spiel.neben.finde(id);for m in q.get("wenn",[]):Folgen.merke(m)
	if id.begins_with("f"):for x in Kapitel.LISTE_H+Zwischenspiel.LISTE_Z+KaltesWasser.LISTE_K:Spiel.neben.setze_stand(x.id,2)
	if id.begins_with("k"):
		for x in KaltesWasser.LISTE_K:if x.id!=id and x.id<id:Spiel.neben.setze_stand(x.id,2)
		for x in ["h1","h7","e1","e2","e3"]:Spiel.neben.setze_stand(x,2)
	for x in Kapitel.LISTE_H:
		if x.id==id or id.begins_with("z"):break
		Spiel.neben.setze_stand(x.id,2)
	if not Spiel.neben._zeit(q):Zeit.setze(fposmod(float(q.von)+1.0,24.0))
	var o:=Spiel.neben.ort(q);var d:=float(q.ort[2]);var v:=Vector3(-sin(d),0,-cos(d));Spiel.spieler.versetze(o+v*1.6+Vector3.UP*.1,d+PI);Spiel.spieler.geld=100
	for i in 40:
		await get_tree().create_timer(.25).timeout;if Spiel.neben.figur.has(id) and Spiel.neben.figur[id].global_position.distance_to(o)<1.0:break
	Spiel.fahndung_setzen(0);kap_n+=1;_wnr=0;schaden_s=0.0;_tt=0.0;Spiel.neben._ansprechen(q);print("[%5.0f s] >>> Kapitel %s %s, Versuch %d, begonnen %s"%[t,id,q.name,kap_n,Spiel.auftraege.aktiv]);kap=id
func _kap_takt()->bool:
	var s:=Spiel.spieler;if s.leben<_lp:schaden_s+=_lp-s.leben
	_lp=s.leben
	if _n%480==0:
		var l:=[];for v in Spiel.verkehr.get_children()+Spiel.welt.get_children():if v is Fahrzeug and v!=s.auto:for k in v.get_children():if k is Streifenwagen:l.append("%s %d m v%.0f%s"%[v.art,int(v.global_position.distance_to(s.global_position)),v.linear_velocity.length()," wild" if k.wild else ""])
		if not l.is_empty():print("     %3.0f s Tempo %.0f, Fahndung %d, Verfolger: %s"%[t,s.auto.linear_velocity.length() if s.auto else 0.0,Spiel.fahndung,l])
	if Spiel.auftraege.aktiv:return false
	var gut:=Spiel.neben.stand(kap)==2;print("[%5.0f s] <<< %s %s nach %.0f s, eingesteckt %d Schaden, Taler %d, Ruf %s %s"%[t,kap,"geschafft" if gut else "GESCHEITERT",_tt,int(schaden_s),s.geld,Spiel.stand.folgen.wert,Spiel.stand.folgen.merk.keys()])
	var id:=kap;kap="";alle_los()
	if gut or kap_n>=2:print("ENDE Kapitel ",id," festgesteckt ",fest_n);get_tree().quit();set_physics_process(false)
	else:_kapitel(id)
	return true
var _zeile:="";var _lies:=0.0;var _knipst:=false
func _foto()->void:
	if _knipst:return
	_knipst=true;var v:=get_viewport();v.disable_3d=false;for i in 3:await get_tree().process_frame
	await RenderingServer.frame_post_draw;v.get_texture().get_image().save_jpg("%s/bf_%s_%03d.jpg"%[OS.get_environment("AUS") if OS.has_environment("AUS") else "/tmp/haversund",OS.get_environment("BOTNAME"),_bild],.9);print("Bild %d bei %.0f s %s | %s"%[_bild,t,Spiel.spieler.global_position.snapped(Vector3.ONE),Spiel.hud.ut_text if Spiel.in_gespraech else Spiel.hud.auftrag_text]);_bild+=1
	v.disable_3d=OS.get_environment("STUMM3D")!="";_knipst=false
func druck(n:String,ja:=true,st2:=1.0)->void:
	if ja:Input.action_press(n,st2);_druck[n]=true
	elif _druck.has(n):Input.action_release(n);_druck.erase(n)
func tipp(n:String)->void:
	if not _druck.has("~"+n):Input.action_press(n);_druck["~"+n]=2
func los()->void:
	for n in _druck.keys():
		if n.begins_with("~"):
			_druck[n]-=1
			if _druck[n]<=0:Input.action_release(n.substr(1));_druck.erase(n)
func alle_los()->void:
	for n in _druck.keys():Input.action_release(n.trim_prefix("~"))
	_druck.clear()
func _physics_process(dt:float)->void:
	los();if st==null or Spiel.spieler==null or Spiel.auftraege==null:return
	if Spiel.menue.hauptmenue or Spiel.menue.offen:return
	t+=dt;_n+=1;var s:=Spiel.spieler;var h:=Spiel.hud;_tt+=dt;_k-=dt
	if kap!="" and _kap_takt():return
	if int(opt.unsterblich)==1 and s.leben<60.0:s.leben=100.0;_lp=100.0
	_jt=_jt+dt if Spiel.fahndung>0 else 0.0
	if opt.has("frieden") and _jt>float(opt.frieden):print("[%5.0f s] (Test: Fahndung nach %d s beendet)"%[t,int(_jt)]);Spiel.fahndung_setzen(0)
	var an:=int(Spiel.stand.auftrag)
	if an!=_am:print("[%5.0f s] === Auftrag %d geschafft (%s) in %.0f s, Geld %d, Uhr %s"%[t,an,Auftraege.LISTE[an-1],_tt,s.geld,Zeit.uhr()]);_am=an;_tt=0.0
	if h.auftrag_text!=_alt:_alt=h.auftrag_text;_fe=0.0;_wz=Vector3.INF;if _alt!="":print("[%5.0f s] Ziel: %s | %s bei %s"%[t,h.auftrag_name,_alt,s.global_position.snapped(Vector3.ONE*.1)])
	if not h._titel.is_empty() and h._titel.z<dt*1.5:print("[%5.0f s] Titel: %s – %s"%[t,h._titel.t,h._titel.u])
	if an>=int(opt.bis) or t>float(opt.zeit):
		alle_los();print("ENDE bei Auftrag ",an," nach ",int(t)," s Spielzeit, festgesteckt ",fest_n);get_tree().quit();set_physics_process(false);return
	if opt.has("status") and fmod(t,float(opt.status))<dt:
		var gl:=[];for e in get_tree().get_nodes_in_group("gegner"):if not e.ko and e.global_position.distance_to(s.global_position)<60.0:gl.append("%s/%d"%[Gegner.A.keys()[e.a],int(e.global_position.distance_to(s.global_position))])
		print("   . %4.0f s %s %s v=%.1f fahndung=%d leben=%d ziele=%d gespraech=%s %s %s"%[t,Spieler.Z.keys()[s.z],s.global_position.snapped(Vector3.ONE*.1),(s.auto.linear_velocity.length() if s.auto else s.velocity.length()),Spiel.fahndung,int(s.leben),h.ziele.size(),Spiel.in_gespraech,"" if s.auto==null else "gas %.1f lenk %.1f Auto %d Rad %d ri %d/%d"%[s.auto.gas,s.auto.lenk,int(s.auto.leben),s.auto.boden_raeder,_ki.ri if _ki else -1,_ki.route.size() if _ki else -1]," ".join(gl)])
		if s.auto==null and s.get_slide_collision_count()>0:
			var bl:=[];for i in s.get_slide_collision_count():var kc:=s.get_slide_collision(i);var kb:=kc.get_collider() as Node;if absf(kc.get_normal().y)<.6 and kb:bl.append("%s %s n%s"%[kb.get("art") if kb is Fahrzeug else kb.name,kc.get_position().snapped(Vector3.ONE*.1),kc.get_normal().snapped(Vector3.ONE*.1)])
			if not bl.is_empty():print("        Stoesst an: ",bl," Ziel ",h._zp(h.ziele[0]) if not h.ziele.is_empty() else null)
		if s.auto:
			var au:=[];for b in Spiel.verkehr.autos:if is_instance_valid(b) and b!=s.auto and b.global_position.distance_to(s.global_position)<14.0:au.append("%s %s v%.0f frei=%s ins=%s"%[b.art,(s.auto.global_transform.affine_inverse()*b.global_position).snapped(Vector3.ONE*.1),b.linear_velocity.length(),b.frei,b.insasse!=null])
			var be:=[];for b in s.auto.get_colliding_bodies():be.append(b.name)
			print("        Autos: ",au," Beruehrt: ",be," Bahn ",Spiel.verkehr.bahn.global_position.snapped(Vector3.ONE))
	if float(opt.bilder)>0:
		# Bilderbogen: alle <bilder> Sekunden und bei jeder neuen Gespraechszeile ein Bild (3D sonst aus, damit es schnell bleibt)
		var neu:bool=Spiel.in_gespraech and Spiel.hud.ut_text!="" and Spiel.hud.ut_text!=_zeile
		if neu:_zeile=Spiel.hud.ut_text;_bt=.9;_lies=1.5
		_bt-=dt;if _bt<=0.0:_bt=float(opt.bilder);_foto()
	_lies-=dt
	if Spiel.in_gespraech:
		druck("vor",false);druck("rennen",false);if not h.wahl_.is_empty() and OS.get_environment("WAHL")!="":
			if not h.wahl_.has("nr"):h.wahl_["nr"]=_wnr;_wnr+=1
			var wl:=OS.get_environment("WAHL").split(",");h.wahl_.i=mini(int(wl[mini(int(h.wahl_.nr),wl.size()-1)]),(h.wahl_.l as Array).size()-1)
		if _n%14==0 and _lies<=0.0:tipp("weiter")
		return
	if not Spiel.laeuft or s.z==Spieler.Z.KO:alle_los();return
	if s.z==Spieler.Z.FEST:druck("vor",false);return
	# Kampf
	var ge:Gegner=null;var gd:=60.0
	for e in get_tree().get_nodes_in_group("gegner"):
		if e.ko or e.a==Gegner.A.FEST:continue
		var ist_ziel:=false
		for z in h.ziele:if z.get("node")==e:ist_ziel=true
		if e.a!=Gegner.A.KAMPF and not ist_ziel:continue
		var d:float=e.global_position.distance_to(s.global_position);if d<gd and (d<6.0 or ist_ziel):gd=d;ge=e
	if ge and s.z!=Spieler.Z.AUTO and not (Spiel.fahndung>0 and ge.is_in_group("wache")):
		if s.hat_waffe("pistole") and (s.munition>0 or s.magazin>0) and ge.waffe=="pistole":
			if s.waffe!="pistole":s.waffe_nehmen("pistole")
			var se:=s.sicht(ge) and gd<34.0;druck("zielen",se);druck("vor",false);druck("rennen",false)
			if se:
				var d:=ge.brust()-Spiel.kamera.c.global_position;Spiel.kamera.gier=atan2(-d.x,-d.z);Spiel.kamera.neig=atan2(d.y,Vector2(d.x,d.z).length());_tt+=0.0
				if s.magazin<=0:tipp("laden")
				elif _n%16==0 and s.zielt:tipp("schiessen")
				return
		else:
			druck("zielen",false)
			if gd<2.4:
				druck("vor",false);druck("rennen",false);if _k<=0.0:_k=.42;tipp("schlagen")
				return
		_gehe(ge.global_position,dt,1.8);return
	druck("zielen",false)
	# Ziel
	if s.z==Spieler.Z.AUTO:_fahre(dt);return
	if _ki and is_instance_valid(_ki):_ki.queue_free();_ki=null
	if not s.naechstes.is_empty() and s.naechstes.has("tu") and _zieltext(s.naechstes) and _n%20==0:tipp("aktion")
	if h.ziele.is_empty():druck("vor",false);druck("rennen",false);return
	var z:Dictionary=h.ziele[0];var o:=h._zp(z);if o==Vector3.INF:return
	if z.get("node") is Fahrzeug:
		if s.global_position.distance_to(o)<3.6 and _n%30==0:
			var a:=Spiel.verkehr.naechstes_auto(s.global_position);if a==z.node:tipp("aktion")
	if h.auftrag_text.begins_with("Fotografiere") and not s.sicht(z.node):o=Spiel.boden(58,108)
	var folgt:=h.auftrag_text.begins_with("Folge dem Mann")
	if folgt or h.auftrag_text.begins_with("Fotografiere"):var dd:=o-s.global_position;Spiel.kamera.gier=atan2(-dd.x,-dd.z);Spiel.kamera.neig=0.0
	if o.y<-1.2 or s.taucht:_tauche(o);return
	_gehe(o,dt,21.0 if folgt else (12.0 if h.auftrag_text.begins_with("Fotografiere") and s.sicht(z.node) else (1.1 if not z.get("node") is Fahrzeug else 2.2)))
	if folgt:druck("rennen",false)
## Zum Wrack: hinschwimmen, abtauchen, hinzielen, bei knapper Luft auftauchen
func _tauche(o:Vector3)->void:
	var s:=Spiel.spieler;var m:=s.global_position+Vector3.UP*.4;var d:=o-m;var l:=Vector2(d.x,d.z).length();Spiel.kamera.gier=atan2(-d.x,-d.z);druck("ducken",false);druck("springen",false)
	if s.z==Spieler.Z.SCHWIMMEN and not s.taucht:
		Spiel.kamera.neig=-.2;druck("vor",l>2.5);if l<3.0 and s.luft>20.0 and o.y<-1.2 and _n%30==0:tipp("ducken")
		return
	if s.taucht:
		if s.luft<7.0 or o.y>-1.2:druck("vor",false);druck("springen");return
		Spiel.kamera.neig=clampf(atan2(d.y,maxf(l,.1)),-1.1,.9);druck("vor",d.length()>.7);druck("ducken",d.y<-1.0 and l<1.5);return
	druck("vor");druck("rennen",false);if _n%50==0:tipp("springen")
func _zieltext(d:Dictionary)->bool:
	var z:Dictionary=Spiel.hud.ziele[0] if Spiel.hud.ziele.size()>0 else {};if z.is_empty():return false
	if d.has("vorrang") and float(d.vorrang)>=1.5:return true
	if d.has("node") and d.node is Passant and (d.node as Passant).rolle=="personal":return true
	return false
var _pend:=Vector3.INF
func _gehe(o:Vector3,dt:float,nah:float)->void:
	var s:=Spiel.spieler;var p:=s.global_position;var d:=o-p;var l:=Vector2(d.x,d.z).length()
	if l<nah and absf(d.y)<2.0:druck("vor",false);druck("rennen",false);_steckt=0.0;return
	if float(opt.spring)>0.0 and l>14.0 and Spiel.fahndung==0:
		var q:=o+(p-o).normalized()*6.0;q=Navi.aktuell.punkt(q) if l<90.0 else Spiel.netz.gehn[Spiel.netz.gehknoten(o)];if q.distance_to(p)>3.0 and q.distance_to(o)<l:s.versetze(q+Vector3.UP*.1,s.rotation.y);_wz=Vector3.INF;return
	_wt-=dt
	if _wz==Vector3.INF or _wz.distance_to(o)>1.5 or (_wt<=0.0 and (wi>=weg.size() or weg.size()<2)):_wz=o;_wt=2.0;_route(p,o)
	while wi<weg.size() and Vector2(weg[wi].x-p.x,weg[wi].z-p.z).length()<.55:wi+=1
	var q:=weg[wi] if wi<weg.size() else o;d=q-p;Spiel.kamera.gier=lerp_angle(Spiel.kamera.gier,atan2(-d.x,-d.z),.35);druck("vor");druck("rennen",l>5.0 and s.z!=Spieler.Z.SCHWIMMEN)
	if _n%600==0:   # pendelt auf der Stelle, weil der Weg immer neu anders herum gesucht wird
		if p.distance_to(_pend)<4.0 and l>8.0 and wi<weg.size():print("[%5.0f s] PENDELT bei %s nach %s"%[t,p.snapped(Vector3.ONE*.1),o.snapped(Vector3.ONE)]);s.versetze(weg[mini(wi+4,weg.size()-1)]+Vector3.UP*.1,s.rotation.y)
		_pend=p
	if _n%60==0:
		if p.distance_to(_ap)<.5:
			_steckt+=1.0;if _steckt==3.0:_wz=Vector3.INF
			elif _steckt==4.0 or (s.z==Spieler.Z.SCHWIMMEN and _steckt>=2.0):tipp("springen")
			elif _steckt>=7.0:
				fest_n+=1;print("[%5.0f s] FEST bei %s (Zustand %s) auf dem Weg nach %s, naechster Punkt %s"%[t,p.snapped(Vector3.ONE*.1),Spieler.Z.keys()[s.z],o.snapped(Vector3.ONE*.1),q.snapped(Vector3.ONE*.1)]);_steckt=0.0;s.versetze((q if q.distance_to(p)>.6 else (weg[mini(wi+3,weg.size()-1)] if weg.size()>0 else o))+Vector3.UP*.15,s.rotation.y)
		else:_steckt=maxf(0.0,_steckt-1.0)
		_ap=p
func _route(p:Vector3,o:Vector3)->void:
	weg=[];wi=0
	if p.distance_to(o)<85.0:
		weg=Navi.aktuell.weg(p,o);if weg.size()>1 and weg[weg.size()-1].distance_to(o)<4.0:return
	# grob ueber Gehwege, fein ueber das Wegenetz bis etwa 45 m voraus
	var g:PackedVector3Array=[];var n:=Spiel.netz;var w:=n.fussweg(n.gehknoten(p),n.gehknoten(o))
	for i in range(1,w.size()):
		for e in n.gehk[w[i-1]]:if e[0]==w[i]:g.append_array(e[1]);break
	g.append(o);var k:=0;var bd:=1e9
	for i in g.size():var d:=g[i].distance_to(p);if d<bd:bd=d;k=i
	var l:=0.0
	while k<g.size()-1 and l<45.0:l+=g[k].distance_to(g[k+1]);k+=1
	weg=Navi.aktuell.weg(p,g[k]);if weg.size()<2:weg=PackedVector3Array([g[k]])
func _fahre(dt:float)->void:
	var s:=Spiel.spieler;var h:=Spiel.hud;druck("vor",false);druck("rennen",false);var a:=s.auto
	var zp:=h._zp(h.ziele[0]) if h.ziele.size()>0 else Vector3.INF
	if _ki==null or not is_instance_valid(_ki) or _ki.auto!=a:
		if not a.has_meta("mess"):a.set_meta("mess",true);a.rammt.connect(_stoss.bind(a))
		_ki=Streifenwagen.new();_ki.auto=a;_ki.modus="ziel";_ki.tempo=20.0;add_child(_ki);_ki.set_physics_process(false);_au_t=0.0
	if zp==Vector3.INF:
		# Flucht vor der Wache: weite Ziele anfahren
		if _au_t<=0.0 or _ki.fertig:_au_t=20.0;zp=Vector3([-420,-240,120,230,-120].pick_random(),4,[70,-160,-170,80,-70].pick_random());_ki.ziel_ort=zp;_ki._t=0.0;_ki.fertig=false
		_au_t-=dt
	elif h.ziele[0].get("node") is Fahrzeug and h.ziele[0].node!=a:_ki.modus="jagd";_ki.ziel=h.ziele[0].node;_ki.tempo=26.0
	else:
		if _ki.ziel_ort!=zp:_ki.ziel_ort=zp;_ki._t=0.0;_ki.fertig=false
	var alt:=a.gehoert_spieler;a.gehoert_spieler=false;_ki._physics_process(dt);a.gehoert_spieler=alt
	if a and is_instance_valid(a) and zp!=Vector3.INF and h.ziele.size()>0 and not h.ziele[0].get("node") is Fahrzeug and _ki.modus=="ziel":
		var vv:=a.linear_velocity.length();var dz:=Vector2(a.global_position.x-zp.x,a.global_position.z-zp.z).length()
		if dz<clampf(vv*vv/13.0+5.0,8.0,26.0) and (dz<8.0 or a.linear_velocity.normalized().dot((zp-a.global_position).normalized())>.6):a.gas=-1.0 if vv>1.5 else 0.0;a.hand=vv<=1.5
	if a and is_instance_valid(a):
		druck("gas",a.gas>.05,clampf(a.gas,0,1));druck("bremse",a.gas<-.05,clampf(-a.gas,0,1));druck("links",a.lenk<-.03,clampf(-a.lenk,0,1));druck("rechts",a.lenk>.03,clampf(a.lenk,0,1));druck("handbremse",a.hand);a.verkehr={}
## Protokoll der Zusammenstoesse (nur Aufprall, der Schaden macht)
func _stoss(o:Node,rel:float,a:Fahrzeug)->void:
	if rel<=5.0:return
	var was:="Streife" if o is Fahrzeug and o.sirene else ("Auto" if o is Fahrzeug else ("Person" if o.has_method("schaden") else str(o.name)));print("     STOSS %s %.0f m/s bei (%.0f, %.0f), Wagen %d"%[was,rel,a.global_position.x,a.global_position.z,int(a.leben)])
