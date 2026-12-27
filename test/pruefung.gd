extends "res://test/bot.gd"
## Prueft einzelne Spielsysteme mit nachgeahmten Eingaben. Aufruf: ... res://test/pruefung.tscn -- bewegung wasser deckung ...
var ziel_p:=Vector3.INF;var ziel_nah:=.7;var gut:=0;var schlecht:=0
func _ready()->void:
	process_mode=Node.PROCESS_MODE_ALWAYS;process_physics_priority=-100
	st=load("res://szenen/start.tscn").instantiate();add_child(st)
	while not (Spiel.menue and Spiel.menue.offen and Spiel.menue.seite=="haupt"):await get_tree().process_frame
	DirAccess.remove_absolute("user://spielstand.json");Spiel.neuer_stand();Spiel.stand.auftrag=8;Spiel.stand.fertig=true;Spiel.stand.geld=200;Spiel.stand.besitz=["faust","brecheisen","pistole"];Spiel.stand.munition=40;Spiel.stand.stunde=12.0;Spiel.stand.ort=[24.0,4.6,-20.0]
	await st.beginnen(false);await w(.5)
	for a in OS.get_cmdline_user_args():
		if has_method("t_"+a):print("--- ",a);await call("t_"+a);ziel_p=Vector3.INF;alle_los();await w(.3)
	print("ERGEBNIS: ",gut," gut, ",schlecht," schlecht");get_tree().quit()
func _physics_process(dt:float)->void:
	los();if st==null or Spiel.spieler==null:return
	_n+=1;t+=dt
	if ziel_p!=Vector3.INF:_gehe(ziel_p,dt,ziel_nah)
func w(s:float)->void:
	for i in int(s*60):await get_tree().physics_frame
func tipp(n:String)->void:
	if not _druck.has("~"+n):Input.action_press(n);_druck["~"+n]=4
## echte Tasten- und Controllerereignisse, wie sie vom Betriebssystem kommen
func taste(k:int)->void:
	for ja in [true,false]:var e:=InputEventKey.new();e.physical_keycode=k;e.keycode=k;e.pressed=ja;Input.parse_input_event(e);await w(.08)
func knopf(k:int)->void:
	for ja in [true,false]:var e:=InputEventJoypadButton.new();e.button_index=k;e.pressed=ja;e.pressure=1.0 if ja else 0.0;Input.parse_input_event(e);await w(.08)
func ok(ja:bool,was:String)->void:
	if ja:gut+=1
	else:schlecht+=1
	print("  ","ok     " if ja else "FEHLER ",was)
func hin(p:Vector3,nah:=.7,zeit:=30.0)->bool:
	ziel_p=p;ziel_nah=nah;_wz=Vector3.INF;_steckt=0.0;var z:=0.0;var s:=Spiel.spieler
	while z<zeit:
		await get_tree().physics_frame;z+=1.0/60.0;var d:=p-s.global_position
		if Vector2(d.x,d.z).length()<nah+.1 and absf(d.y)<2.2:ziel_p=Vector3.INF;druck("vor",false);druck("rennen",false);await w(.25);return true
	ziel_p=Vector3.INF;druck("vor",false);druck("rennen",false);return false
func kiste(p:Vector3,g:Vector3)->StaticBody3D:
	var b:=StaticBody3D.new();var c:=CollisionShape3D.new();var f:=BoxShape3D.new();f.size=g;c.shape=f;b.add_child(c);b.collision_layer=1;add_child(b);b.global_position=p+Vector3.UP*g.y*.5;return b
func t_bewegung()->void:
	var s:=Spiel.spieler;Spiel.leute.aus=true;Spiel.leute.alle_weg();var p:=Spiel.boden(26,-14);s.versetze(p+Vector3.UP*.1,0.0);Spiel.kamera.gier=0.0;await w(.6);var y0:=s.global_position.y;tipp("springen");var hm:=0.0
	for i in 70:await get_tree().physics_frame;hm=maxf(hm,s.global_position.y-y0)
	ok(hm>.6 and hm<1.8 and s.z==Spieler.Z.FREI,"Sprung %.2f m hoch, danach %s"%[hm,Spieler.Z.keys()[s.z]])
	druck("vor");await w(1.2);var v1:=s.velocity.length();druck("rennen");await w(1.0);var v2:=s.velocity.length();alle_los();await w(.8);ok(v1>1.0 and v2>v1+1.5 and s.velocity.length()<.2,"Gehen %.1f m/s, Rennen %.1f m/s, Stehen %.1f"%[v1,v2,s.velocity.length()])
	tipp("ducken");await w(.6);var gd:=s.geduckt;tipp("ducken");await w(.6);ok(gd>.8 and s.geduckt<.2,"Ducken %.1f und wieder auf %.1f"%[gd,s.geduckt])
	druck("vor");tipp("rolle");await w(.15);var r:=s.z==Spieler.Z.ROLLE;await w(1.2);alle_los();ok(r and s.z==Spieler.Z.FREI,"Rolle")
	for h:float in [.6,.9,1.2,1.6,2.0,2.3,2.8]:
		var q:=Spiel.boden(26,-14);var b:=kiste(q+Vector3(0,0,-2.0),Vector3(3,h,1.6));s.versetze(q+Vector3.UP*.1,0.0);Spiel.kamera.gier=0.0;await w(.4);druck("vor");await w(.75);tipp("springen");await w(.1);var kl:=s.z==Spieler.Z.KLETTERN;await w(.2);druck("vor",false);await w(1.4);var y:=s.global_position.y-q.y;b.queue_free();await w(.3)
		ok((absf(y-h)<.25) if h<2.5 else y<.4,"Kiste %.1f m: danach %.2f m hoch (Klettern %s)"%[h,y,kl])
	for h:float in [.8,1.1]:
		var q:=Spiel.boden(26,-14);var b:=kiste(q+Vector3(0,0,-1.6),Vector3(3,h,.3));s.versetze(q+Vector3.UP*.1,0.0);Spiel.kamera.gier=0.0;await w(.4);druck("vor");await w(.6);tipp("springen");await w(1.0);alle_los();await w(.6);ok(s.global_position.z<q.z-1.9 and s.global_position.y-q.y<.4,"Mauer %.1f m uebersprungen: z %.2f"%[h,s.global_position.z-q.z]);b.queue_free();await w(.2)
	Spiel.leute.aus=false
func t_wasser()->void:
	var s:=Spiel.spieler;s.versetze(Vector3(-60,1.0,199),0.0);Spiel.kamera.gier=0.0;await w(1.8);ok(s.z==Spieler.Z.SCHWIMMEN,"Im Hafenbecken: %s, y %.2f"%[Spieler.Z.keys()[s.z],s.global_position.y])
	druck("vor");var z:=0.0
	while z<14.0 and s.global_position.y<1.8:
		await w(.4);z+=.4;tipp("springen")
	alle_los();await w(1.0);ok(s.global_position.y>1.9,"An der Kaimauer hinauf nach %.0f s: %s y %.2f"%[z,s.global_position.snapped(Vector3.ONE*.1),s.global_position.y])
	s.versetze(Vector3(-300,.5,345),0.0);Spiel.kamera.gier=0.0;await w(1.8);var im:=s.z==Spieler.Z.SCHWIMMEN;druck("vor");druck("rennen");z=0.0
	while z<30.0 and not (s.z==Spieler.Z.FREI and s.global_position.y>.4):await w(.5);z+=.5
	alle_los();ok(im and s.z==Spieler.Z.FREI and s.global_position.y>.3,"Am Strand an Land nach %.0f s: %s"%[z,s.global_position.snapped(Vector3.ONE*.1)])
	s.versetze(Vector3(-100,.5,300),PI*.5);Spiel.kamera.gier=PI*.5;await w(1.2);druck("vor");z=0.0
	while z<30.0 and s.global_position.y<2.0:await w(.4);z+=.4;tipp("springen")
	alle_los();await w(.8);ok(s.global_position.y>2.2,"An der Mole hinauf nach %.0f s: %s"%[z,s.global_position.snapped(Vector3.ONE*.1)])
## Aus dem Wasser kommt man ueberall im Hafenbecken wieder heraus, auch zwischen Stegen und Booten
func t_ausstieg_wasser()->void:
	var s:=Spiel.spieler;Einstellungen.set_meta("keine_ereignisse",true);var schlecht:=[]
	for o:Vector2 in [Vector2(-90,214),Vector2(-94.2,193),Vector2(-97.8,193),Vector2(-59,193),Vector2(-90,207),Vector2(-77,206),Vector2(-50,210),Vector2(-30,206),Vector2(0,205),Vector2(60,204),Vector2(120,206),Vector2(-130,212),Vector2(-60,230)]:
		s.versetze(Vector3(o.x,-1.1,o.y),0.0);Spiel.kamera.gier=0.0;await w(.4);var z:=0.0;druck("vor")
		while z<24.0 and s.global_position.y<1.0:
			await w(.4);z+=.4;tipp("springen")
		alle_los();if s.global_position.y<1.0:schlecht.append([o,s.global_position.snapped(Vector3.ONE*.1),Spieler.Z.keys()[s.z],int(s.is_on_floor())])
		else:print("     %s nach %.0f s oben bei %s"%[o,z,s.global_position.snapped(Vector3.ONE*.1)])
	ok(schlecht.is_empty(),"Ueberall wieder heraus: %s"%[schlecht])
func t_deckung()->void:
	var s:=Spiel.spieler;Spiel.leute.aus=true;Spiel.leute.alle_weg();Spiel.fahndung_aus=true;var q:=Spiel.boden(26,-14);var b:=kiste(q+Vector3(0,0,-1.6),Vector3(4,1.0,.5));s.versetze(q+Vector3(0,.1,-.2),0.0);Spiel.kamera.gier=0.0;s.waffe_nehmen("pistole");await w(.5);tipp("deckung");await w(.7);ok(s.z==Spieler.Z.DECKUNG and s.geduckt>.8,"Niedrige Deckung: %s, geduckt %.1f"%[Spieler.Z.keys()[s.z],s.geduckt])
	var m:=s.magazin;druck("zielen");await w(.7);ok(s.zielt and s.geduckt<.3,"Aus der Deckung zielen: %s, geduckt %.1f"%[s.zielt,s.geduckt]);tipp("schiessen")
	await w(.4);ok(s.magazin==m-1,"Schuss: Magazin %d -> %d"%[m,s.magazin]);druck("zielen",false);await w(.7);ok(s.z==Spieler.Z.DECKUNG and s.geduckt>.7,"Zurueck in der Deckung");var x0:=s.global_position.x;druck("rechts");await w(1.0);druck("rechts",false);ok(absf(s.global_position.x-x0)>.8,"An der Deckung entlang: %.1f m"%absf(s.global_position.x-x0));tipp("deckung");await w(.4);ok(s.z==Spieler.Z.FREI,"Deckung verlassen");b.queue_free()
	b=kiste(q+Vector3(-2.0,0,-1.6),Vector3(4,2.6,.5));s.versetze(q+Vector3(-.5,.1,-.2),0.0);Spiel.kamera.gier=0.0;await w(.4);tipp("deckung");await w(.7);ok(s.z==Spieler.Z.DECKUNG,"Hohe Deckung: %s"%Spieler.Z.keys()[s.z]);var sx:=s.global_position.x;druck("zielen");await w(1.0);ok(s.zielt and s.global_position.x>sx+.3,"An der Kante heraustreten: %.2f m"%(s.global_position.x-sx));druck("zielen",false);await w(.8);ok(absf(s.global_position.x-sx)<.25,"Zurueck hinter die Kante: %.2f"%(s.global_position.x-sx));tipp("deckung");await w(.3);b.queue_free();tipp("laden");await w(2.4);ok(s.magazin==12,"Nachladen: Magazin %d, Vorrat %d"%[s.magazin,s.munition]);Spiel.leute.aus=false;Spiel.fahndung_aus=false
## Das Wegenetz wird nebenher gebaut; im Zeitraffer braucht es dafuer ein paar Bilder mehr
func bereit(a:Vector3,b:Vector3,nah:=3.0)->bool:
	Navi.aktuell.um(a,100.0)
	for v in 70:
		var we:=Navi.aktuell.weg(a,b);if we.size()>0 and we[we.size()-1].distance_to(b)<nah:return true
		OS.delay_msec(12);await get_tree().physics_frame
	return false
func t_raeume()->void:
	var s:=Spiel.spieler;s.waffe_nehmen("faust")
	for x in [["cafe",12.0],["schiff",12.0],["bote",12.0],["fisch",12.0],["anker",19.0],["museum",12.0],["kontor",12.0],["wache",12.0],["kirche",12.0],["boot",12.0],["fischhalle",8.0],["halle7",12.0],["huette",12.0]]:
		Zeit.setze(x[1]);var m:=Spiel.marke(x[0]);s.versetze(m+Vector3.UP*.1,0.0);await w(1.0);var ra:Dictionary={};for q in Spiel.welt.daten.raeume:if q.n==x[0]:ra=q
		var ziel:=Vector3((ra.lo[0]+ra.hi[0])*.5,ra.lo[1]+.1,(ra.lo[2]+ra.hi[2])*.5);var da0:=await bereit(m,ziel,2.6);ziel=Navi.aktuell.punkt(ziel)
		var t0:=t;var da:=await hin(ziel,1.2,22.0);var r:Dictionary=Spiel.welt.raum_bei(s.global_position);var n:String=r.get("n","-");ok(da and n==x[0],"%s hinein in %.0f s, Raum '%s' %s, Wegenetz %s"%[x[0],t-t0,n,s.global_position.snapped(Vector3.ONE*.1),da0])
		t0=t;da=await hin(m,1.2,22.0);ok(da and Spiel.welt.raum_bei(s.global_position).is_empty(),"%s hinaus in %.0f s %s"%[x[0],t-t0,s.global_position.snapped(Vector3.ONE*.1)])
func t_laeden()->void:
	var s:=Spiel.spieler;Zeit.setze(12.0);s.versetze(Spiel.marke("cafe")+Vector3.UP*.1,0.0);await w(1.0);await hin(Spiel.ort("cafe","kunde"),.5);await w(.6);ok(not s.naechstes.is_empty(),"Am Tresen: %s"%str(s.naechstes.get("text","-")));var g:=s.geld;var k:=s.kaffee;tipp("aktion");await w(.8);ok(not Spiel.hud.wahl_.is_empty(),"Auswahl offen: %s"%str(Spiel.hud.wahl_.get("t","-")));tipp("weiter");await w(1.0);ok(s.geld==g-4 and s.kaffee==k+1,"Kaffee gekauft: %d -> %d Taler, %d Kaffee"%[g,s.geld,s.kaffee]);s.leben=40.0;tipp("kaffee");await w(2.5);ok(s.leben>45.0 and s.kaffee==k,"Kaffee heilt: Leben %.0f"%s.leben)
	var mu:=s.munition;s.versetze(Spiel.marke("schiff")+Vector3.UP*.1,0.0);await w(1.0);await hin(Spiel.ort("schiff","kunde"),.5);await w(.5);tipp("aktion");await w(.8);var o:Dictionary=Spiel.hud.wahl_;ok(not o.is_empty(),"Quast: %s"%str(o.get("l",[])));tipp("weiter");await w(.8);ok(Spiel.menue.offen and Spiel.menue.seite=="laden_schiff","Laden offen: %s"%str(Spiel.menue.liste.map(func(e):return e.t)));s.gib("pistole");s.geld=500;Spiel.menue._seite("laden_schiff");for i in Spiel.menue.liste.size():if String(Spiel.menue.liste[i].t).ends_with("Patronen"):Spiel.menue.wahl=i
	Spiel.menue._ok();ok(s.munition>=mu+12,"Munition %d -> %d"%[mu,s.munition]);Spiel.menue.zu();await w(.3)
	s.versetze(Spiel.marke("bote")+Vector3.UP*.1,0.0);await w(1.0);await hin(Spiel.ort("bote","theke")+Vector3(1.6,0,0),1.2,12.0);await w(.5);tipp("aktion");await w(.8);tipp("weiter");await w(.6);ok(not Spiel.geheim.laeufer.is_empty(),"Botengang laeuft: %s"%str(Spiel.geheim.laeufer));
	if not Spiel.geheim.laeufer.is_empty():
		g=s.geld;var z:float=Spiel.geheim.laeufer.zeit;var t0:=t;var da:=await hin(Spiel.geheim.laeufer.ort,1.5,z);await w(.5);ok(s.geld>g,"Botengang in %.0f von %.0f s, Lohn %d (angekommen %s)"%[t-t0,z,s.geld-g,da])
func t_bahn()->void:
	var s:=Spiel.spieler;var b:=Spiel.verkehr.bahn
	for i in 5:
		var q:=Verkehr.punkt(b.p,b.stopps[i]);var r:=(Verkehr.punkt(b.p,b.stopps[i]+1.0)-q).normalized();var o:=q+r.cross(Vector3.UP)*4.6;s.versetze(Spiel.boden(o.x,o.z)+Vector3.UP*.1,0.0);await w(1.0);var tx:=str(s.naechstes.get("text","-"));var g:=s.geld;tipp("aktion");await w(.8);var offen:=not Spiel.hud.wahl_.is_empty();tipp("weiter");await w(3.0);ok(offen and s.geld==g-2 and s.global_position.distance_to(o)>40.0 and s.z==Spieler.Z.FREI,"Halt %d (%s): Fahrt nach %s, y ueber Boden %.2f"%[i,tx,s.global_position.snapped(Vector3.ONE),s.global_position.y-Spiel.welt.boden_y(s.global_position.x,s.global_position.z)])
func t_speichern()->void:
	var s:=Spiel.spieler;s.geld=123;s.kaffee=3;s.munition=17;s.magazin=5;Spiel.stand.flaschen=[2,5];Zeit.setze(20.5,.6,.7,.3);var p:=Spiel.boden(4.0,60.0);s.versetze(p+Vector3.UP*.1,1.0);await w(.6);Spiel.speichern();var pp:=s.global_position;s.geld=0;s.kaffee=0;s.munition=0;Zeit.setze(8.0);s.versetze(Spiel.boden(100,80),0.0);await w(.3);Spiel.neuer_stand();ok(Spiel.laden_stand(),"Datei gelesen");Spiel.anwenden_stand();await w(.6);ok(s.geld==123 and s.kaffee==3 and s.munition==17 and s.magazin==5,"Geld %d Kaffee %d Munition %d/%d"%[s.geld,s.kaffee,s.munition,s.magazin]);ok(absf(Zeit.stunde-20.5)<.1 and s.global_position.distance_to(pp)<.6,"Uhr %s, Ort %.2f m daneben"%[Zeit.uhr(),s.global_position.distance_to(pp)]);ok(Spiel.stand.flaschen.size()==2 and int(Spiel.stand.auftrag)==8 and s.hat_waffe("pistole"),"Flaschen %s, Auftrag %d, Besitz %s"%[Spiel.stand.flaschen,int(Spiel.stand.auftrag),s.besitz])
func t_fahndung()->void:
	var s:=Spiel.spieler;Spiel.fahndung_aus=false;Zeit.setze(12.0);s.versetze(Spiel.boden(20,-10)+Vector3.UP*.1,0.0);await w(1.5);s.waffe_nehmen("pistole");druck("zielen");await w(.5);tipp("schiessen");await w(.5);tipp("schiessen");await w(6.0);alle_los();ok(Spiel.fahndung>=1,"Schuesse auf dem Markt: Fahndung %d"%Spiel.fahndung);var z:=0.0;var autos:=0;var wach:=0;var sch:=s.leben
	while z<50.0:
		await w(1.0);z+=1.0;var nah:=0;for x in Spiel.streifen:if is_instance_valid(x) and x.auto.global_position.distance_to(s.global_position)<35.0:nah+=1
		autos=maxi(autos,nah);nah=0;for g in Spiel.wachen:if is_instance_valid(g) and g.global_position.distance_to(s.global_position)<30.0:nah+=1
		wach=maxi(wach,nah);if not Spiel.laeuft:break
	ok(autos>0 or wach>0,"Nach %.0f s: %d Streifenwagen, %d Wachen nah, Leben %.0f -> %.0f, Stufe %d"%[z,autos,wach,sch,s.leben,Spiel.fahndung]);await w(8.0);ok(Spiel.laeuft and s.global_position.y>-1.0,"Danach: laeuft %s, Ort %s, Fahndung %d, Geld %d, Zustand %s"%[Spiel.laeuft,s.global_position.snapped(Vector3.ONE),Spiel.fahndung,s.geld,Spieler.Z.keys()[s.z]])
	Spiel.fahndung_leeren();Spiel.fahndung_setzen(2);s.versetze(Spiel.boden(-243,-60)+Vector3.UP*.1,0.0);z=0.0
	while Spiel.fahndung>0 and z<150.0:await w(1.0);z+=1.0
	ok(Spiel.fahndung==0,"Weit weg versteckt: Fahndung nach %.0f s beendet"%z)
## Stellt an jedem Parkplatz ein Auto ab (mit dem Abstand, den auch das Spiel einhaelt): Steht es gerade und frei?
func t_parken()->void:
	var s:=Spiel.spieler;Spiel.fahndung_aus=true;Spiel.verkehr.aus=true;var L:Array=Spiel.welt.daten.parken;var rest:=range(L.size());var schlecht:=0;var gut:=0;var sp:=s.get_world_3d().direct_space_state
	while not rest.is_empty():
		var o0:=Vector3(L[rest[0]][0],L[rest[0]][1],L[rest[0]][2]);var teil:=[];var orte:=[]
		for i:int in rest:
			var p:=Vector3(L[i][0],L[i][1],L[i][2])
			if p.distance_to(o0)<70.0 and orte.all(func(q):return q.distance_to(p)>=5.6):teil.append(i);orte.append(p)
		rest=rest.filter(func(i):return not i in teil)
		Spiel.verkehr.neu_ordnen();s.versetze(Vector3(o0.x,o0.y+60.0,o0.z),0.0);s.z=Spieler.Z.FEST;s.set_physics_process(false);await w(.35);var a:={}   # hoch oben, damit niemand im Weg steht
		for i:int in teil:
			var f:=Verkehr.parkauto(i,L[i]);Spiel.verkehr.add_child(f);f.reset_physics_interpolation();a[i]=f
			var sq:=PhysicsShapeQueryParameters3D.new();var bx:=BoxShape3D.new();bx.size=Vector3(float(f.d.W)*2.0-.1,1.0,float(f.d.L)-.1);sq.shape=bx;sq.transform=f.global_transform.translated_local(Vector3(0,.95,0));sq.collision_mask=1;f.set_meta("eng",not sp.intersect_shape(sq,1).is_empty());f.befreien()
		await w(1.2)
		for i:int in a:
			var f:Fahrzeug=a[i];var p:=Vector3(L[i][0],L[i][1],L[i][2]);var weg:=Vector2(f.global_position.x-p.x,f.global_position.z-p.z).length();var h:=f.global_position.y-Spiel.welt.boden_y(f.global_position.x,f.global_position.z)
			if f.global_basis.y.y<.965 or weg>.35 or absf(h)>.35 or f.get_meta("eng"):schlecht+=1;print("   Platz %d %s bei %s: aufrecht %.2f, verrutscht %.2f m, ueber Boden %.2f, eng %s"%[i,f.art,p.snapped(Vector3.ONE*.1),f.global_basis.y.y,weg,h,f.get_meta("eng")])
			else:gut+=1
			f.queue_free()
		await w(.05)
	Spiel.verkehr.aus=false;s.set_physics_process(true);s.z=Spieler.Z.FREI;s.versetze(Spiel.boden(20,-10)+Vector3.UP*.1,0.0);await w(.5);ok(schlecht==0,"Parkplaetze: %d gut, %d schlecht"%[gut,schlecht])
## Ein Knopfdruck darf nicht zugleich aussteigen und wieder einsteigen, egal wann die Umgebung zuletzt abgesucht wurde
func t_aussteigen()->void:
	var s:=Spiel.spieler;Spiel.fahndung_aus=true;s.versetze(Spiel.boden(240,-20)+Vector3.UP*.1,0.0);await w(1.2);var best:Fahrzeug=null;var bd:=60.0
	for a in Spiel.verkehr.autos:if is_instance_valid(a) and a.has_meta("park") and a.global_position.distance_to(s.global_position)<bd:bd=a.global_position.distance_to(s.global_position);best=a
	if best==null:ok(false,"kein Auto zum Pruefen gefunden");return
	var raus:=0;var rein:=0
	for k in 14:
		if s.z!=Spieler.Z.AUTO:s.einsteigen(best)
		await w(.4);s._interakt_t=float(k)*.008-.004;tipp("aktion");await w(1.2);raus+=int(s.z==Spieler.Z.FREI);await w(.3)
		if s.z==Spieler.Z.FREI:var an:=str(s.naechstes.get("text","nichts"));tipp("aktion");await w(2.4);rein+=int(s.z==Spieler.Z.AUTO);if s.z!=Spieler.Z.AUTO:print("      nicht eingestiegen: ",an," Zustand ",Spieler.Z.keys()[s.z]," Gespraech ",Spiel.in_gespraech," Fahndung ",Spiel.fahndung)
	ok(raus==14,"Aussteigen klappt in %d von 14 Faellen"%raus);ok(rein==14,"danach wieder einsteigen in %d von 14 Faellen"%rein)
## Ein Passant direkt vor der Stossstange darf das Auto nicht aufhalten
func t_wegda()->void:
	var s:=Spiel.spieler;Spiel.fahndung_aus=true;s.versetze(Spiel.boden(240,-20)+Vector3.UP*.1,0.0);await w(1.2);var best:Fahrzeug=null;var bd:=60.0
	for a in Spiel.verkehr.autos:if is_instance_valid(a) and a.has_meta("park") and a.global_position.distance_to(s.global_position)<bd and get_viewport().get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a.global_position+Vector3.UP*.8,a.global_position+Vector3.UP*.8-a.global_basis.z*26.0,5,[a.get_rid()])).is_empty():bd=a.global_position.distance_to(s.global_position);best=a
	s.einsteigen(best);await w(.5);var gut:=0;var heil:=0
	for k in 3:
		var vor:=-best.global_basis.z;var o:Vector3=best.global_position+vor*(float(best.d.L)*.5+.45)+best.global_basis.x*(float(k)*.35-.35);var l:=Passant.neu("Male_Adult_02");Spiel.leute.add_child(l);l.setze(Vector3(o.x,Spiel.welt.boden_y(o.x,o.z),o.z),0.0);l.steh("stehen1");Spiel.leute.leute.append(l);await w(.2)
		var p0:=best.global_position;druck("gas");await w(1.6);druck("gas",false);gut+=int(best.global_position.distance_to(p0)>3.0);heil+=int(not l.ko);print("     %s bei %s: %.1f m weit, Tempo %.1f, Passant %.1f m weg"%[best.art,p0.snapped(Vector3.ONE*.1),best.global_position.distance_to(p0),best.linear_velocity.length(),best.global_position.distance_to(l.global_position)]);druck("handbremse");await w(1.2);druck("handbremse",false);l.queue_free()
	alle_los();ok(gut==3 and heil==3,"Passant macht Platz: %d von 3 Mal frei gefahren, %d von 3 unverletzt"%[gut,heil])
func t_auto()->void:
	var s:=Spiel.spieler;Spiel.fahndung_aus=true;Spiel.fahndung_leeren();var n:=0
	for v in 40:
		var o:=Spiel.boden([240.0,120.0,-238.0,372.0,-345.0][v%5]+float(v/5)*7.0,[-20.0,-172.0,40.0,94.0,-98.0][v%5]);s.versetze(o+Vector3.UP*.1,0.0);await w(1.2);var best:Fahrzeug=null;var bd:=60.0
		for a in Spiel.verkehr.autos:if is_instance_valid(a) and a.has_meta("park") and a.global_position.distance_to(o)<bd:bd=a.global_position.distance_to(o);best=a
		if best==null:continue
		var se:=best.global_transform*Vector3(-float(best.d.W)-.7,0,.2);se.y=Spiel.welt.boden_y(se.x,se.z);s.versetze(se+Vector3.UP*.1,0.0);await w(.6);tipp("aktion");await w(1.4);if s.z!=Spieler.Z.AUTO:print("   nicht eingestiegen bei ",se.snapped(Vector3.ONE*.1)," ",s.naechstes.get("text","-"));continue
		var p0:=s.auto.global_position;var v1:=0.0;var fr:=-1.0
		if true:
			var qq:=PhysicsRayQueryParameters3D.create(p0+Vector3.UP*.7,p0+Vector3.UP*.7-s.auto.global_basis.z*20.0,5,[s.auto.get_rid()]);var tr:=s.get_world_3d().direct_space_state.intersect_ray(qq);fr=99.0 if tr.is_empty() else tr.position.distance_to(p0)-float(s.auto.d.L)*.5
		druck("gas");druck("links");await w(.9);druck("links",false);druck("rechts");await w(.8);druck("rechts",false);
		for i in 150:await get_tree().physics_frame;v1=maxf(v1,s.auto.linear_velocity.length())
		if v1<4.0 and fr>6.0:   # was steht im Weg?
			print("   Auto ",s.auto.name," bei ",s.auto.global_position.snapped(Vector3.ONE*.1)," aufrecht %.2f Bodenhoehe %.2f"%[s.auto.global_basis.y.y,Spiel.welt.boden_y(s.auto.global_position.x,s.auto.global_position.z)])
			var sq:=PhysicsShapeQueryParameters3D.new();var bx:=BoxShape3D.new();bx.size=Vector3(float(s.auto.d.W)*2.0+1.2,2.0,float(s.auto.d.L)+1.6);sq.shape=bx;sq.transform=s.auto.global_transform.translated_local(Vector3(0,1.1,0));sq.collision_mask=0xffff;sq.exclude=[s.auto.get_rid()]
			for h:Dictionary in s.get_world_3d().direct_space_state.intersect_shape(sq,12):var c:Node3D=h.collider;print("   im Weg: ",c.name," ",c.get_class()," Ebene ",c.collision_layer," bei ",(s.auto.to_local(c.global_position)).snapped(Vector3.ONE*.1)," ",c.get("art")," ",c.get_script().get_global_name() if c.get_script() else "")
		var weit:=s.auto.global_position.distance_to(p0);druck("gas",false);druck("bremse");await w(3.5);druck("bremse",false);var v2:=s.auto.linear_velocity.length();druck("handbremse");await w(1.5);alle_los();tipp("aktion");await w(1.0);ok((v1>4.0 or fr<6.0) and s.z==Spieler.Z.FREI,"%s (%.1f m Platz nach vorn): %.0f m gefahren, %.0f km/h, dann %.0f km/h, ausgestiegen: %s"%[best.art,fr,weit,v1*3.6,v2*3.6,Spieler.Z.keys()[s.z]]);n+=1;if n>=4:break
	ok(n>=4,"%d Autos gefahren"%n);Spiel.fahndung_aus=false
func t_orte()->void:
	var na:=Navi.aktuell;var s:=Spiel.spieler;var li:=[];for f in Geheimnisse.FLASCHEN:li.append([f[2],f[0],f[1],1.5])
	for f in Geheimnisse.AUSSICHT:if f[0]!="leuchtturm":li.append([f[1],f[2],f[3],f[4]])
	for f in Geheimnisse.SCHILDER:li.append([f[3],f[0],f[1],f[2]])
	for f in li:
		var p:=Spiel.boden(f[1],f[2]);if f[0]=="Flaschenpost 2" or str(f[0]).begins_with("Fernrohr") or f[0]=="Ende der Seebrücke":p.y=3.1
		elif f[0]=="Flaschenpost 11" or f[0]=="Molenkopf":p.y=2.62
		elif f[0]=="Frachter Aldebaran":p.y=2.12
		else:p.y=Spiel.geheim._hoehe(p)
		var k:=Spiel.netz.gehknoten(p);var a:=Spiel.netz.gehn[k];s.versetze(a+Vector3.UP*.2,0.0);na.um(p,100.0);na.um(a,100.0);await w(.3);await bereit(a,p,maxf(float(f[3]),1.6));var we:=na.weg(a,p);for v in 10:
			if we.size()>0 and Vector2(we[we.size()-1].x-p.x,we[we.size()-1].z-p.z).length()<float(f[3]):break
			await w(.4);we=na.weg(a,p)
		var e:=we[we.size()-1] if we.size()>0 else Vector3.INF;var d:=Vector2(e.x-p.x,e.z-p.z).length();var l:=0.0;for i in range(1,we.size()):l+=we[i].distance_to(we[i-1])
		ok(d<float(f[3]) and absf(e.y-p.y)<1.5,"%s: Weg %.0f m von %s, Rest %.1f m, Hoehe %.1f / %.1f"%[f[0],l,a.snapped(Vector3.ONE),d,e.y,p.y])
func ev(n:String)->void:
	for ja in [true,false]:var e:=InputEventAction.new();e.action=n;e.pressed=ja;Input.parse_input_event(e);await w(.06)
func t_menue()->void:
	await taste(KEY_ESCAPE);await w(.5);ok(Spiel.menue.offen and Spiel.menue.seite=="pause" and get_tree().paused,"Esc oeffnet Pause: '%s'"%Spiel.menue.seite);await taste(KEY_ESCAPE);await w(.5);ok(not Spiel.menue.offen and not get_tree().paused,"Esc schliesst Pause")
	await taste(KEY_M);await w(.5);ok(Spiel.menue.karte_an,"M oeffnet Karte");await taste(KEY_M);await w(.5);ok(not Spiel.menue.offen,"M schliesst Karte")
	var s:=Spiel.spieler;var y:=s.global_position.y;await knopf(JOY_BUTTON_START);await w(.5);ok(Spiel.menue.offen and Eingabe.controller,"+ oeffnet Pause (Controller erkannt: %s)"%Eingabe.controller)
	for n in 12:
		var z:Dictionary=Spiel.menue.liste[Spiel.menue.wahl];var nam:=str(z.get("t","?"));await knopf(JOY_BUTTON_B);await w(.4);var se:String=Spiel.menue.seite;print("   '",nam,"' -> Seite '",se,"' offen ",Spiel.menue.offen," Karte ",Spiel.menue.karte_an)
		if nam.begins_with("Hauptmen") or se=="haupt" or se=="neu_frage":break
		if not Spiel.menue.offen:await knopf(JOY_BUTTON_START);await w(.4)
		elif se!="pause" or Spiel.menue.karte_an:await knopf(JOY_BUTTON_A);await w(.4)
		for q in 4:if Spiel.menue.offen and Spiel.menue.seite!="pause":await knopf(JOY_BUTTON_A);await w(.3)
		if not Spiel.menue.offen:await knopf(JOY_BUTTON_START);await w(.4)
		for q in n+1:await knopf(JOY_BUTTON_DPAD_DOWN);await w(.05)
	for q in 5:if Spiel.menue.offen:await knopf(JOY_BUTTON_A);await w(.3)
	var hm:=0.0;for i in 40:await get_tree().physics_frame;hm=maxf(hm,s.global_position.y-y)
	ok(not Spiel.menue.offen and hm<.25,"Menue mit B geschlossen, Figur springt dabei nicht (%.2f m)"%hm)
func t_gespraech()->void:
	# Kaffee kaufen nur mit Controllerknoepfen; danach darf sich nichts von selbst wieder oeffnen
	var s:=Spiel.spieler;Zeit.setze(12.0);s.versetze(Spiel.marke("cafe")+Vector3.UP*.1,0.0);await w(1.0);await hin(Spiel.ort("cafe","kunde"),.5);await w(.6);await knopf(JOY_BUTTON_B);await w(.6);ok(not Spiel.hud.wahl_.is_empty(),"Knopf A (Switch) spricht Birte an");var y:=s.global_position.y;await knopf(JOY_BUTTON_A);await w(.8);ok(Spiel.hud.wahl_.is_empty() and not Spiel.in_gespraech and absf(s.global_position.y-y)<.1,"Knopf B beendet, kein Sprung")
	await w(.4);await knopf(JOY_BUTTON_B);await w(.6);var g:=s.geld;await knopf(JOY_BUTTON_B);await w(1.0);ok(Spiel.hud.wahl_.is_empty() and s.geld==g-4,"Kaffee gekauft, Gespraech bleibt zu (Geld %d -> %d)"%[g,s.geld])
	await taste(KEY_E);await w(.6);ok(not Spiel.hud.wahl_.is_empty() and not Eingabe.controller,"Taste E spricht an, Anzeige wechselt auf Tastatur");await taste(KEY_ESCAPE);await w(.8);ok(Spiel.hud.wahl_.is_empty() and not Spiel.menue.offen,"Esc beendet das Gespraech, ohne die Pause zu oeffnen")
func wp(s:float)->void:
	for i in int(s*60):await get_tree().physics_frame
func t_tag()->void:
	var s:=Spiel.spieler;Spiel.fahndung_aus=true
	for h in range(0,24,2):Zeit.setze(float(h),0.0,.4,1.0 if h%6==0 else 0.0);s.versetze(Spiel.boden([24.0,4.0,-60.0,-300.0][h%4],[-20.0,110.0,186.0,214.0][h%4])+Vector3.UP*.1,0.0);await w(4.0);print("   %02d Uhr: %d Leute, %d Autos, Lampen %.1f"%[h,Spiel.leute.leute.size(),Spiel.verkehr.autos.size(),Zeit.lampen])
	ok(true,"Tageslauf ohne Absturz");Spiel.fahndung_aus=false

func t_flaschen()->void:
	# wirklich hinlaufen und aufheben
	var s:=Spiel.spieler;Spiel.stand.flaschen=[];Spiel.geheim.aufbauen();await w(.2)
	for i in Geheimnisse.FLASCHEN.size():
		var f:Array=Geheimnisse.FLASCHEN[i];var p:=Vector3.INF;for x in Spiel.geheim.fl:if x[0]==i:p=x[1].global_position
		var k:=Spiel.netz.gehknoten(p);var a:=Spiel.netz.gehn[k];if i==1:a=Vector3(-331,3.1,300)
		s.versetze(a+Vector3.UP*.2,0.0);await w(1.5);var wn:=0
		while Navi.aktuell.punkt(p).distance_to(p)>4.0 and wn<12:wn+=1;await w(.5) # nach dem Versetzen laedt das Wegenetz erst nach
		var t0:=t;var da:=await hin(p,1.0,45.0);await w(.3);var tx:=str(s.naechstes.get("text","-"));var g:=s.geld;var wo:=s.global_position;await taste(KEY_E);await w(1.4);var auf:=not Spiel.hud.zettel_.is_empty();await taste(KEY_E);await w(1.2);ok(da and auf and s.geld==g+(265 if Spiel.stand.flaschen.size()==12 else 15),"%s: in %.0f s, Abstand %.1f m, '%s', Zettel %s, +%d Taler"%[f[2],t-t0,Vector2(wo.x-p.x,wo.z-p.z).length(),tx,auf,s.geld-g])
	ok(Spiel.stand.flaschen.size()==12,"%d von 12 gefunden, Geld %d"%[Spiel.stand.flaschen.size(),s.geld])

func t_klemmt()->void:
	# Auto gegen eine Hauswand setzen, festfahren, zuruecksetzen, weiterfahren
	var s:=Spiel.spieler;Spiel.fahndung_aus=true;s.versetze(Spiel.boden(-30.0,184.0)+Vector3.UP*.1,0.0);await w(1.0);var f:=Fahrzeug.neu("kombi",1);Spiel.verkehr.add_child(f);Spiel.verkehr.autos.append(f);f.global_transform=Transform3D(Basis(),Spiel.boden(-30.0,172.5)+Vector3.UP*.2);await w(.5);s.einsteigen(f);await w(.3);druck("gas");await w(4.5);var p0:=f.global_position;ok(f.linear_velocity.length()<.7 and s._klemmt>2.0,"Auto steckt an der Wand fest bei %s, Uhr %.1f s"%[p0.snapped(Vector3.ONE*.1),s._klemmt])
	tipp("laden");await w(.4);var p1:=f.global_position;var e:=Spiel.netz.naechste_spur(p1);ok(p1.distance_to(p0)>.8,"Zurueckgesetzt nach %s"%p1.snapped(Vector3.ONE*.1));await w(3.0);ok(f.global_position.distance_to(p1)>8.0,"Faehrt weiter: %.0f m, %.0f km/h"%[f.global_position.distance_to(p1),f.tacho()]);alle_los();s.aussteigen(true)
## Alle festen Strassenszenen einmal aufsuchen
func t_szenen()->void:
	var s:=Spiel.spieler;Spiel.auftraege.rest.clear();var z:=Spiel.szenen
	for i in z.alle.size():
		var q:Dictionary=z.alle[i];var h:float=(q.von+q.bis)*.5;Zeit.setze(fposmod(h,24.0),0.0,.2,0.0);q.w=1.0;var o:Vector3=q.p+Vector3(3.0,0,-3.0);if q.n in ["angler","paar"]:o=q.p+Vector3(1.2,0,-2.5)
		s.versetze(Vector3(o.x,maxf(o.y,Spiel.welt.boden_y(o.x,o.z))+.1,o.z),0.0);await w(2.5);var n:int=q.leute.size();var da:bool=q.da;var schl:bool=q.schluss;var im:=0;var hoch:=0
		for a in q.leute:
			if not is_instance_valid(a):continue
			var ar:=Spiel.welt.bodenart(a.global_position.x,a.global_position.z);if ar in [7,9] and a.fest_y<-900.0:im+=1
			for m in q.leute:if m!=a and is_instance_valid(m) and m.global_position.distance_to(a.global_position)<.42:hoch+=1
		await w(4.0);ok(da and n>0 and im==0 and hoch==0 and not schl,"Szene %d %s: %d Leute, im Wasser/Haus %d, zu eng %d, Musik %s"%[i,q.n,n,im,hoch,q.dinge.any(func(x):return is_instance_valid(x) and x is AudioStreamPlayer3D and x.playing)])
## Fahrrad: aufsteigen, fahren, absteigen, Sturz, Wasser
func t_rad()->void:
	var s:=Spiel.spieler;Spiel.leute.aus=true;Spiel.leute.alle_weg();Spiel.verkehr.aus=true;var p:=Spiel.boden(0,-172);s.versetze(p+Vector3.UP*.1,-PI*.5);var f:=Fahrrad.neu(1,Spiel.boden(1.0,-172),-PI*.5,false);await w(.6);tipp("aktion");await w(.5);ok(s.z==Spieler.Z.RAD,"Aufgestiegen")
	Spiel.kamera.gier=-PI*.5;druck("vor");await w(3.6);var v1:=s.rad_v;druck("rennen");await w(4.0);var v2:=s.rad_v;ok(v1>4.5 and v2>8.0,"Tempo %.1f, schnell %.1f, Ort %s"%[v1,v2,s.global_position.snapped(Vector3.ONE*.1)])
	Spiel.kamera.gier=PI*.5;var v3:=9.0;for i in 200:Spiel.kamera.gier=PI*.5;await get_tree().physics_frame;v3=minf(v3,s.rad_v)
	ok(absf(angle_difference(s.rotation.y,PI*.5))<.4,"Gewendet, langsamstes Tempo %.1f, z %.1f"%[v3,s.global_position.z]);alle_los();druck("springen");await w(1.6);alle_los();ok(s.rad_v<.3,"Gebremst %.1f"%s.rad_v);tipp("aktion");await w(.6);ok(s.z==Spieler.Z.FREI and not f.benutzt and f.visible and f.global_position.distance_to(s.global_position)<1.6,"Abgestiegen, Rad %.1f m daneben"%f.global_position.distance_to(s.global_position))
	var k:=kiste(s.global_position+Vector3(-14,0,0),Vector3(1,3,8));s.versetze(s.global_position,PI*.5);f.global_position=s.global_position+Vector3(-.8,0,0);f.rotation.y=PI*.5;await w(.5);tipp("aktion");await w(.4);Spiel.kamera.gier=PI*.5;druck("vor");druck("rennen");await w(4.0);alle_los();ok(s.z==Spieler.Z.FREI and f.modell.rotation.z>1.0,"Sturz an der Mauer: %s, Leben %d"%[Spieler.Z.keys()[s.z],int(s.leben)]);k.queue_free()
	s.versetze(Vector3(-60,2.4,188),PI);f.global_position=s.global_position+Vector3(0,0,.6);f.rotation.y=PI;await w(.8);tipp("aktion");await w(.4);Spiel.kamera.gier=PI;druck("vor");await w(4.0);alle_los();ok(s.z==Spieler.Z.SCHWIMMEN,"Mit dem Rad ins Wasser: %s"%Spieler.Z.keys()[s.z]);f.queue_free();await w(.2);s.versetze(p,0.0);Spiel.leute.aus=false;Spiel.verkehr.aus=false
	var gut_:=0;for x in Fahrrad.alle:if Spiel.welt.bodenart(x.global_position.x,x.global_position.z) in [7,9,1]:print("     schlecht: ",x.global_position," ",Spiel.welt.bodenart(x.global_position.x,x.global_position.z))
	for q in Fahrrad.STAENDER:if Spiel.welt.bodenart(q[0],q[1]) in [7,9]:print("     fehlt: ",q)
	for x in Fahrrad.alle:if Spiel.welt.bodenart(x.global_position.x,x.global_position.z) not in [7,9,1]:gut_+=1
	ok(gut_==Fahrrad.alle.size() and gut_>=11,"%d Stadtraeder, %d stehen gut"%[Fahrrad.alle.size(),gut_])
## Bodenart rund um einen Ort als kleine Karte (Hilfe zum Aufstellen)
func t_boden()->void:
	for q in OS.get_environment("ORTE").split("|"):
		var f:=q.split_floats(" ");print("     Mitte ",f," (waagrecht x, senkrecht z, je 2 m)")
		for j in range(-7,8):
			var z:="     z%6.0f "%(f[1]+j*2.0)
			for i in range(-12,13):z+="0FGMmHKwsXPWOB"[clampi(Spiel.welt.bodenart(f[0]+i*2.0,f[1]+j*2.0),0,13)]
			print(z)
	ok(true,"Karte")
## Fuesse stehen auf dem Boden: eben, halb auf dem Bordstein, am Hang
func t_fuesse()->void:
	var s:=Spiel.spieler;var k:=s.fig.koerper;Einstellungen.set_meta("keine_ereignisse",true);var tief:=0.0;var anz:=0;var ab:=0.0;var ruhe:=0.0
	s.versetze(Spiel.boden(2.0,60.0)+Vector3.UP*.1,0.0);await w(1.5)
	for i in 40:await get_tree().physics_frame;ruhe=maxf(ruhe,absf(k._fl)+absf(k._fr))
	ok(ruhe<.03,"Auf ebenem Boden bleibt die Haltung unveraendert (%.3f)"%ruhe)
	var orte:=[];var r:=get_viewport().get_world_3d().direct_space_state
	for zz in [40.0,-30.0,120.0]:   # Bordsteine quer zur Strasse suchen
		var alt:=INF
		for i in 200:
			var x:=-10.0+i*.1;var e:=r.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(x,Spiel.welt.boden_y(x,zz)+.6,zz),Vector3(x,Spiel.welt.boden_y(x,zz)-.6,zz),1));var y:float=e.position.y if not e.is_empty() else INF
			if absf(y-alt)>.05 and absf(y-alt)<.3:orte.append([x-.15,zz,PI*0.0])
			alt=y
	orte.append_array([[-28.0,-340.0,0.6],[-40.0,-350.0,2.2]]);print("      Stellen: ",orte.size())
	for q in orte.slice(0,9):
		for dx in [0.0,.06,.12,.18]:
			s.versetze(Spiel.boden(q[0]+dx,q[1])+Vector3.UP*.1,q[2]);await w(.9);var y:=s.fig.global_position.y
			for x in [["L",k._fl,k.fuss_l],["R",k._fr,k.fuss_r]]:
				var i:Array=k._arm_i["b"+x[0]];var fu:Vector3=s.fig.sk.global_transform*s.fig.sk.get_bone_global_pose(i[2]).origin;ab=maxf(ab,absf(float(x[1])-float(x[2])));tief=maxf(tief,absf(float(x[2])));anz+=1
				if not fu.is_finite():ok(false,"Fuss ungueltig")
			if absf(k.fuss_l-k.fuss_r)>.04:print("      %s: links %+.2f rechts %+.2f"%[s.global_position.snapped(Vector3.ONE*.01),k.fuss_l,k.fuss_r])
	ok(ab<.03 and tief>.03,"%d Fuesse, groesster Ausgleich %.2f m, Restfehler %.3f m"%[anz,tief,ab])
## Kapitel mittendrin abbrechen: Ruf, Entscheidungen und Geld wie vorher, Spielfigur und Bild frei
func t_abbruch()->void:
	var s:=Spiel.spieler;var af:=Spiel.auftraege;var h:=Spiel.hud;Einstellungen.set_meta("keine_ereignisse",true);af.rest.clear();Spiel.stand.folgen={"wert":{},"merk":{"pakt":true},"post":[]};s.geld=100
	for art in ["gespraech","sprung","hauptmenue"]:
		var q:=Spiel.neben.finde("h7");for x in q.nach:Spiel.neben.setze_stand(x,2)
		var o:=Spiel.neben.ort(q);s.versetze(o+Vector3(0,.1,-1.5),PI);var p:=Passant.neu(q.modell);Spiel.leute.add_child(p);Spiel.leute.leute.append(p);p.setze(o,0.0);af.starte_neben(q,p);await w(1.0)
		if art!="gespraech":
			for i in 40:
				if Spiel.in_gespraech:tipp("weiter")
				await w(.2)
				if not Spiel.in_gespraech and h.auftrag_text=="" and i>8:break
		Folgen.plus({"hafen":5});Folgen.merke("ende_hafen");s.geld=400
		if art=="hauptmenue":Spiel.speichern(false);af.abbruch();Spiel.laden_stand()
		else:af.neben_ende(false)
		await w(1.5);ok(not Folgen.hat("ende_hafen") and Folgen.wert("hafen")==0 and int(Spiel.stand.geld if art=="hauptmenue" else s.geld)==100,"%s: Ruf und Geld wie vorher"%art)
		ok(not Spiel.in_gespraech and not Eingabe.gesperrt and s.z==Spieler.Z.FREI and not af.aktiv and af._vorher.is_empty(),"%s: Spielfigur frei (%s)"%[art,Spieler.Z.keys()[s.z]]);s.geld=100
## Mit 14 m/s auf Fussgaenger zufahren: Die meisten springen zur Seite
func t_hechten()->void:
	Einstellungen.set_meta("keine_ereignisse",true);var s:=Spiel.spieler;var o:=Spiel.boden(0,60);s.versetze(o+Vector3(-6,.1,0),0.0);await w(.6);var weg:=0;var ko_:=0;var n:=14;var rollt:={}
	for i in n:
		Spiel.leute.alle_weg();Spiel.verkehr.neu_ordnen();for v in Spiel.verkehr.autos.duplicate():Spiel.verkehr.autos.erase(v);v.queue_free()
		var p:=Passant.neu(["Male_Adult_01","Female_Adult_02","Business_Male_03"][i%3]);Spiel.leute.add_child(p);Spiel.leute.leute.append(p);p.setze(Spiel.boden(randf_range(-.5,.5),60),randf()*TAU);p.steh("warten")
		if i%2==1:p.geh([p.global_position,Spiel.boden(0,30)],1.3)
		var a:=Fahrzeug.neu("kombi",1);Spiel.verkehr.add_child(a);a.global_transform=Transform3D(Basis(),Spiel.boden(0,84)+Vector3.UP*.4);a.reset_physics_interpolation();a.befreien();s.einsteigen(a);a.linear_velocity=Vector3(0,0,-14)
		for k in 150:
			await get_tree().physics_frame;a.steuern(.35,0.0,false);if p._hecht and "rolle" in p.fig.ap.current_animation:rollt[i]=true
		if p.ko:ko_+=1
		else:weg+=1
		s.aussteigen(true);a.queue_free();await w(.2)
	ok(weg>=n*.6,"%d von %d springen rechtzeitig, %d getroffen, Sprung sichtbar bei %d"%[weg,n,ko_,rollt.size()]);ok(rollt.size()>=weg-3,"Auch Gehende hechten sichtbar")
## Wie fluessig sind die Bewegungen? Je Aktion: groesster Haltungssprung in Grad je Bild (60/s) und Rutschen des Standfusses in cm je Schritt
func t_gang()->void:
	var s:=Spiel.spieler;var sk:=s.fig.sk;Einstellungen.set_meta("keine_ereignisse",true);Spiel.leute.aus=true;Spiel.leute.alle_weg();Eingabe.controller=false
	var kn:={};for n in ["L Thigh","R Thigh","L Calf","R Calf","L UpperArm","R UpperArm","L Forearm","R Forearm","Spine1","Spine2","Head","Pelvis"]:kn[n]=sk.find_bone("Bip01 "+n)
	var fertig:={};var le:=sk.find_bone("Bip01 L Toe0");var rz:=sk.find_bone("Bip01 R Toe0")
	s.fig.koerper.modification_processed.connect(func()->void:   # erst hier ist die Haltung wirklich fertig
		for n in kn:fertig[n]=(sk.global_basis*sk.get_bone_global_pose(kn[n]).basis).get_rotation_quaternion()
		fertig["lz"]=sk.global_transform*sk.get_bone_global_pose(le).origin;fertig["rz"]=sk.global_transform*sk.get_bone_global_pose(rz).origin)
	var alt:={};var fa:=[Vector3.INF,Vector3.INF];var messen:=func(name_:String,akt:Callable,dauer:float)->void:
		var mx:=0.0;var wo:="";var wann:=0.0;var rutsch:=0.0;var steht:=0;var mxl:=[];akt.call();alt.clear();fa=[Vector3.INF,Vector3.INF]
		for i in int(dauer*60):
			await get_tree().physics_frame;await get_tree().process_frame
			for n in kn:
				var q:Quaternion=fertig[n]
				if alt.has(n):var d:=rad_to_deg((alt[n] as Quaternion).angle_to(q));if d>mx:mx=d;wo=n;wann=i/60.0
				alt[n]=q
			var k:=s.fig.koerper;var fu:=[fertig.lz,fertig.rz]
			for q2 in 2:   # Zehen am Boden = Standfuss
				if (fa[q2] as Vector3).is_finite() and s.is_on_floor() and s.z==Spieler.Z.FREI and fu[q2].y-s.global_position.y<.055 and fa[q2].y-s.global_position.y<.055:var dd:Vector3=fu[q2]-fa[q2];dd.y=0;rutsch+=dd.length();steht+=1
			fa=fu
		mxl=[mx,wo,wann];print("     %-22s Sprung %5.1f Grad/Bild (%s bei %.2f s)   Standfuss rutscht %.1f cm/s"%[name_,mx,wo,wann,rutsch/maxf(1,steht)*6000.0])
	Spiel.kamera.gier=PI;s.versetze(Spiel.boden(-30,-20)+Vector3.UP*.1,PI);await w(1.0)
	await messen.call("Stehen",func():pass,3.0)
	await messen.call("Losgehen",func():Input.action_press("vor"),.6);await messen.call("Laufen 3,35",func():pass,2.0)
	await messen.call("Lossprinten",func():Input.action_press("rennen"),.7);await messen.call("Sprint",func():pass,1.2);await messen.call("Bremsen",func():Input.action_release("rennen");Input.action_release("vor"),.9)
	await messen.call("Umkehren",func():Spiel.kamera.gier=0.0;Input.action_press("vor"),.5);await messen.call("Kehre im Lauf",func():Spiel.kamera.gier=PI,.7)
	await messen.call("Sprung im Lauf",func():Input.action_press("springen"),1.5);Input.action_release("springen");Input.action_release("vor");await w(.6)
	await messen.call("Sprung im Stand",func():Input.action_press("springen"),1.5);Input.action_release("springen")
	await messen.call("Ducken",func():Input.action_press("ducken"),.6);await messen.call("Schleichen",func():Input.action_press("vor"),1.5);Input.action_release("vor");await messen.call("Aufstehen",func():Input.action_release("ducken"),.7);if s.geduckt>.5:tipp("ducken");await w(.8)
	Spiel.kamera.gier=0.0;await messen.call("Rolle",func():Input.action_press("rolle"),1.4);Input.action_release("rolle");await w(.4);await messen.call("Schlag",func():Input.action_press("schlagen"),.9);Input.action_release("schlagen");alle_los();ok(true,"gemessen")
## Wo liegt die naechste Fahrspur zu einem Ort? ORTE="x z|x z"
func t_spuren()->void:
	for q in OS.get_environment("ORTE").split("|"):
		var f:=q.split_floats(" ");var o:=Spiel.boden(f[0],f[1]);var e:=Spiel.netz.naechste_spur(o);var p:PackedVector3Array=Spiel.netz.spuren[e[0]].p;var n:=Verkehr.punkt(p,e[1]);print("     %s -> Spur %d bei %s, %.0f m entfernt, Bodenart %d"%[q,e[0],n.snapped(Vector3.ONE),n.distance_to(o),Spiel.welt.bodenart(f[0],f[1])])
	ok(true,"Spuren")
## Faehigkeiten, Talente, Waffen, Weste, Aussehen, Garage: Regeln, Menueseiten, Speichern
func t_koennen()->void:
	var s:=Spiel.spieler;var m:=Spiel.menue;Einstellungen.set_meta("keine_ereignisse",true);Spiel.auftraege.rest.clear();Spiel.fahndung_setzen(0);Zeit.setze(12.0);s.versetze(Spiel.boden(4.0,60.0)+Vector3.UP*.1,0.0);await w(1.0)
	for g in ["schlagholz","revolver","flinte","leuchtpistole","pistole"]:s.gib(g,24)
	Spiel.leute.aus=true;Spiel.leute.alle_weg();Spiel.fahndung_setzen(0)   # niemand soll in die Schussbahn laufen
	# Jede Waffe trifft einen Gegner
	for wa in ["schlagholz","brecheisen","pistole","revolver","flinte","leuchtpistole"]:
		s.gib(wa);var e:=Gegner.neu("Male_Adult_09","schlaeger",400.0);Spiel.welt.add_child(e);e.setze(s.global_position+Vector3(0,0,-3.0 if Mensch.WAFFEN[wa].has("magazin") else -1.4),PI);e.set_physics_process(false);s.waffe_nehmen(wa);await w(.3);var l0:=e.leben;s.versetze(s.global_position,0.0);Spiel.kamera.gier=0.0
		if Mensch.WAFFEN[wa].has("magazin"):
			var vor:=s.mag();var tr:=s.schuss(e.brust(),0.0,1|2|4|8)
			if tr.get("collider")!=e:print("      getroffen: ",tr.get("collider")," bei ",tr.get("position"))
			ok(s.mag()==vor-1 and e.leben<l0,"%s: Magazin %d -> %d, Schaden %d"%[wa,vor,s.mag(),int(l0-e.leben)]);s.mag_setze(0);ok(s.lade(),"%s laedt nach"%wa);await w(2.2);ok(s.mag()==s.mag_max(),"%s voll: %d"%[wa,s.mag()])
		else:s.schlage("hieb",Mensch.WAFFEN[wa].schaden,Mensch.WAFFEN[wa].weite,e);await w(.6);ok(e.leben<l0,"%s: Schaden %d"%[wa,int(l0-e.leben)])
		e.queue_free();await w(.3)
	s.teile={"pistole":["magazin","lauf"]};s.waffe_nehmen("pistole");ok(s.mag_max()==18 and is_equal_approx(s.waffen_schaden(),34.0*1.2),"Umbau wirkt: %d Schuss, %.0f Schaden"%[s.mag_max(),s.waffen_schaden()])
	s.waffe_nehmen("faust");s.leben=100.0;s.unverwundbar=0.0;Einstellungen.schwer=1;s.ruestung=50.0;s.schaden(40.0,null,"schuss",s.brust());ok(s.ruestung<50.0 and s.leben>80.0,"Weste faengt ab: Leben %.0f, Weste %.0f"%[s.leben,s.ruestung]);await w(.6)
	# Ueben, Talent lernen
	s.koennen.lies({});var st0:=s.koennen.stufe("kraft");for i in 12:s.uebe("kraft",6.0)
	ok(s.koennen.stufe("kraft")>st0,"Kraft Stufe %d nach 12 Treffern"%s.koennen.stufe("kraft"));m.seite_auf("rucksack");await w(.4);ok(m.offen and m.liste.any(func(e):return e.has("kachel")),"Inventar: %d Eintraege, %d Kacheln"%[m.liste.size(),m.liste.filter(func(e):return e.has("kachel")).size()])
	for r in [2,2,1,4,3]:m._nav(r)
	ok(m.wahl>=0 and m.wahl<m.liste.size(),"Kacheln bedienbar");m.auf("koennen");await w(.2);var i0:=-1;for i in m.liste.size():if m.liste[i].t=="Dickes Fell":i0=i
	m.wahl=i0;m._ok();ok(s.koennen.hat("zaeh") and s.leben_max==125.0,"Talent gelernt, Leben %d"%int(s.leben_max));m.zu();await w(.3)
	# Aussehen
	m.seite_auf("aussehen");await w(.2);var fi:=s.fig.modell;m.wahl=0;m._aendere(1);ok(s.fig.modell!=fi,"Figur gewechselt: %s"%s.fig.modell);m.wahl=1;m._aendere(3);m.wahl=2;m._aendere(8);ok(Spiel.stand.look.oben!="" and s.fig.netz.get_surface_override_material(0)!=null,"Kleiderfarben: %s"%str(Spiel.stand.look));m.zu();await w(.5);ok(not get_tree().paused and s.fig.visible,"Zurueck im Spiel")
	Spiel.fahndung_setzen(0)
	# Garage
	Spiel.stand.garage=[];s.geld=6000;m.seite_auf("werkstatt");m.auf("w_kauf");await w(.2);m.wahl=6;m._gewaehlt();ok(is_instance_valid(Spiel.garage.schau) and Spiel.garage.schau.art=="flitzer","Vorschau: %s"%(Spiel.garage.schau.art if is_instance_valid(Spiel.garage.schau) else "-"));m._ok();await w(.2);ok(Garage.liste().size()==1 and m.seite=="w_auto:0","Gekauft, Umbauseite offen");m.zurueck();await w(.1);ok(m.offen and m.seite=="werkstatt","Zurueck fuehrt in die Werkstatt: %s"%m.seite);m.auf("w_auto:0")
	m.wahl=0;m._ok();m._ok();ok(int(Garage.liste()[0].motor)==2,"Motor Stufe 2");m.zu();await w(.3);ok(Spiel.garage.rufe(0),"Wagen gerufen");await w(1.5);var f:Fahrzeug=Spiel.garage.wagen.get(0);ok(is_instance_valid(f) and f.v_max>50.0 and f.global_position.distance_to(s.global_position)<80.0,"Steht %d m entfernt, Hoechsttempo %d, aufrecht %.2f"%[int(f.global_position.distance_to(s.global_position)),int(f.v_max),f.global_basis.y.y])
	Spiel.verkehr.nimm(f);await w(2.4);ok(s.auto==f and Spiel.fahndung==0,"Einsteigen ohne Fahndung");Input.action_press("gas");var spitze:=0.0
	for i in 300:await get_tree().physics_frame;spitze=maxf(spitze,f.linear_velocity.length())
	Input.action_release("gas");ok(spitze>12.0,"Faehrt %.0f m/s bei %s, gas %.1f frei %s kraft %d Raeder %d gesperrt %s Zustand %s"%[spitze,f.global_position.snapped(Vector3.ONE*.1),f.gas,f.frei,int(f.kraft),f.boden_raeder,Eingabe.gesperrt,Spieler.Z.keys()[s.z]]);s.aussteigen(true);await w(.4)
	var hof:=Spiel.garage.hole(0);await w(1.5);ok(hof.global_basis.y.y>.95 and hof.linear_velocity.length()<.6,"Auf dem Hof bei %s"%hof.global_position.snapped(Vector3.ONE*.1))
	# Kauf mitten im Kapitel, dann Abbruch: Ware behalten heisst Geld weg
	Spiel.auftraege._vorher={"folgen":Spiel.stand.folgen.duplicate(true),"geld":s.geld};var g1:=s.geld;s.ruestung=0.0;m.seite_auf("laden_schiff");m.mehr._kaufe("weste",60);m.zu();Spiel.auftraege._zurueck();ok(s.geld<g1 and s.ruestung==50.0,"Einkauf im Kapitel bleibt bezahlt: %d -> %d"%[g1,s.geld])
	Spiel.speichern(false);Spiel.neuer_stand();Spiel.laden_stand();Spiel.anwenden_stand();ok(s.waffe=="faust" and s.koennen.hat("zaeh") and s.hat_waffe("flinte") and Garage.liste().size()==1 and int(Garage.liste()[0].motor)==2 and String(Spiel.stand.look.oben)!="" and s.hat_teil("pistole","lauf"),"Alles gespeichert und geladen");Spiel.leute.aus=false
## Laeden kaufen, ausbauen, Tageslohn, Ueberfall abwehren und verlieren, herrichten
func t_besitz()->void:
	var s:=Spiel.spieler;var b:=Spiel.besitz;var h:=Spiel.hud;Einstellungen.set_meta("keine_ereignisse",true);Spiel.auftraege.rest.clear();Spiel.stand.auftrag=3;Spiel.fahndung_setzen(0);Zeit.setze(12.0);Spiel.stand.folgen={"wert":{},"merk":{},"post":[]}
	for q in Besitz.LISTE:
		var o:=b.ort(q);var r:=get_viewport().get_world_3d().direct_space_state;var f:=PhysicsShapeQueryParameters3D.new();var k:=SphereShape3D.new();k.radius=.35;f.shape=k;f.transform.origin=o+Vector3.UP*.9;f.collision_mask=1;ok(r.intersect_shape(f).is_empty(),"%s: Tafel steht frei bei %s"%[q.name,o.snapped(Vector3.ONE*.1)])
		if not r.intersect_shape(f).is_empty():
			for i in 60:var x:=o+Vector3((i%10-5)*1.0,0,floorf(i/10.0)*1.0-1.0);x.y=Spiel.welt.boden_y(x.x,x.z);f.transform.origin=x+Vector3.UP*.9;if r.intersect_shape(f).is_empty():print("      frei: ",x.snapped(Vector3.ONE*.1))
	var q:Dictionary=Besitz.LISTE[0];var o:=b.ort(q);s.geld=1000;s.versetze(o+Vector3(-1.1,.1,0),-PI*.5);Spiel.kamera.gier=-PI*.5;await w(1.2);tipp("aktion");await w(.5);ok(not h.wahl_.is_empty(),"Angebot offen: "+str(h.wahl_.get("t","")));tipp("weiter");await w(.6)
	ok(Besitz.meins("fisch") and s.geld==1000-int(q.preis),"Gekauft, Geld %d, bringt %d"%[s.geld,Besitz.tageslohn()]);tipp("aktion");await w(.5);tipp("weiter");await w(.6);ok(Besitz.tageslohn()==27,"Ausgebaut: %d am Tag"%Besitz.tageslohn())
	Spiel.folgen._tag=Zeit.tag;var g:=s.geld;Zeit.tag+=1;await w(1.5);ok(s.geld==g+27,"Tageseinnahmen %d"%(s.geld-g))
	b.starte_aerger();await w(1.5);ok(b.trupp.size()==3 and not b.marken().is_empty(),"Ueberfall: %d Schlaeger"%b.trupp.size());await w(1.0);var kampf:=0;for e in b.trupp:if e.a==Gegner.A.KAMPF:kampf+=1
	ok(kampf>0,"%d greifen an"%kampf);g=s.geld
	for e in b.trupp:e.schaden(200.0,s,"schlag",e.brust())
	await w(1.5);ok(b.ueberfall.is_empty() and s.geld>g,"Verteidigt, %d Taler"%(s.geld-g));b.starte_aerger();s.versetze(Spiel.boden(4.0,20.0)+Vector3.UP*.1,0.0);b._rest=1.0;await w(2.0)
	ok(Besitz.tageslohn()==0,"Nicht gekommen: verwuestet, kein Ertrag");b.leeren();s.versetze(o+Vector3(-1.1,.1,0),-PI*.5);await w(1.2);tipp("aktion");await w(.5);tipp("weiter");await w(.6);ok(Besitz.tageslohn()==27,"Hergerichtet");Spiel.speichern(false);Spiel.neuer_stand();Spiel.laden_stand();ok(Besitz.tageslohn()==27 and Folgen.wert("hafen")>0,"Besitz und Ruf gespeichert und geladen")
## Jedes Zufallsereignis einmal starten und laufen lassen
func t_ereignisse()->void:
	var e:=Spiel.ereignisse;var s:=Spiel.spieler;Spiel.auftraege.rest.clear();Einstellungen.set_meta("bot",true)
	var namen:=[];for n in e.ALLE:if not n in namen:namen.append(n)
	var teil:=OS.get_environment("EREIGNISSE");if teil!="":namen=Array(teil.split(","))
	Folgen._d().wert["hafen"]=3;Folgen._d().wert["wache"]=-4   # Begegnung und Kontrolle gibt es nur, wenn die Stadt eine Meinung hat
	for n in namen:
		Zeit.setze(22.5 if n=="ueber_bord" and false else 14.0,0.0,.3,0.0);var da:=false
		for o in [Vector2(0,60),Vector2(-20,-150),Vector2(20,180),Vector2(-20,-40),Vector2(60,186)]:
			s.versetze(Spiel.boden(o.x,o.y)+Vector3.UP*.1,0.0);await w(1.0);e.starte(n);await w(1.0);da=e.akt==n
			if da:break
		var dauer:=0.0;var max_:=0;var texte:={}
		while e.akt==n and dauer<14.0:
			await w(.5);dauer+=.5;max_=maxi(max_,e.punkte.size());for z in e.ziel:texte[str(z.get("text",""))]=1
		ok(da,"Ereignis %s: begonnen %s, lief %.0f s, Punkte %d, Marken %s"%[n,da,dauer,max_,texte.keys()]);if e.akt!="":e.ende(false)
		await w(.6)
## Ereignisse bis zum Ende spielen: zum Ziel springen, Knopf druecken, bei Fragen die erste Antwort nehmen
func t_ereignisse_ganz()->void:
	var e:=Spiel.ereignisse;var s:=Spiel.spieler;Spiel.auftraege.rest.clear();Einstellungen.set_meta("bot",true)
	for n:String in (OS.get_environment("EREIGNISSE").split(",") if OS.get_environment("EREIGNISSE")!="" else PackedStringArray(["taschendieb","panne","tourist","streit","ueber_bord","boerse","hund","notarzt","jagd","wettlauf","schutzgeld","begegnung","kontrolle"])):
		Spiel.stand.folgen={"wert":{"hafen":3,"wache":-3},"merk":{"siggi_frei":true},"post":[]}
		for m in OS.get_environment("WERT").split(",",false):Spiel.stand.folgen.wert[m.get_slice(":",0)]=int(m.get_slice(":",1));Spiel.stand.folgen.merk.clear()
		Zeit.setze(14.0,0.0,.3,0.0);var da:=false;var g0:=s.geld;var h0:=int(Spiel.stand.get("ansehen",0));Spiel.fahndung_setzen(0)
		for o in [Vector2(0,60),Vector2(-20,-150),Vector2(20,180),Vector2(-20,-40),Vector2(60,186)]:
			s.versetze(Spiel.boden(o.x,o.y)+Vector3.UP*.1,0.0);await w(1.0);e.starte(n);await w(1.0);da=e.akt==n
			if da:break
		var dauer:=0.0;var letzter:=""
		while e.akt==n and dauer<75.0:
			await w(.25);dauer+=.25
			if Spiel.in_gespraech:tipp("weiter");continue
			if n=="ueber_bord" and s.z==Spieler.Z.SCHWIMMEN and e.ziel.is_empty() and dauer>6.0:s.versetze(Spiel.boden(0,186)+Vector3.UP*.1,0.0);continue
			if s.z==Spieler.Z.FEST or e.ziel.is_empty():continue
			var z:Dictionary=e.ziel[0];letzter=str(z.get("text",""));var q:Vector3=z.node.global_position if z.has("node") and is_instance_valid(z.node) else z.get("ort",Vector3.INF)
			if q==Vector3.INF:continue
			if z.get("node") is Fahrzeug:q=z.node.global_transform*Vector3(0,0,float(z.node.d.L)*.5+.4)
			if z.get("node") is Gegner:
				for y in e.ziel:if is_instance_valid(y.node) and not y.node.ko:y.node.schaden(40.0,s,"schlag",y.node.brust())
				continue
			if q.distance_to(s.global_position)>1.5 and fmod(dauer,1.0)<.3:
				var r:=(s.global_position-q)*Vector3(1,0,1);r=r.normalized()*1.1 if r.length()>.1 else Vector3(1.1,0,0);s.versetze(Vector3(q.x+r.x,maxf(q.y,Spiel.welt.boden_y(q.x+r.x,q.z+r.z))+.05,q.z+r.z),atan2(r.x,r.z));Spiel.kamera.gier=atan2(r.x,r.z)
			elif fmod(dauer,.5)<.3:tipp("aktion")
		ok(da and e.akt=="" and dauer<75.0,"Ereignis %s: %.0f s, Geld %+d, Ansehen %+d, zuletzt „%s“, Zustand %s"%[n,dauer,s.geld-g0,int(Spiel.stand.get("ansehen",0))-h0,letzter,Spieler.Z.keys()[s.z]]);if e.akt!="":e.ende(false)
		await w(.6)
## Freie Standplaetze: naechster begehbarer Punkt und Bodenart zu einer Liste von Orten
func t_plaetze()->void:
	for q in OS.get_environment("ORTE").split("|"):
		var f:=q.split_floats(" ");var o:=Spiel.boden(f[0],f[1]);var p:=Navi.aktuell.punkt(o);var fr:=0.0
		for r in [.4,.8,1.2,1.8,2.6]:
			var gut_:=true
			for i in 8:var x:Vector3=o+Vector3(cos(i*PI/4),0,sin(i*PI/4))*float(r);var y:=Navi.aktuell.punkt(x);if Vector2(x.x-y.x,x.z-y.z).length()>.12:gut_=false
			if gut_:fr=r
			else:break
		print("     %-14s Boden %d Hoehe %.2f frei %.1f m, begehbar bei (%.1f, %.1f)"%[q,Spiel.welt.bodenart(f[0],f[1]),o.y,fr,p.x,p.z])
	ok(true,"Plaetze")
## Stehen alle Auftraggeber richtig?
func t_geber()->void:
	var s:=Spiel.spieler;Spiel.auftraege.rest.clear();Einstellungen.set_meta("keine_ereignisse",true);Spiel.stand.auftrag=3
	for q in Neben.alle():
		var h:=fposmod((float(q.von)+float(q.bis))*.5,24.0);Zeit.setze(h,0.0,.2,0.0);Spiel.stand.auftrag=maxi(3,int(q.get("ab",3)));Spiel.stand.folgen={"wert":{},"merk":{},"post":[]};Spiel.stand.neben={};for m in q.get("wenn",[]):Folgen.merke(m)
		for x in q.get("nach",[])+(q.get("nach_eins",[]) as Array).slice(0,1):Spiel.neben.setze_stand(x,2)
		Spiel.auftraege.start_weg();var o:=Spiel.neben.ort(q);var d:=float(q.ort[2]);var v:=Vector3(-sin(d),0,-cos(d));var p:=o+v*5.0;s.versetze(Vector3(p.x,Spiel.fauna._hoehe(p.x,p.z)+.1,p.z),d+PI);await w(2.2)
		var a:Passant=Spiel.neben.figur.get(q.id);var ar:=Spiel.welt.bodenart(o.x,o.z);var eng:=0
		if a:for x in Spiel.leute.leute:if x!=a and is_instance_valid(x) and x.global_position.distance_to(a.global_position)<.6:eng+=1
		var frei_:=get_viewport().get_world_3d().direct_space_state.intersect_shape(_kapsel(o+Vector3.UP*.95)).size()
		if eng>0:for x in Spiel.leute.leute:if x!=a and is_instance_valid(x) and x.global_position.distance_to(a.global_position)<.6:print("      eng: ",x.name_anzeige," ",x.modell if "modell" in x else x.fig.modell," ",x.rolle," ",x.t)
		ok(a!=null and absf(a.global_position.y-o.y)<.2 and frei_==0 and eng==0 and (ar!=7 or q.has("fest")) and ar not in [1,9],"%-15s %s bei %s, Boden %d, Hindernisse %d, Hoehe %.2f, Weg davor %s"%[q.id,"steht" if a else "FEHLT",o.snapped(Vector3.ONE*.1),ar,frei_,a.global_position.y-o.y if a else 0.0,s.global_position.distance_to(p)<1.2])
	Spiel.stand.auftrag=8
func _kapsel(o:Vector3)->PhysicsShapeQueryParameters3D:
	var k:=PhysicsShapeQueryParameters3D.new();var c:=CapsuleShape3D.new();c.radius=.24;c.height=1.5;k.shape=c;k.transform=Transform3D(Basis(),o);k.collision_mask=1;return k
## Nebenauftraege ganz durchspielen (NEBEN="id,id"): Wege werden abgekuerzt, alles andere laeuft ueber echte Eingaben
func t_neben()->void:
	var s:=Spiel.spieler;Einstellungen.set_meta("keine_ereignisse",true);Spiel.auftraege.rest.clear();var af:=Spiel.auftraege;var h:=Spiel.hud
	for id:String in (OS.get_environment("NEBEN").split(",") if OS.get_environment("NEBEN")!="" else PackedStringArray(Nebenakte.LISTE.map(func(x:Dictionary)->String:return x.id))):
		var q:=Spiel.neben.finde(id);Spiel.stand.auftrag=int(q.get("bis_auftrag",8));for m in q.get("wenn",[]):Folgen.merke(m)
		for m in OS.get_environment("MERKE").split(",",false):Folgen.merke(m)
		for x in q.get("nach",[])+(q.get("nach_eins",[]) as Array).slice(0,1):Spiel.neben.setze_stand(x,2)
		if id=="licht" and OS.get_environment("DUNKEL")!="":Spiel.stand.auftrag=3
		s.geld=100;s.leben=100.0;Zeit.setze(fposmod(maxf(float(q.von)+1.0,minf(12.0,float(q.bis)-2.0)),24.0),0.0,.2,0.0);Spiel.fahndung_setzen(0);var o:=Spiel.neben.ort(q);var d:=float(q.ort[2]);var v:=Vector3(-sin(d),0,-cos(d));var p:=o+v*1.5;s.versetze(Vector3(p.x,Spiel.fauna._hoehe(p.x,p.z)+.1,p.z),d+PI);Spiel.kamera.gier=d+PI;await w(2.4)
		for wart in 60:   # laeuft die Figur erst herbei?
			if q.get("haupt",false) and Spiel.neben.figur.has(id) and is_instance_valid(Spiel.neben.figur[id]) and Spiel.neben.figur[id].global_position.distance_to(o)>1.0:await w(.5)
		tipp("aktion");await w(.4)
		var lief:=af.aktiv;var t0:=0.0;var weg:=PackedVector3Array();var schritte:={};var wn:=0;var n:=0;var st:=0.0;var probe:=0.0;var bild:=""
		while af.aktiv and t0<float(OS.get_environment("LANG") if OS.get_environment("LANG").is_valid_float() else "400"):
			await get_tree().physics_frame;t0+=1.0/60.0;n+=1;s.leben=maxf(s.leben,60.0)
			if h.auftrag_text!=bild:bild=h.auftrag_text;schritte[bild]=int(t0)
			if Spiel.in_gespraech:
				alle_los();if not h.wahl_.is_empty() and OS.get_environment("WAHL")!="":if not h.wahl_.has("nr"):h.wahl_["nr"]=wn;wn+=1
				if not h.wahl_.is_empty() and OS.get_environment("WAHL")!="":var wl2:=OS.get_environment("WAHL").split(",");h.wahl_.i=mini(int(wl2[mini(int(h.wahl_.nr),wl2.size()-1)]),(h.wahl_.l as Array).size()-1)
				if n%12==0:tipp("weiter")
				continue
			if id=="angeln" and s.z==Spieler.Z.FEST:
				var zieht:=false;for x in h.hinw:if "zieht" in str(x):zieht=true
				if (h.fortschritt_>=0.0 and n%7==0) or (zieht and h.fortschritt_<0.0 and n%10==0):tipp("aktion")
				continue
			if id=="elfmeter" and s.z==Spieler.Z.FEST:
				if h.fortschritt_>=0.0:
					if h.fortschritt_>.72 and h.fortschritt_<.88:tipp("aktion")
				elif h.ziele.size()>0 and absf(float(h.ziele[0].ort.x)+431.0)>1.9 and absf(float(h.ziele[0].ort.x)+431.0)<2.6 and n%5==0:tipp("aktion")
				continue
			if s.z in [Spieler.Z.FEST,Spieler.Z.KO]:continue
			if id=="rennen" and s.z==Spieler.Z.RAD and Spiel.hud.auftrag_text.begins_with("Platz"):
				if weg.is_empty():weg=Spiel.neben.akte.strecke([[0,-74],[-238,-74],[-238,-172],[238,-172],[238,-74],[0,-74]]);st=12.0
				var bd:=1e9;var bs:=st
				for i in 20:var u:=st-4.0+i*1.5;var e:=Nebenakte.flach(Verkehr.punkt(weg,u),s.global_position);if e<bd:bd=e;bs=u
				st=maxf(st,bs);var z:=Verkehr.punkt(weg,st+8.0);var zi:=(Verkehr.punkt(weg,st+9.0)-z).normalized().cross(Vector3.UP)*(.5 if s.rad_v>1.5 or n%240<120 else -3.0)+z-s.global_position;Spiel.kamera.gier=atan2(-zi.x,-zi.z);druck("vor");druck("rennen")
				if n%480==0:
					var gg:=[];for l in Spiel.leute.leute:if l is Radler and l.name_anzeige!="":gg.append("%s %d m v%.1f brems %.0f"%[l.name_anzeige,int(l.s),l.v,l._bremse])
					print("         %3.0f s: %d von %d m, v %.1f, %s | %s"%[t0,int(st),int(Netz.l3(weg)),s.rad_v,s.global_position.snapped(Vector3.ONE),gg])
				continue
			if id=="unterschriften" and h.auftrag_text.begins_with("Sprich Leute"):
				if n%50==0:
					var best:Passant=null;var bw:=60.0
					for l in Spiel.leute.leute:if is_instance_valid(l) and l.ansprechbar and not l.ko and l.t!=Passant.T.FLIEHT and l.t!=Passant.T.ROLLE and l.rolle!="szene" and l.fest_y<-900.0 and not l.has_meta("bes") and l.global_position.distance_to(s.global_position)<bw and not l is Radler:bw=l.global_position.distance_to(s.global_position);best=l
					if best:best.set_meta("bes",true);var r:=Vector3(-sin(best.rotation.y),0,-cos(best.rotation.y))*1.3;s.versetze(best.global_position+r+Vector3.UP*.05,atan2(r.x,r.z));Spiel.kamera.gier=atan2(r.x,r.z)
				elif n%50 in [14,26]:tipp("aktion")
				continue
			if h.ziele.is_empty():continue
			var z:Dictionary=h.ziele[0];var k:Variant=z.get("node");var zp:Vector3=k.global_position if k!=null and is_instance_valid(k) else z.get("ort",Vector3.INF)
			if zp==Vector3.INF:continue
			if zp.y<-1.2:   # unter Wasser: abtauchen und hin
				if s.z!=Spieler.Z.SCHWIMMEN:s.versetze(Vector3(zp.x,-1.1,zp.z),0.0)
				elif not s.taucht:s._abtauchen()
				else:s.global_position=zp+Vector3(.8,-.6,0);s.velocity=Vector3.ZERO;if n%24==0:tipp("aktion")
				await get_tree().physics_frame;continue
			if s.taucht:s._auftauchen()
			if q.get("haupt",false):   # Kapitel: Kampf und Fahrt sind anderswo geprueft, hier zaehlt der Ablauf
				if Spiel.fahndung>0 and n%200==0:Spiel.fahndung_leeren()
				if k is Gegner:
					if n%25==0:s.versetze(k.global_position+Vector3(1.4,.1,0),0.0);k.schaden(60.0,s,"schlag",k.brust())
					continue
				if k is Fahrzeug and s.z==Spieler.Z.AUTO and s.auto!=k:
					if n%20==0:s.auto.global_position=k.global_position+k.global_basis.z*6.0+Vector3.UP*.3;s.auto.linear_velocity=k.linear_velocity;s.auto.reset_physics_interpolation()
					continue
			if k is Fahrzeug:
				if s.z!=Spieler.Z.AUTO and n%30==0:s.einsteigen(k)
				continue
			if s.z==Spieler.Z.AUTO:
				if n%60==0 and s.auto.global_position.distance_to(zp)>4.0:s.auto.global_position=zp+Vector3.UP*.4;s.auto.linear_velocity=Vector3.ZERO;s.auto.reset_physics_interpolation()
				continue
			if k is Gegner:
				if n%40==0:k.schaden(45.0,s)
				continue
			if id=="schafe" and k is Tier:
				if n%12==0:var g:=o;var ab:=(zp-g)*Vector3(1,0,1);ab=ab.normalized() if ab.length()>.5 else Vector3.BACK;var r:=zp+ab*3.6;s.versetze(Spiel.boden(r.x,r.z)+Vector3.UP*.05,atan2(ab.x,ab.z))
				continue
			if id=="fotos" and h.auftrag_text.begins_with("Fotografiere") and z.has("nah"):
				var c:=Spiel.kamera.c.global_position;var b:=zp-c;Spiel.kamera.gier=atan2(-b.x,-b.z);Spiel.kamera.neig=atan2(b.y,Vector2(b.x,b.z).length())
				if n%40==0:tipp("aktion")
				continue
			var a:=(zp-s.global_position);var fl:=Vector2(a.x,a.z).length()
			if id=="admiral" and h.auftrag_text.begins_with("Bring Admiral") and fl>4.0:
				if n%6==0:var r:=s.global_position+Vector3(a.x,0,a.z).normalized()*1.4;s.global_position=Vector3(r.x,Spiel.welt.boden_y(r.x,r.z)+.05,r.z) if Spiel.welt.bodenart(r.x,r.z)!=9 else r
				continue
			if fl>1.4 and n%30==0:
				var r:=Vector3(-a.x,0,-a.z).normalized()*(1.2 if k!=null else .4);var y:=Spiel.fauna._hoehe(zp.x+r.x,zp.z+r.z);s.versetze(Vector3(zp.x+r.x,y+.06,zp.z+r.z),atan2(r.x,r.z));Spiel.kamera.gier=atan2(r.x,r.z)
			elif n%30==15:Spiel.kamera.gier=atan2(-a.x,-a.z);tipp("aktion")
		alle_los();ok(lief and Spiel.neben.stand(id)==2,"%s „%s“: %s nach %.0f s, Geld %+d, Zustand %s, Reste %d"%[id,q.name,"geschafft" if Spiel.neben.stand(id)==2 else ("NICHT geschafft" if lief else "NICHT begonnen"),t0,s.geld-100,Spieler.Z.keys()[s.z],af.dinge.size()]);print("        ",schritte," ",Spiel.stand.folgen.wert," ",Spiel.stand.folgen.merk.keys());if af.aktiv:af.neben_ende(false)
		await w(1.0)
## Tragende Flaeche der Seebruecke quer abtasten
func t_steg()->void:
	var r:=get_viewport().get_world_3d().direct_space_state;Spiel.spieler.versetze(Vector3(-331,3.2,322),0.0);await w(.5)
	for z in [250.0,270.0,290.0,330.0,334.0,336.0,340.0,346.0,350.0,352.0]:
		var t:="";for i in 27:
			var x:=-337.0+i*.5;var e:=r.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(x,6.0,z),Vector3(x,-3.0,z),1));t+=" %.1f:%s"%[x,"%.1f"%e.position.y if not e.is_empty() else "-"]
		print("     z %.0f"%z,t)
	ok(true,"Steg")
## Spielstand mit Nebenauftraegen, und ein alter Stand aus Version 0.1 ohne die neuen Felder
func t_altstand()->void:
	var s:=Spiel.spieler;s.versetze(Spiel.boden(4.0,60.0)+Vector3.UP*.1,0.0);await w(.4);Spiel.stand.neben={"rennen":2,"post":1};Spiel.stand["rad_eigen"]=true;Spiel.stand["ansehen"]=7;Spiel.speichern(false);Spiel.neuer_stand();Spiel.laden_stand()
	ok(Spiel.neben.stand("rennen")==2 and Spiel.neben.stand("post")==1 and Spiel.stand.get("rad_eigen",false) and int(Spiel.stand.ansehen)==7,"Nebenauftraege, eigenes Rad und Ansehen gespeichert und geladen")
	var j:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(Spiel.DATEI));for k in ["neben","rad_eigen","ansehen","unfug","meldungen","hilfen"]:j.erase(k)
	j["auftrag"]=3;var f:=FileAccess.open(Spiel.DATEI,FileAccess.WRITE);f.store_string(JSON.stringify(j));f.close();Spiel.neuer_stand();ok(Spiel.laden_stand() and int(Spiel.stand.auftrag)==3,"Alter Stand gelesen, Auftrag 3");Spiel.anwenden_stand();Spiel.neben.alle_weg();await w(3.0)
	ok(Spiel.neben.stand("rennen")==0 and Spiel.neben.uebersicht()!="" and Gerede.schlagzeilen().size()>2,"Alter Stand: Nebenauftraege beginnen von vorn, Zeitung in Ordnung")
## Alle Gehwege der Stadt abfahren: Steht auf den Wegen der Passanten etwas im Weg?
func t_gehwege()->void:
	var r:=Spiel.welt.get_world_3d().direct_space_state;var n:=0;var zu:=[];var gesehen:={}
	var k:=CapsuleShape3D.new();k.radius=.24;k.height=1.1;var q:=PhysicsShapeQueryParameters3D.new();q.shape=k;q.collision_mask=1
	for a in Spiel.netz.gehk.size():
		for e in Spiel.netz.gehk[a]:
			var l:PackedVector3Array=e[1]
			for i in range(1,l.size()):
				var L:=l[i-1].distance_to(l[i]);var m:=int(ceil(L/.4))
				for j in m:
					var p:=l[i-1].lerp(l[i],float(j)/m);var kk:=Vector2i(roundi(p.x*2.0),roundi(p.z*2.0));if gesehen.has(kk):continue
					gesehen[kk]=1;n+=1;var y:=Spiel.welt.boden_y(p.x,p.z);q.transform=Transform3D(Basis(),Vector3(p.x,y+1.05,p.z));var h:=r.intersect_shape(q,1)
					if not h.is_empty():zu.append(Vector3(p.x,y,p.z))
	var gr:=[]
	for p in zu:
		var da:=false
		for g in gr:if g[0].distance_to(p)<2.5:g[1]+=1;da=true;break
		if not da:gr.append([p,1])
	for g in gr:print("     WEG ZU (%.1f, %.1f) %d Punkte"%[g[0].x,g[0].z,g[1]])
	ok(gr.size()<=4,"%d Wegpunkte geprueft, %d Stellen verstellt"%[n,gr.size()])
## Schaden am Auto: Frontal gegen die Mauer zaehlt voll, Streifen kaum
func t_aufprall()->void:
	Spiel.leute.aus=true;Spiel.leute.alle_weg();Spiel.verkehr.aus=true;for x in get_tree().get_nodes_in_group("autos"):if x is Fahrzeug and x.global_position.distance_to(Vector3(-430,6,-300))<40.0:x.queue_free()
	for f in [["frontal 15 m/s",0.0,15.0,5.0,60.0],["frontal 28 m/s",0.0,28.0,12.0,90.0],["gestreift 15 m/s",1.9,15.0,0.0,2.5],["Laterne an der Ecke 14 m/s",1.05,14.0,0.0,8.0]]:
		var p:=Spiel.boden(150,-172);var v:=Fahrzeug.neu("limousine",2);Spiel.welt.add_child(v);v.global_transform=Transform3D(Basis(Vector3.UP,PI*.5),p+Vector3.UP*.15);v.reset_physics_interpolation();if not v.frei:v.befreien();await w(.8)
		var k:=kiste(v.global_position+Vector3(-14,0,f[1]),Vector3(.3,2.4,.3) if f[1]==1.05 else Vector3(40.0 if f[1]>0.0 else .6,2.4,.8 if f[1]>0.0 else 6.0));v.linear_velocity=Vector3(-f[2],0,1.8 if f[1]>1.5 else 0.0);v._alt_v=v.linear_velocity;v.angular_velocity=Vector3.ZERO;v.sleeping=false;v.verkehr={"test":1};var t0:=v.leben;var a0:=v.global_position;var vm:=99.0;for i in 85:v.steuern(.35,0,false);await get_tree().physics_frame;vm=minf(vm,Vector2(v.linear_velocity.x,v.linear_velocity.z).length())
		var m:=t0-v.leben
		ok(m>=f[3] and m<=f[4] and (f[1]==0.0 or vm>7.0),"%s: Schaden %.1f, langsamstes Tempo %.1f, Weg %.1f m, quer %.1f"%[f[0],m,vm,a0.x-v.global_position.x,v.global_position.z-a0.z]);k.queue_free();v.queue_free();await w(.2)
	Spiel.leute.aus=false;Spiel.verkehr.aus=false
## Alle Fahrspuren abfahren: Steht irgendwo etwas auf der Fahrbahn?
func t_fahrbahn()->void:
	var r:=Spiel.welt.get_world_3d().direct_space_state;var k:=BoxShape3D.new();k.size=Vector3(1.84,.8,1.0);var q:=PhysicsShapeQueryParameters3D.new();q.shape=k;q.collision_mask=1;var n:=0;var gr:=[]
	for s in Spiel.netz.spuren:
		var l:PackedVector3Array=s.p
		for i in range(1,l.size()):
			var L:=l[i-1].distance_to(l[i]);if L<.05:continue
			var m:=int(ceil(L/.8))
			for j in m:
				var p:=l[i-1].lerp(l[i],float(j)/m);n+=1;q.transform=Transform3D(Basis.looking_at((l[i]-l[i-1]).normalized(),Vector3.UP),Vector3(p.x,Spiel.welt.boden_y(p.x,p.z)+.95,p.z));var h:=r.intersect_shape(q,1)
				if h.is_empty():continue
				var da:=false
				for g in gr:if g[0].distance_to(p)<4.0:g[1]+=1;da=true;break
				if not da:gr.append([p,1,h[0].collider.name,h[0].shape])
	for g in gr:print("     SPUR ZU (%.1f, %.1f) %d Punkte, %s Form %d"%[g[0].x,g[0].z,g[1],g[2],g[3]])
	ok(gr.size()<=3,"%d Spurpunkte geprueft, %d Stellen verstellt"%[n,gr.size()])
## Fahren die Autos im Verkehr ruckfrei? Groesster Sprung je Bild gegenueber dem eigenen Tempo
func t_ruck()->void:
	Spiel.verkehr.aus=false;Zeit.setze(15.0);var alt:={};var gr:=0.0;var viele:=0;var n:=0;var wo:=Vector3.ZERO;var dreh:=0.0;var rr:=0.0;var nr:=0
	for ort_ in [Vector2(110,90),Vector2(-120,-76),Vector2(-300,-60)]:
		Spiel.spieler.versetze(Spiel.boden(ort_.x,ort_.y)+Vector3.UP*.1,0.0);Spiel.verkehr.neu_ordnen();await w(.5);alt.clear()
		for i in 1100:
			await get_tree().physics_frame
			for a in Spiel.verkehr.autos:
				if not is_instance_valid(a) or a.frei or not a.verkehr.has("v") or a.verkehr.is_empty():continue
				var k:int=a.get_instance_id();var p:Vector3=a.global_position;var g:float=a.global_rotation.y
				if alt.has(k) and alt[k][2]==i-1:
					var s:float=alt[k][0].distance_to(p)*60.0-float(a.verkehr.v);n+=1;if s>4.0:viele+=1
					if s>gr and s<4000.0:gr=s;wo=p
					dreh=maxf(dreh,absf(angle_difference(g,alt[k][1])))
				alt[k]=[p,g,i]
			for l in Spiel.leute.leute:
				if not l is Radler or not l.faehrt:continue
				var k2:int=l.get_instance_id();var p2:Vector3=l.global_position
				if alt.has(k2) and alt[k2][2]==i-1:var s2:float=alt[k2][0].distance_to(p2)*60.0-l.v;nr+=1;if s2<4000.0:rr=maxf(rr,s2)
				alt[k2]=[p2,0.0,i]
	ok(rr<4.0,"Radfahrer: %d Schritte, hoechstens %.1f m/s zu viel"%[nr,rr])
	ok(gr<6.0,"%d Schritte, groesster Sprung %.2f m (%.0f m/s zu viel) bei %s, %d Spruenge, groesste Drehung %.1f Grad je Bild"%[n,gr/60.0,gr,wo.snapped(Vector3.ONE*.1),viele,rad_to_deg(dreh)])
## Beim Gehen und Fahren durch die Stadt: Erscheint oder verschwindet jemand hart im Bild?
func t_auftauchen()->void:
	var s:=Spiel.spieler;s.fest(true);s.visible=false;s.collision_layer=0;var da:={};var hart:={};var weich:=0;var bilder:=0;Zeit.setze(11.0)
	for tour in [["Kai",[[-100,186],[110,186]],5.5],["Ankergasse und Markt",[[2,170],[2,10],[-20,-20],[-20,-70]],5.5],["Auto Wallstrasse",[[-230,-172],[230,-172]],19.0],["Vorort",[[-245,-60],[-400,-60]],12.0]]:
		var w:Array=tour[1];s.global_position=Spiel.boden(w[0][0],w[0][1]);Spiel.leute._letzt=Vector3.INF;Spiel.verkehr.neu_ordnen();var vor:=0;var k0:=hart.size();da.clear();var n:=0
		for i in range(1,w.size()):
			var a:=Vector2(w[i-1][0],w[i-1][1]);var b:=Vector2(w[i][0],w[i][1]);var L:=a.distance_to(b);var f:=(b-a)/L;var u:=0.0;var g:=atan2(-f.x,-f.y)
			while u<L:
				u+=float(tour[2])/60.0;var q:=a+f*u;s.global_position=Spiel.boden(q.x,q.y);s.rotation.y=g;Spiel.kamera.setze(s,g+.35*sin(n*.013));Spiel.kamera.neig=-.05;await get_tree().physics_frame;n+=1;bilder+=1
				if n<110:continue
				for grp in ["leute","tiere","autos"]:
					for x in (Spiel.verkehr.autos if grp=="autos" else get_tree().get_nodes_in_group(grp)):
						if not is_instance_valid(x):continue
						var id:int=x.get_instance_id()
						if not da.has(id):da[id]=[n,x,x.global_position,false,n<=111];continue
						var e:Array=da[id];e[2]=x.global_position
						if n==e[0]+2 and not e[4] and Uebergang.sieht(x.global_position,170.0):
							var ok_:bool=(x is Passant and x.fig._ton.a<.99) or (x is Tier and x.netz.size()>0 and (x.netz[0].get_instance_shader_parameter("toenung") as Color).a<.99) or (x is Fahrzeug and Spiel.welt.uebergang._frei.size()>0)
							if ok_:weich+=1
							else:var t:="erscheint %s %s"%[tour[0],x.rolle if x is Passant else grp];if not hart.has(t):hart[t]=[]
							if not ok_:hart["erscheint %s %s"%[tour[0],x.rolle if x is Passant else grp]].append(int(x.global_position.distance_to(s.global_position)))
				if n%3==0:
					for id in da.keys():
						var e:Array=da[id]
						if is_instance_valid(e[1]) and not e[1].is_queued_for_deletion():e[3]=e[1].has_meta("fort") or e[1].has_meta("weg") or not Uebergang.sieht(e[2],170.0)
						else:
							da.erase(id)
							if not e[3]:var t:="verschwindet %s"%tour[0];if not hart.has(t):hart[t]=[]
							if not e[3]:hart["verschwindet %s"%tour[0]].append(int(e[2].distance_to(s.global_position)))
	var z:=0;for t in hart:z+=hart[t].size();print("     ",t,"  Entfernungen ",hart[t])
	ok(z<=3,"%d Bilder, %d weich eingeblendet, %d harte Wechsel im Bild"%[bilder,weich,z]);s.visible=true;s.collision_layer=2;s.fest(false)
## Steht irgendwo jemand in T-Pose? Viele Orte und Uhrzeiten, dazu Szenen und Raeume
func t_tpose()->void:
	var t:Node=load("res://test/tpose.gd").new();add_child(t);var s:=Spiel.spieler;Spiel.stand.auftrag=8;Spiel.auftraege.rest.clear()
	for h in [9.0,13.0,17.5,21.0,2.0]:
		for o in [[0,-20],[0,110],[60,182],[-300,215],[-331,300],[-430,240],[-350,-60],[200,230],[-110,-200],[9,111],[19,167],[-30,-104],[228,-98],[-19,-424]]:
			Zeit.setze(h);s.versetze(Vector3(o[0],Spiel.geheim._hoehe(Vector3(o[0],0,o[1]))+.1,o[1]),randf()*TAU);Spiel.kamera.setze(s,randf()*TAU);await w(1.3)
	for z in Spiel.szenen.alle:Zeit.setze(fposmod((z.von+z.bis)*.5,24.0));s.versetze(Spiel.boden(z.p.x+3,z.p.z-3)+Vector3.UP*.1,0.0);await w(.8)
	t.bericht();ok(t.funde.is_empty(),"%d Arten von T-Pose"%t.funde.size());t.queue_free()
## Ein Auto steht quer auf der Strasse: Faehrt der Verkehr daran vorbei, und verschwindet es spaeter?
func t_blockade()->void:
	var s:=Spiel.spieler;Spiel.fahndung_aus=true;Zeit.setze(15.0);var p:=Spiel.boden(-60,-173.5);s.versetze(Spiel.boden(-60,-166.5)+Vector3.UP*.1,0.0);await w(1.0)
	var e:=Spiel.netz.naechste_spur(p,Vector3(-1,0,0));var q:=Verkehr.punkt(Spiel.netz.spuren[e[0]].p,e[1]);var r:=(Verkehr.punkt(Spiel.netz.spuren[e[0]].p,float(e[1])+1.0)-q).normalized()
	var a:=Fahrzeug.neu("kombi",2);Spiel.verkehr.add_child(a);Spiel.verkehr.autos.append(a);a.global_transform=Transform3D(Basis(Vector3.UP,atan2(-r.x,-r.z)),q+Vector3.UP*.15);a.gehoert_spieler=true;a.befreien();await w(1.0)
	var durch:=0;var stau:=0
	for i in 4:
		var b:=Fahrzeug.neu("klein",i);Spiel.verkehr.add_child(b);Spiel.verkehr.autos.append(b);Spiel.verkehr.setze_auf_spur(b,e[0],maxf(1.0,float(e[1])-26.0));var t:=0.0
		while t<24.0 and is_instance_valid(b) and (b.global_position-q).dot(r)<9.0:await get_tree().physics_frame;t+=1.0/60.0
		if is_instance_valid(b) and (b.global_position-q).dot(r)>=9.0:durch+=1
		else:stau+=1
		if is_instance_valid(b):Spiel.verkehr.autos.erase(b);b.queue_free()
	ok(durch==4,"%d von 4 Autos fahren am stehenden Wagen vorbei"%durch)
	# angefahrener Wagen faehrt weiter
	var c:=Fahrzeug.neu("limousine",3);Spiel.verkehr.add_child(c);Spiel.verkehr.autos.append(c);Spiel.verkehr.setze_auf_spur(c,e[0],maxf(1.0,float(e[1])+14.0));Spiel.verkehr._fahrer(c);c.befreien();c.linear_velocity=Vector3.ZERO;await w(1.0);var p0:=c.global_position;await w(9.0)
	ok(is_instance_valid(c) and c.global_position.distance_to(p0)>6.0,"Angefahrener Wagen faehrt weiter: %.0f m"%(c.global_position.distance_to(p0) if is_instance_valid(c) else -1.0))
	s.versetze(Spiel.boden(60,-20)+Vector3.UP*.1,0.0);await w(40.0);ok(not is_instance_valid(a),"Verlassener Wagen auf der Strasse ist weg")
func t_blockade_log()->void:
	var s:=Spiel.spieler;Spiel.fahndung_aus=true;Zeit.setze(15.0);var p:=Spiel.boden(-60,-173.5);s.versetze(Spiel.boden(-60,-166.5)+Vector3.UP*.1,0.0);await w(1.0)
	var e:=Spiel.netz.naechste_spur(p,Vector3(-1,0,0));var q:=Verkehr.punkt(Spiel.netz.spuren[e[0]].p,e[1]);var r:=(Verkehr.punkt(Spiel.netz.spuren[e[0]].p,float(e[1])+1.0)-q).normalized()
	var a:=Fahrzeug.neu("kombi",2);Spiel.verkehr.add_child(a);Spiel.verkehr.autos.append(a);a.global_transform=Transform3D(Basis(Vector3.UP,atan2(-r.x,-r.z)),q+Vector3.UP*.15);a.gehoert_spieler=true;a.befreien();await w(1.0)
	for i in 4:
		var b:=Fahrzeug.neu("klein",i);Spiel.verkehr.add_child(b);Spiel.verkehr.autos.append(b);Spiel.verkehr.setze_auf_spur(b,e[0],maxf(1.0,float(e[1])-26.0));var t:=0.0;var n:=0
		while t<20.0 and is_instance_valid(b) and (b.global_position-q).dot(r)<9.0:
			await get_tree().physics_frame;t+=1.0/60.0;n+=1
			if n%120==0:var v:=b.verkehr;print("  %d t%.0f x %.1f quer %.2f v %.1f soll %.1f halt %.1f um %s rest %.0f"%[i,t,(b.global_position-q).dot(r),v.get("quer",0.0),v.get("v",0.0),v.get("soll",0.0),v.get("halt",0.0),v.get("um_q","-"),float(v.get("L",0))-float(v.get("s",0))])
		if is_instance_valid(b):Spiel.verkehr.autos.erase(b);b.queue_free()
	s.versetze(Spiel.boden(60,-20)+Vector3.UP*.1,0.0)
	for k in 4:await w(9.0);print("  weg? ",is_instance_valid(a)," steht ",a.get_meta("steht",0) if is_instance_valid(a) else "-"," art ",Spiel.welt.bodenart(a.global_position.x,a.global_position.z) if is_instance_valid(a) else "-"," gehoert ",a.gehoert_spieler if is_instance_valid(a) else "-")
## Bereits geloeschte Leute stehen noch kurz in der Liste: Neue Passanten muessen trotzdem entstehen koennen
func t_geloescht()->void:
	var L:=Spiel.leute;L.aus=true;L.alle_weg();await w(.5);var a:=Passant.neu(L.modelle[0]);L.add_child(a);L.leute.append(a);a.free()
	var m:="";for i in 30:m=L._modell(Vector3(0,0,60));if m=="":break
	ok(m!="","Aussehen waehlen trotz geloeschtem Eintrag: '%s'"%m);L.leute.clear();L.aus=false
func _puppe(p:Vector3)->Gegner:
	var g:=Gegner.neu("Business_Male_04","schlaeger",500.0);Spiel.welt.add_child(g);g.setze(p,PI);g.a=Gegner.A.KAMPF;g.set_physics_process(false);return g
func t_nahkampf()->void:
	var s:=Spiel.spieler;Spiel.leute.aus=true;Spiel.leute.alle_weg();Spiel.fahndung_aus=true;var q:=Spiel.boden(26,-14);s.versetze(q+Vector3.UP*.1,0.0);Spiel.kamera.gier=0.0;s.waffe_nehmen("faust");await w(.6)
	var g:=_puppe(q+Vector3(0,.05,-1.1));await w(.3);tipp("schlagen");await w(.2);tipp("schlagen");var tief:=1.0
	for i in 130:await get_tree().process_frame;tief=minf(tief,Engine.time_scale)
	ok(absf(g.leben-456.0)<1.0,"Zweiter Schlag kurz vor Ende des ersten zaehlt: Leben %.0f statt 456"%g.leben)
	ok(tief<.3 and is_equal_approx(Engine.time_scale,1.0),"Treffer haelt kurz an (%.2f) und laeuft normal weiter (%.2f)"%[tief,Engine.time_scale])
	await w(1.0);var l0:=g.leben;tipp("schlagen");await w(1.2);ok(absf(l0-g.leben-22.0)<1.0,"Einmal druecken ist ein Schlag: %.0f Schaden"%(l0-g.leben))
	Spiel.zeitlupe(.35,.28);Spiel.anhalten(.05);for i in 8:await get_tree().process_frame   # Bilder statt Takte zaehlen: In der Zeitlupe laufen weniger Takte
	var mitte:=Engine.time_scale;for i in 40:await get_tree().process_frame
	ok(absf(mitte-.35)<.01 and is_equal_approx(Engine.time_scale,1.0),"Anhalten beendet die Zeitlupe nicht: %.2f, danach %.2f"%[mitte,Engine.time_scale])
	l0=g.leben;tipp("schlagen");await w(.05);s.fest(true);await w(.3);tipp("schlagen");await w(.1);s.fest(false);var l1:=g.leben;await w(.8);ok(is_equal_approx(l1,g.leben),"Im Gespraech gedrueckt: danach kein Schlag")
	g.queue_free();s.waffe_nehmen("pistole");s.magazin=5;s.munition=20;await w(.3);tipp("laden");await w(.2);var lief:=s.lade_t>0.0;s.waffe_nehmen("faust");await w(3.0);ok(lief and s.magazin==5 and s.munition==20,"Waffe weggesteckt: Nachladen abgebrochen (%d/%d)"%[s.magazin,s.munition])
	Spiel.leute.aus=false;Spiel.fahndung_aus=false
func t_rucksack()->void:
	var s:=Spiel.spieler;s.versetze(Spiel.boden(4.0,60.0)+Vector3.UP*.1,0.0);s.rucksack.lies({"kaffee":1,"broetchen":2,"verband":1});await w(.5)
	s.leben=30.0;tipp("kaffee");await w(.4);ok(absf(s.leben-75.0)<2.0 and s.kaffee==0,"Schnellknopf nimmt zuerst Kaffee: Leben %.0f"%s.leben)
	tipp("kaffee");await w(.4);ok(s.rucksack.zahl("broetchen")==1 and s.leben>99.0,"Dann Fischbroetchen: noch %d, Leben %.0f"%[s.rucksack.zahl("broetchen"),s.leben])
	tipp("kaffee");await w(.4);ok(s.rucksack.zahl("broetchen")==1,"Bei vollem Leben wird nichts verbraucht")
	await taste(KEY_I);await w(.5);var m:=Spiel.menue;ok(m.offen and m.seite=="rucksack" and get_tree().paused,"I oeffnet den Rucksack: '%s'"%m.seite);print("   ",m.liste.map(func(e):return e.t))
	var i:=0;for k in m.liste.size():if String(m.liste[k].t).begins_with("Brecheisen"):i=k
	m.wahl=i;m._ok();ok(s.waffe=="brecheisen" and m.seite=="rucksack" and m.wahl==i,"Brecheisen in die Hand genommen, Auswahl bleibt stehen")
	s.leben=20.0;m._seite("rucksack");for k in m.liste.size():if String(m.liste[k].t).begins_with("Verbandszeug"):i=k
	m.wahl=i;m._ok();ok(s.leben>99.0 and s.rucksack.zahl("verband")==0 and m.wahl<m.liste.size(),"Verbandszeug im Rucksack benutzt: Leben %.0f"%s.leben)
	await taste(KEY_I);await w(.4);ok(not m.offen and not get_tree().paused,"I schliesst den Rucksack")
	s.rucksack.lies({"kaffee":2,"broetchen":3,"verband":1});Spiel.speichern(false);s.rucksack.lies({});Spiel.neuer_stand();Spiel.laden_stand();Spiel.anwenden_stand();await w(.3);ok(s.kaffee==2 and s.rucksack.zahl("broetchen")==3 and s.rucksack.zahl("verband")==1,"Rucksack gespeichert und geladen: %s"%str(s.rucksack.daten()))
	Zeit.setze(12.0);s.geld=50;s.versetze(Spiel.marke("fisch")+Vector3.UP*.1,0.0);await w(1.0);await hin(Spiel.ort("fisch","theke")+Vector3(-2.2,0,0),.5,14.0);await w(.6);s.rucksack.lies({"broetchen":1});tipp("aktion");await w(.8);var o:Array=Spiel.hud.wahl_.get("l",[]);print("   Fischladen: ",o);tipp("zurueck");await w(.3);tipp("weiter");await w(.8);ok(s.rucksack.zahl("broetchen")==2 and s.geld==47,"Broetchen zum Mitnehmen gekauft: %d Stueck, %d Taler"%[s.rucksack.zahl("broetchen"),s.geld])
## Am Rand der Welt: Boden bis weit hinaus, und wer zu weit geht, faehrt oder schwimmt, kommt zurueck
func t_rand()->void:
	var s:=Spiel.spieler;Spiel.leute.aus=true;Spiel.leute.alle_weg();Spiel.fahndung_aus=true;Spiel.verkehr.aus=true;Spiel.verkehr.neu_ordnen();var sp:=s.get_world_3d().direct_space_state;var loch:=[]
	for i in range(-500,501,20):
		for a:Vector2 in [Vector2(i,-512.5),Vector2(i,-530),Vector2(-512.5,i),Vector2(-530,i),Vector2(512.5,i),Vector2(530,i)]:
			if a.y>200.0:continue
			if sp.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(a.x,120,a.y),Vector3(a.x,-20,a.y),1)).is_empty():loch.append(a)
	ok(loch.is_empty(),"Fester Boden hinter dem Rand, Loecher: %d %s"%[loch.size(),str(loch.slice(0,4))])
	for x in [["Norden",Vector3(0,0,-488),0.0],["Westen",Vector3(-488,0,40),PI*.5],["Osten",Vector3(488,0,30),-PI*.5]]:
		s.versetze(Spiel.boden(x[1].x,x[1].z)+Vector3.UP*.1,x[2]);Spiel.kamera.gier=x[2];await w(.8);var tief:=0.0;var raus:=0.0;druck("vor");druck("rennen")
		for i in 60*14:await get_tree().physics_frame;var p:=s.global_position;tief=minf(tief,p.y-Spiel.welt.hoehe(p.x,p.z));raus=maxf(raus,maxf(absf(p.x),absf(p.z)));if raus>500.0 and maxf(absf(p.x),absf(p.z))<485.0:break
		alle_los();await w(1.2);var q:=s.global_position;ok(maxf(absf(q.x),absf(q.z))<490.0 and raus<514.0 and tief>-3.0 and s.z==Spieler.Z.FREI and Spiel.hud._schwarz.color.a<.1,"%s: hoechstens %.0f m weit, zurueck bei %s"%[x[0],raus,q.snapped(Vector3.ONE)]);ok(q.distance_to(x[1])<60.0,"   und nicht irgendwo")
	var f:=Fahrzeug.neu("kombi");Spiel.verkehr.add_child(f);Spiel.verkehr.autos.append(f);f.global_position=Spiel.boden(440,186)+Vector3.UP*.4;f.rotation.y=PI*.5;f.reset_physics_interpolation();s.versetze(f.global_position+Vector3(0,0,3),0.0);await w(.5);s.einsteigen(f);await w(.5);f.linear_velocity=Vector3(33,0,-1.5);var weit:=0.0
	for i in 60*8:await get_tree().physics_frame;weit=maxf(weit,f.global_position.x);if i<70:f.linear_velocity=Vector3(33,f.linear_velocity.y,-1.5)
	ok(s.auto==f and f.global_position.x<490.0 and f.global_position.y>.5 and weit>495.0 and f.global_basis.y.y>.8,"Mit 120 km/h ueber die Hafenstrasse: bis %.0f m, zurueck bei %s, aufrecht %.2f"%[weit,f.global_position.snapped(Vector3.ONE),f.global_basis.y.y]);s.aussteigen(true);f.queue_free()
	s.versetze(Spiel.boden(-300,300)+Vector3.UP*.1,PI);await w(1.0);var land:=s.letzter_boden;s.z=Spieler.Z.SCHWIMMEN;s.global_position=Vector3(-300,-1,455);s.reset_physics_interpolation();Spiel.kamera.gier=PI;await w(.5);druck("vor");druck("rennen");await w(6.5);alle_los();await w(1.0)
	ok(s.global_position.distance_to(land)<4.0 and s.z==Spieler.Z.FREI,"Aus dem Meer geholt: %s, eingestiegen bei %s"%[s.global_position.snapped(Vector3.ONE),land.snapped(Vector3.ONE)])
	Spiel.leute.aus=false;Spiel.fahndung_aus=false;Spiel.verkehr.aus=false
## Stimmung: Raumklang, Schaulustige, Nebel und Kamera
func t_stimmung()->void:
	var s:=Spiel.spieler;Zeit.setze(12.0);Spiel.fahndung_aus=true;s.versetze(Spiel.boden(300,-60)+Vector3.UP*.1,0.0);await w(3.0);var frei:=Ton._hall.wet;var f0:=Ton._dumpf.cutoff_hz
	var ra:Dictionary={};for q in Spiel.welt.daten.raeume:if q.n=="kirche":ra=q
	s.versetze(Vector3((ra.lo[0]+ra.hi[0])*.5,ra.lo[1]+.1,(ra.lo[2]+ra.hi[2])*.5),0.0);await w(4.0);ok(frei<.08 and Ton._hall.wet>.25 and Ton._dumpf.cutoff_hz<2500.0 and f0>9000.0,"Kirche hallt: %.2f statt %.2f, draussen gedaempft auf %.0f Hz"%[Ton._hall.wet,frei,Ton._dumpf.cutoff_hz])
	s.versetze(Spiel.boden(0,60)+Vector3.UP*.1,0.0);Spiel.kamera.gier=0.0;await w(2.0);Spiel.leute.alle_weg();Spiel.leute.aus=true;await w(1.2)
	var l:Array[Passant]=[]
	for i in 3:var a:=Passant.neu(Spiel.leute.modelle[i]);Spiel.leute.add_child(a);Spiel.leute.leute.append(a);a.setze(Spiel.boden(-3.0+i*3.0,50.0),0.0);a.rolle="passant";a.geh([a.global_position,Spiel.boden(-3.0+i*3.0,20.0)]);l.append(a)
	await w(.4);Spiel.leute.gaffen(s.global_position);await w(1.5);var still:=l.filter(func(a:Passant)->bool:return a._gafft and a.v<.1).size();ok(still==3,"Schaulustige bleiben stehen: %d von 3"%still);await w(10.5);var los:=l.filter(func(a:Passant)->bool:return not a._gafft and a.halt!="film").size();ok(los==3,"und gehen danach weiter: %d"%los)
	Spiel.leute.gaffen(s.global_position);await w(.5);for a in l:a.fliehe(s.global_position)
	await w(2.0);ok(l.all(func(a:Passant)->bool:return a.t==Passant.T.FLIEHT and a.v>2.2),"Bei Gefahr rennen Schaulustige sofort los")
	Spiel.leute.alle_weg();Zeit.setze(6.0,.3,.4,0.0);var k0:=Zeit.umgebung.adjustment_saturation;Zeit.nebel=1.0;Zeit.ziel_nebel=1.0;Zeit.aktualisiere();ok(Zeit.umgebung.adjustment_saturation<k0-.05,"Seenebel daempft die Farben");Zeit.setze(12.0);ok(Zeit.nebel==0.0,"Ein Zeitsprung loest den Nebel auf")
	Einstellungen.wackeln=0.0;druck("vor");druck("rennen");await w(1.0);var r0:=absf(Spiel.kamera.c.global_rotation.z);alle_los();Einstellungen.wackeln=1.0;ok(r0<.001,"Kamerawackeln aus: Bild bleibt ruhig (%.4f)"%r0)
	Spiel.leute.aus=false;Spiel.fahndung_aus=false
## Autos wie im Actionfilm: Sitzhaltung, Blechschaeden, Feuer, Schiessen aus dem Fenster
func _wagen(art:String,o:Vector3,w_:=0.0)->Fahrzeug:
	var f:=Fahrzeug.neu(art,2);Spiel.verkehr.add_child(f);Spiel.verkehr.autos.append(f);f.set_meta("fest",true);f.global_transform=Transform3D(Basis(Vector3.UP,w_),o+Vector3.UP*.25);f.reset_physics_interpolation();return f
func t_schaden()->void:
	var s:=Spiel.spieler;Spiel.leute.aus=true;Spiel.leute.alle_weg();Spiel.verkehr.aus=true;Spiel.verkehr.neu_ordnen();Spiel.fahndung_aus=true;var o:=Spiel.boden(20,-30);s.versetze(o+Vector3(0,.1,9),0.0);await w(.6)
	for art in ["kombi","klein","limousine","wache","lieferwagen"]:
		var f:=_wagen(art,o);Spiel.verkehr._fahrer(f);f.starr();f.insasse.fern=2.0;f.insasse.hand("L");await w(1.0);var sk:=f.insasse.sk;var inv:=f.global_transform.affine_inverse();var hand:=inv*(f.insasse.hand("L").get_parent() as Node3D).global_position;var kopf:=inv*(sk.global_transform*sk.get_bone_global_pose(sk.find_bone("Bip01 Head")).origin)   # die Hand am Knochenhalter messen: Das Skelett selbst liefert die Haltung vor der Korrektur
		ok(hand.distance_to(f.lenkrad(-1.0))<.09 and kopf.y+.17<float(f.d.h)-.03 and kopf.y>.95,"%s: Hand %.2f m vom Lenkrad, Kopf bis %.2f unter Dach %.2f"%[art,hand.distance_to(f.lenkrad(-1.0)),kopf.y+.17,f.d.h]);Spiel.verkehr.autos.erase(f);f.queue_free();await w(.2)
	var a:=_wagen("kombi",o+Vector3(0,0,0));var b:=_wagen("klein",o+Vector3(0,0,-14),PI*.5);await w(.8);a.remove_meta("fest");b.remove_meta("fest");Spiel.verkehr._fahrer(b);s.einsteigen(a);await w(.3);a.linear_velocity=Vector3(0,0,-16);druck("gas");await w(1.3);alle_los();await w(1.0)
	ok(a.beulen.size()>0 and b.beulen.size()>0 and a.leben<99.0 and b.leben<99.0 and s.auto==a,"Zusammenstoss: %d und %d Beulen, Zustand %.0f und %.0f"%[a.beulen.size(),b.beulen.size(),a.leben,b.leben]);ok(b.insasse==null,"Der andere Fahrer steigt aus und schimpft")
	s.aussteigen(true);s.versetze(o+Vector3(16,.1,0),0.0);await w(.4);b.leben=2.0;b.schaden(20.0,s,"schuss",b.global_position+Vector3.UP*.6);await w(1.0);ok(b._brand>0.0 and b._flammen.size()==2,"Ohne Leben brennt der Motor");var y:=b.global_position.y;var hoch:=0.0
	for i in 60*7:await get_tree().physics_frame;hoch=maxf(hoch,b.global_position.y-y)
	ok(b.ausgebrannt and hoch>.3 and s.leben>95.0,"Dann verpufft der Tank: %.1f m hochgeschleudert, wer weit weg steht, bleibt heil (%.0f)"%[hoch,s.leben])
	for x in [a,b]:Spiel.verkehr.autos.erase(x);x.queue_free()
	Spiel.leute.aus=false;Spiel.verkehr.aus=false;Spiel.fahndung_aus=false
func t_autoschuss()->void:
	var s:=Spiel.spieler;Spiel.leute.aus=true;Spiel.leute.alle_weg();Spiel.verkehr.aus=true;Spiel.verkehr.neu_ordnen();Spiel.fahndung_aus=true;Eingabe.controller=false;var o:=Spiel.boden(20,-30);s.versetze(o+Vector3(0,.1,4),0.0);await w(.5)
	var a:=_wagen("kombi",o);var b:=_wagen("limousine",o+Vector3(-9,0,-7),PI*.5);await w(.8);s.magazin=12;s.munition=20;s.einsteigen(a);await w(.5);Spiel.kamera.gier=atan2(9.0,7.0);Spiel.kamera.neig=-.12;await w(.4);druck("zielen");await w(.7);ok(s.zielt and s.waffe=="pistole" and s.auto==a,"Im Auto gezielt: %s, Zustand %s"%[s.waffe,Spieler.Z.keys()[s.z]])
	var ri:=(b.global_position+Vector3.UP*.7-Spiel.kamera.c.global_position);Spiel.kamera.gier=atan2(-ri.x,-ri.z);Spiel.kamera.neig=atan2(ri.y,Vector2(ri.x,ri.z).length());await w(.4);var l0:=b.leben;var e0:=a.leben
	for i in 4:ri=(b.global_position+Vector3.UP*.7-Spiel.kamera.c.global_position);Spiel.kamera.gier=atan2(-ri.x,-ri.z);Spiel.kamera.neig=atan2(ri.y,Vector2(ri.x,ri.z).length());tipp("schiessen");await w(.4)
	ok(s.magazin==8 and b.leben<l0 and a.leben==e0 and b.beulen.size()>0,"Vier Schuesse: Magazin %d, Ziel %.0f -> %.0f, eigenes Auto heil"%[s.magazin,l0,b.leben])
	druck("zielen",false);await w(.4);ok(not s.zielt and s.waffe=="faust","Waffe wieder weg");druck("zielen");await w(.3);s.aussteigen(true);alle_los();await w(.5);ok(s.fig.koerper.hand_bezug==null and s.fig.koerper.hand_zeigt==Vector3.ZERO and s.z==Spieler.Z.FREI,"Beim Aussteigen ist die Haltung wieder frei")
	for x in [a,b]:Spiel.verkehr.autos.erase(x);x.queue_free()
	Spiel.leute.aus=false;Spiel.verkehr.aus=false;Spiel.fahndung_aus=false
func t_jagd()->void:
	var s:=Spiel.spieler;Spiel.fahndung_aus=false;Zeit.setze(12.0);s.versetze(Spiel.boden(240,-20)+Vector3.UP*.1,0.0);await w(1.5);var a:=_wagen("limousine",s.global_position+Vector3(3,0,0));a.remove_meta("fest");await w(.5);s.einsteigen(a);s._auto_richten();await w(.4);Spiel.fahndung_setzen(4);var nah:=0;var sperre:=0;var l0:=a.leben;var t0:=0.0
	Einstellungen.schwer=1;var weg:=0.0;var fest:=0.0
	while t0<55.0 and Spiel.laeuft and s.auto==a:
		# einfacher Fluchtfahrer: folgt der naechsten Spur
		var e:=Spiel.netz.naechste_spur(a.global_position,-a.global_basis.z);var q:PackedVector3Array=Spiel.netz.spuren[e[0]].p;var L:=0.0;for i in range(1,q.size()):L+=q[i].distance_to(q[i-1])
		var zi:=Verkehr.punkt(q,float(e[1])+9.0)
		if float(e[1])+9.0>L and Spiel.netz.spuren[e[0]].folge.size()>0:zi=Spiel.netz.spuren[Spiel.netz.spuren[e[0]].folge[0]].p[1]
		var lo:=a.global_transform.affine_inverse()*zi;var wi:=atan2(lo.x,-lo.z);fest=fest+.1 if a.linear_velocity.length()<1.2 else maxf(0.0,fest-.05);var rueck:=fest>1.4;if fest>3.2:fest=0.0
		druck("bremse",rueck);druck("gas",not rueck and a.linear_velocity.length()<15.0*clampf(1.2-absf(wi),.4,1.0));druck("links",(wi<-.06)!=rueck);druck("rechts",(wi>.06)!=rueck);var p0:=a.global_position;await w(.1);t0+=.1;weg+=p0.distance_to(a.global_position)
		var n:=0;for x in Spiel.streifen:if is_instance_valid(x) and x.auto.global_position.distance_to(a.global_position)<40.0:n+=1
		nah=maxi(nah,n);sperre=maxi(sperre,Spiel.sperren.size())
		if int(t0*10)%80==0:print("   %2.0f s: Tempo %.0f, Wagen %s"%[t0,a.linear_velocity.length(),str(Spiel.streifen.filter(func(x):return is_instance_valid(x)).map(func(x):return "%.0f m v%.0f %s%s"%[x.auto.global_position.distance_to(a.global_position),x.auto.linear_velocity.length(),x.modus," leer" if x.has_meta("leer") else ""]))])
	var gefasst:=not Spiel.laeuft or s.ko;alle_los();ok(nah>0,"Verfolgung ueber %.0f m%s: bis %d Wagen dicht dran, Sperren %d, Zustand %.0f -> %.0f, Leben %.0f"%[weg," und gefasst" if gefasst else "",nah,sperre,l0,a.leben if is_instance_valid(a) else -1.0,s.leben])
	for i in 40:if not Spiel.laeuft or s.ko:await w(.5)   # Festnahme oder Ohnmacht zu Ende bringen
	await w(1.5);Spiel.fahndung_leeren();s.leben=100.0;ok(Spiel.streifen.is_empty() and Spiel.sperren.is_empty(),"Danach ist die Strasse wieder frei")
## Fallphysik: faellt glaubwuerdig, bleibt liegen, steht wieder auf
## Herausgezogene Fahrer: Kein Knochen darf sich strecken, auch nicht fuer ein einziges Bild (gemessen an der gezeichneten Haltung)
func t_stolpern()->void:
	var s:=Spiel.spieler;Spiel.leute.aus=true;Spiel.leute.alle_weg();Spiel.verkehr.aus=true;Spiel.verkehr.neu_ordnen();Spiel.fahndung_aus=true;var q:=Spiel.boden(26,-14);var schlimm:=0.0;var bei:="";var lauf:=0;var schnell:=0.0
	for m in ["Male_Adult_12","Female_Adult_14","Business_Male_02","Male_Adult_08"]:
		s.versetze(q+Vector3(-3.4,.1,2.4),-.6);var a:=_wagen("kombi",q+Vector3.UP*.25);await w(.5);Spiel.verkehr._fahrer(a,m);await w(.4);var vor:=Spiel.leute.leute.duplicate();Spiel.verkehr.nimm(a);var l:Passant=null
		for n in 240:
			await get_tree().physics_frame;for x in Spiel.leute.leute:if is_instance_valid(x) and not x in vor:l=x
			if l:break
		if l==null:ok(false,"%s kam nicht aus dem Wagen"%m);continue
		var sk:=l.fig.sk;var paare:=[];for i in sk.get_bone_count():
			var v:=sk.get_bone_parent(i);if v>=0 and sk.get_bone_name(i)!="Bip01 Pelvis":paare.append([i,v,sk.get_bone_global_rest(i).origin.distance_to(sk.get_bone_global_rest(v).origin)])
		lauf+=1
		var zahl:=[0,0.0,""];sk.skeleton_updated.connect(func()->void:   # erst nach allen Haltungsaenderungen messen
			zahl[0]+=1;for x in paare:
				var d:=absf(sk.get_bone_global_pose(x[0]).origin.distance_to(sk.get_bone_global_pose(x[1]).origin)-float(x[2]))
				if d>.25 and OS.get_environment("LAUT")!="":print("        Bild %d %s %.2f m, Ende %.2f"%[zahl[0],sk.get_bone_name(x[0]),d,Puppe.von(l.fig)._ende if Puppe.von(l.fig) else -9.0])
				if d>zahl[1]:zahl[1]=d;zahl[2]="%s %s im Bild %d, liegt %s"%[m,sk.get_bone_name(x[0]),zahl[0],Puppe.von(l.fig)!=null])
		for n in 60*5:
			await get_tree().physics_frame;var pu:=Puppe.von(l.fig);if pu:for b in pu.teile:schnell=maxf(schnell,b.linear_velocity.length())
		if zahl[1]>schlimm:schlimm=zahl[1];bei=zahl[2]
		if s.auto:s.aussteigen(true)
		Spiel.leute.leute.erase(l);l.queue_free();Spiel.verkehr.autos.erase(a);a.queue_free();await w(.2)
	ok(schlimm<.12 and schnell<18.0,"%d Stuerze, groesste Dehnung %.2f m (%s), schnellstes Teil %.1f m/s"%[lauf,schlimm,bei,schnell]);Spiel.leute.aus=false;Spiel.verkehr.aus=false;Spiel.fahndung_aus=false
func t_puppe()->void:
	var s:=Spiel.spieler;Spiel.leute.aus=true;Spiel.leute.alle_weg();Spiel.fahndung_aus=true;Spiel.verkehr.aus=true;Spiel.verkehr.neu_ordnen();var q:=Spiel.boden(26,-14);s.versetze(q+Vector3(4,.1,4),PI*.25);await w(.6)
	for fall in ["schlag","schuss","auto","explosion","zeitlupe"]:
		var g:=_puppe(q);g.set_physics_process(true);g.a=Gegner.A.FEST;g.a=Gegner.A.KAMPF;g.leben=5.0;g.set_physics_process(false);await w(.3);var a:Fahrzeug=null
		if fall=="auto":
			a=_wagen("klein",q+Vector3(0,0,9));await w(.4)
			for i in 60:
				a.linear_velocity.z=-13.0;await get_tree().physics_frame
				if g.ko:break
		else:
			if fall=="zeitlupe":Spiel.anhalten(.12)   # beim K.-o.-Schlag steht die Zeit fast still
			g.schaden(40.0,s,"schlag" if fall=="zeitlupe" else fall,g.brust()+Vector3(.1,.1,.1))
		var p:=Puppe.von(g.fig);ok(g.ko and p!=null,"%s: faellt als Gliederpuppe (k. o. %s, fern %.0f, liegende %d, Zustand %d)"%[fall,g.ko,g.fig.fern,Puppe.alle.size(),g.a]);if p==null:g.queue_free();continue
		if fall=="zeitlupe":for i in 3:Spiel.anhalten(.1);await w(.12)
		var hoch:=0.0;var gr:={};var weit:=0.0;var mx:=0.0;for i in 60*5:
			await get_tree().physics_frame;var m:=p.mitte();hoch=maxf(hoch,m.y-q.y);var be:=p.beugung();for kn in be:gr[kn]=[minf(gr.get(kn,[999,-999])[0],be[kn]),maxf(gr.get(kn,[999,-999])[1],be[kn])]
			weit=maxf(weit,Vector2(m.x-q.x,m.z-q.z).length())
			for k in p.teile:mx=maxf(mx,k.global_position.distance_to(m))
		var y:=p.mitte().y-Spiel.welt.boden_y(p.mitte().x,p.mitte().z);var v:=0.0;for k in p.teile:v=maxf(v,k.linear_velocity.length())
		var tief:=0.0;for k in p.teile:tief=minf(tief,k.global_position.y-Spiel.welt.boden_y(k.global_position.x,k.global_position.z))
		ok((hoch<1.35 or fall in ["auto","explosion"]) and y>.02 and y<.45 and tief>-.12 and mx<1.25 and v<.35,"%s: liegt still auf dem Boden (hoechstens %.1f m hoch, Huefte %.2f m, tiefster Punkt %.2f, Spannweite %.2f, Ruhe %.2f), %.1f m weit"%[fall,hoch,y,tief,mx,v,weit])
		ok(gr.knie_l[0]>-28.0 and gr.knie_r[0]>-28.0 and gr.huefte_l[0]>-38.0 and gr.huefte_r[0]>-38.0 and gr.ruecken[0]>-32.0,"%s: kein Gelenk biegt sich falsch herum"%fall);print("       Beugung ",", ".join(gr.keys().map(func(kn:String)->String:return "%s %.0f..%.0f"%[kn,gr[kn][0],gr[kn][1]])))
		if a:Spiel.verkehr.autos.erase(a);a.queue_free()
		g.queue_free();await w(.3)
	var l:=Passant.neu(Spiel.leute.modelle[0]);Spiel.leute.add_child(l);Spiel.leute.leute.append(l);l.setze(q);l.rolle="platz";await w(.3);l.schaden(99.0,null,"schlag");await w(3.0);var da:=Puppe.von(l.fig)!=null;l.aufwachen();await w(1.5);ok(da and Puppe.von(l.fig)==null and not l.ko,"Aufwachen loest die Puppe wieder auf")
	Spiel.leute.aus=false;Spiel.verkehr.aus=false;Spiel.fahndung_aus=false
