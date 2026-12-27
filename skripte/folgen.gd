class_name Folgen extends Node
## Gedaechtnis der Stadt: Was die Spielfigur entscheidet, veraendert Preise, Gerede, Schlagzeilen, Anrufe, die Wache und wer ihr auflauert.
## Alles liegt in Spiel.stand.folgen: vier Werte (hafen, wache, nord, presse), gemerkte Entscheidungen und noch ausstehende Anrufe.
const NAMEN:={"hafen":"Hafenleute","wache":"Stadtwache","nord":"Nordlinie","presse":"Haversunder Bote"}
var _t:=0.0;var _lauer:=150.0;var _tag:=-1;var bande:Array[Gegner]=[]
static func _d()->Dictionary:
	if not Spiel.stand.get("folgen") is Dictionary:Spiel.stand["folgen"]={"wert":{},"merk":{},"post":[]}
	return Spiel.stand.folgen
static func wert(k:String)->int:return int((_d().wert as Dictionary).get(k,0))
static func hat(k:String)->bool:return bool((_d().merk as Dictionary).get(k,false))
static func merke(k:String,ja:=true)->void:_d().merk[k]=ja
## Entscheidung festhalten: d={"hafen":2,"nord":-1}. Zeigt dezent, wer davon erfaehrt.
static func plus(d:Dictionary)->void:
	var t:PackedStringArray=[]
	for k:String in d:
		var n:=int(d[k]);if n==0:continue
		_d().wert[k]=clampi(wert(k)+n,-10,10);t.append(("%s merkt sich das" if NAMEN[k]!="Hafenleute" else "Die %s merken sich das")%("Die "+String(NAMEN[k]) if k in ["wache","nord"] else String(NAMEN[k])) if absi(n)>1 else "")
	var z:="";for x in t:if x!="":z=x;break
	if z!="" and Spiel.hud:Spiel.hud.hinweis(z+".",3.5)
## Anruf oder Zettel, der erst nach einer Weile kommt (Sekunden Spielzeit)
static func post(name_:String,text:String,nach:=60.0)->void:(_d().post as Array).append([name_,text,float(Spiel.stand.zeit)+nach])
static func preis(p:int)->int:return maxi(1,roundi(p*(Spiel.spieler.koennen.preis() if Spiel.spieler else 1.0)*(.75 if wert("hafen")>=5 or hat("ende_hafen") else (1.25 if wert("hafen")<=-4 or hat("ende_nord") else 1.0))*(1.12 if hat("bm_harms") else (.92 if hat("bm_rival") or hat("bm_selbst") else 1.0))))
## Faktor auf die Zeit, nach der die Wache die Suche aufgibt
static func frist()->float:return (Spiel.spieler.koennen.frist() if Spiel.spieler else 1.0)*_frist()
static func _frist()->float:return .6 if hat("ende_wache") else (.75 if wert("wache")>=5 else (1.35 if wert("wache")<=-4 else 1.0))
func _process(dt:float)->void:
	var s:=Spiel.spieler;if not Spiel.laeuft or s==null or Spiel.auftraege.aktiv or Spiel.in_gespraech or get_tree().paused:return
	_t-=dt
	if _t<=0.0:
		_t=1.0;_post();_tageslohn()
	_auflauern(dt)
func _post()->void:
	var l:Array=_d().post;if l.is_empty() or Spiel.fahndung>0 or Spiel.spieler.z in [Spieler.Z.KO,Spieler.Z.KLETTERN]:return
	for i in l.size():
		if float(l[i][2])>float(Spiel.stand.zeit):continue
		var x:Array=l[i];l.remove_at(i);Ton.spiele("telefon" if Ton.hat("telefon") else "klingel",-9.0);Spiel.auftraege.rede([[x[0],x[1]]]);return
func _tageslohn()->void:
	if _tag<0:_tag=Zeit.tag
	if Zeit.tag==_tag:return
	_tag=Zeit.tag;var n:=0
	if hat("ende_hafen"):n+=45
	if hat("ende_nord"):n+=170 if hat("boss") else 110
	if hat("anteil_fisch"):n+=15
	if hat("bm_selbst"):n+=60
	if hat("hafenmeister"):n+=45
	n+=Besitz.tageslohn()
	if n>0:Spiel.spieler.geld+=n;Ton.spiele("kasse",-8.0);Spiel.hud.hinweis("Tageseinnahmen: +%d Taler"%n,4.0)
## Wer sich die Nordlinie zum Feind macht, bekommt Besuch
func _auflauern(dt:float)->void:
	for i in range(bande.size()-1,-1,-1):
		var g:=bande[i]
		if not is_instance_valid(g):bande.remove_at(i);continue
		var d:=g.global_position.distance_to(Spiel.spieler.global_position)
		if d>75.0 or (g.ko and d>38.0):bande.remove_at(i);g.queue_free()
	if wert("nord")>-3 or hat("ende_hafen") or hat("ende_wache") or int(Spiel.stand.auftrag)<8:return
	_lauer-=dt;var s:=Spiel.spieler
	if _lauer>0.0 or not bande.is_empty() or Spiel.fahndung>0 or s.z!=Spieler.Z.FREI or not Spiel.welt.raum_bei(s.global_position).is_empty() or s.leben<45.0:return
	_lauer=randf_range(240.0,420.0);var n:=0;var zahl:=2 if wert("hafen")>=4 else 3
	for i in Spiel.netz.gehn.size():
		var k:=Spiel.netz.gehn[i];var d:=k.distance_to(s.global_position)
		if d<20.0 or d>48.0 or Spiel.verkehr._sichtbar(k,60.0):continue
		var g:=Gegner.neu(["Male_Adult_09","Construction_Male_07","Male_Adult_11","Delivery_Male_01"][randi()%4],"schlaeger",62.0);Spiel.welt.add_child(g);g.setze(Spiel.boden(k.x+randf_range(-1,1),k.z+randf_range(-1,1))+Vector3.UP*.05,0.0);g.heim=Vector3.INF;g.letzte=s.global_position;g.a=Gegner.A.KAMPF;g.sicht_t=.5;bande.append(g);n+=1
		if n>=zahl:break
	if n>0:Spiel.ruf(bande[0],["Schöne Grüße von Vesna!","Die Chefin vergisst nichts.","Du hättest unterschreiben sollen."].pick_random(),3.0);Ton.musik("kampf",.6);_warte_kampf()
func _warte_kampf()->void:
	while bande.any(func(g):return is_instance_valid(g) and not g.ko and g.a==Gegner.A.KAMPF):await get_tree().create_timer(1.0,false).timeout
	if Ton.musik_jetzt=="kampf" and not Spiel.auftraege.aktiv:Ton.musik("",2.5)
func leeren()->void:
	for g in bande:if is_instance_valid(g):g.queue_free()
	bande.clear();_lauer=150.0;_tag=-1
## Was die Leute auf der Strasse ueber die Entscheidungen sagen
const GEREDE:=[["hauke_feuer",["Hauke war oben im Turm! Hauke! Der sonst nicht mal in den ersten Stock geht!"]],["zeile_frauke",["Mittags bei Frauke riecht es nach Kartoffeln und Kindern. Schön ist das."]],["zeile_rat",["Der Stadtrat ist zurückgetreten. Meine Frau hat ihm Kuchen gebracht. So sind wir hier."]],["glocke_kai",["Hörst du die Glocke am Kai? Bei jedem Schiff einmal. Ich zähle immer mit."]],["glocke_turm",["Abends läutet es jetzt oben im Turm. Dann weiß ich: Alle da."]],["tietje_freund",["Dich habe ich im Streifenwagen gesehen! Vorne! Ist das eine gute oder eine schlechte Nachricht?"]],["bm_selbst",["Moin, Bürgermeister! Oder sagt man da jetzt Euer Bleistift?","Mein Gully klappert. Ich sage es nur, weil du jetzt zuständig bist.","Dass wir dich gewählt haben … war gar nicht so schlecht."]],["bm_pohl",["Der neue Bürgermeister hat mir persönlich einen Brief gebracht. Zu Fuß!","Pohl regiert. Alles wird eingetragen. Alles."]],["bm_harms",["Harms hält Kurs. Ich halte lieber den Mund.","Neue Laternensteuer. Pro Laterne. Auch für die, die nicht brennen."]],["bm_rival",["Endlich jemand im Rathaus, der grüßt.","Im Rathaus brennt abends Licht. Und zwar zum Arbeiten!"]],["schiff_gerettet",["Dreißig Leute auf der Nordstern, und alle sind zum Frühstück geblieben!","Das Feuer in der Sturmnacht … ich habe geweint. Es war aber auch windig."]],["schiff_verloren",["Die Nordstern liegt noch auf den Steinen. Die Kinder spielen Pirat.","Alle gerettet, ja. Aber die Akten. So ein Zufall, die Akten."]],["harms_gefasst",["Harms hat in der Zelle eine Hausordnung geschrieben. Für die anderen."]],["jonte_feuer",["Dein Onkel sitzt wieder oben im Turm. Man schläft gleich besser."]],["dekret_freitag",["Freitag, vier Uhr, Feierabend! Beste Erfindung seit dem Haken!"]],["dekret_bank",["Auf der neuen Bank am Kai lassen alle zwei Plätze frei. Von allein."]],["kand_selbst",["Ich habe dich gewählt. Also fast. Mein Stift war leer."]],
	["log_inken",["Ein zweites Licht, stand in der Zeitung. Wer macht denn so was?"]],["streik",["Der Hafen steht still! Ich höre zum ersten Mal die Möwen richtig.","Jette sagt, sie bleiben sitzen, bis gezahlt wird. Mit Klappstühlen!"]],["verhandelt",["Drei Wochen Lohn hat Rolvering gezahlt. Den Rest hat er versprochen. Er verspricht so schön."]],["boss",["Neue Leitung am Kontor. Kommt von hier! … Macht das besser oder schlechter?","Guten Tag, Chef. Also, falls ich das sagen soll."]],["umkehr",["Erst rein, dann raus, dann alle verhaften lassen. Verstehe einer Mika Reents.","Dass du Tietje geholt hast, am Ende … gut gemacht. Spät. Aber gut."]],["stang_waechter",["Weißt du, wer jetzt Nachtwächter ist? Stang! Ich habe extra leise gegähnt."]],["gewinn_turm",["Die neue Linse! Man sieht sie bis Dänemark. Sagt mein Schwager. Der war noch nie da."]],["gewinn_lohn",["Sechs Wochen Lohn! Ich habe mir einen zweiten Schuh gekauft."]],["gewinn_stein",["Warst du schon am Stein? Da stehen jetzt immer Blumen. Niemand weiß, von wem."]],["falscher_name",["Die Wache hat den Falschen verdächtigt! Auf wessen Tipp wohl …"]],
	["ende_hafen",["Halle 7 gehört jetzt uns allen. Mir auch. Ein Brett, glaube ich.","Seit die Genossenschaft läuft, kostet der Fisch wieder, was er kosten soll.","Du bist doch die Person mit Halle 7! Mein Cousin arbeitet jetzt da."]],
	["ende_nord",["Nicht so laut. Die von der Nordlinie hören mit.","Früher Rolvering, jetzt Rolvering. Nur die Frisur ist besser.","Ich sag nichts. Und das hast du nicht von mir."]],
	["ende_wache",["Dass die Wache mal was wacht! Ich habe es im Kalender eingekreist.","Tietje ist jetzt Wachführerin. Wurde Zeit.","Angeblich stehen jetzt sogar Anzeigen gegen Bekannt in den Akten."]],
	["jonte_bloss",["Dass Jonte Geld genommen hat … Ich kann es immer noch nicht glauben.","Der Bote hat alles gedruckt. Der arme Jonte. Oder der reiche."]],
	["cafe_gerettet",["Du warst das im Rauch, oder? Birte erzählt es jedem.","Bei Lönn riecht es noch nach Feuer. Aber der Kaffee ist stärker."]],["cafe_zu",["Kein Kaffee bei Birte. Ich weiß gar nicht, wohin mit mir.","Ausgebrannt. Und keiner will was gesehen haben."]],
	["pakt",["Man sieht dich oft am Kontor. Nur so. Fällt mir auf.","Neue Freunde, was? Teure Schuhe haben die."]],["h_nein",["Du hast der Rolvering abgesagt? Einfach so? Respekt.","Frauke hat ein Schild gemalt: Kein Fußbreit. Mit ß. Hat lange gedauert."]]]
static func gerede()->Array:
	var o:=[];for x in GEREDE:if hat(x[0]):o.append_array(x[1])
	return o
