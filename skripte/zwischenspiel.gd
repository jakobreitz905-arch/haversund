class_name Zwischenspiel extends Kapitel
## Drei Zwischenspiele im ersten Teil, deren Ausgang die Nachtschicht und die Sturmnacht veraendert, und zu jedem der drei Enden ein eigenes Nachspiel
const MODELL_Z:={"Bürodiener Pohl":"Business_Male_06","Jette Brandt":"Construction_Female_01","Kranführer Uwe":"Construction_Male_06","Stauer Fiete":"Construction_Male_08"}
const LISTE_Z:=[
	{"id":"z1","haupt":true,"name":"Freitags um vier","wer":"Bürodiener Pohl","modell":"Business_Male_06","ort":[24.0,-71.0,3.14],"wo":"am Rathausplatz","von":7,"bis":21,"anim":"nervoes","ruf":["Verzeihung! Sie sehen aus, als könnten Sie laufen!","Mein Knie! Und es ist gleich vier!"],"lohn":15,"ruhm":1,"ab":2,"bis_auftrag":3},
	{"id":"z2","haupt":true,"name":"Stillstand","wer":"Jette Brandt","modell":"Construction_Female_01","ort":[232.0,193.5,1.57],"wo":"an der Hafenstraße","von":0,"bis":24,"anim":"reden_eifrig","ruf":["Sechs Wochen kein Lohn! Sechs!","Du! Reents! Dein Onkel hätte hier mitgemacht!"],"lohn":30,"ruhm":3,"ab":4,"bis_auftrag":7},
	{"id":"z3","haupt":true,"name":"Schwarz, sagt er","wer":"Kapitän Bohlen","modell":"Pilot_Male_03","ort":[-74.0,186.6,0.0],"wo":"am Kai","von":0,"bis":24,"anim":"umsehen","ruf":["Nicht umdrehen. … Gut, dann eben umdrehen.","Reents? Leise. Ich bin gar nicht hier."],"lohn":25,"ruhm":0,"ab":6,"bis_auftrag":7},
	{"id":"e1","haupt":true,"name":"Erster Arbeitstag","wer":"Jette Brandt","modell":"Construction_Female_01","ort":[254.0,192.5,3.14],"wo":"vor dem Frachthafen","von":6,"bis":22,"anim":"reden_eifrig","ruf":["Chef! Also, Mit-Chef! Wir haben einen Auftrag!","Drei Lieferungen, ein Wagen, null Ahnung. Komm!"],"lohn":90,"ruhm":3,"ab":8,"nach":["h7"],"wenn":["ende_hafen"],"meldung":"GENOSSENSCHAFT LIEFERT PÜNKTLICH: STADT VERWIRRT"},
	{"id":"e2","haupt":true,"name":"Der letzte Umschlag","wer":"Wachtmeisterin Tietje","modell":"Police_Female_02","ort":[234.6,-95.5,-1.57],"wo":"vor der Stadtwache","von":0,"bis":24,"anim":"warten","ruf":["Reents! Es gibt noch einen!","Jemand kassiert weiter. In meinem Haus!"],"lohn":90,"ruhm":3,"ab":8,"nach":["h7"],"wenn":["ende_wache"]},
	{"id":"e3","haupt":true,"name":"Stuhl mit Aussicht","wer":"Vesna Rolvering","modell":"Business_Female_02","ort":[70.5,173.9,3.14],"wo":"vor dem Kontor","von":0,"bis":24,"anim":"warten","ruf":["Reents. Es gibt Rückstände.","Ihr Stuhl ist bestellt. Verdienen Sie ihn sich."],"lohn":60,"ruhm":0,"ab":8,"nach":["h7"],"wenn":["ende_nord"]}]
func strasse(x:float,z:float)->Vector3:var e:=Spiel.netz.naechste_spur(b(x,z));return Verkehr.punkt(Spiel.netz.spuren[e[0]].p,e[1])
# ==== Freitags um vier (nach Auftrag 2) =======================================
func q_z1(po:Passant)->int:
	if not await a.gespraech(po,[["Bürodiener Pohl","Jeden Freitag um vier trage ich einen Umschlag vom Kontor zur Stadtwache. Seit elf Jahren. Und heute streikt mein Knie."],[ICH,"Was ist drin?"],["Bürodiener Pohl","Das frage ich seit elf Jahren nicht. Deshalb habe ich die Stelle noch."],["Bürodiener Pohl","Herr Janssen persönlich. Nicht knicken, nicht schütteln, nicht nachdenken."]]):return 0
	Ton.spiele("papier",-6.0);if not await a.zettel("Der Umschlag","Kontor Rolvering\nAn F. Janssen, persönlich.\n\nEr ist nicht zugeklebt. Nur eingesteckt.\nDrei Zwanziger und ein Zettel:\n«Dienstag bleibt es dunkel.»"):return 0
	var w:=await a.wahl("Ein Umschlag für den Wachführer.",["Abliefern und Gesichter merken","Zu Inken bringen. Das gehört in die Zeitung","Sechzig Taler. Pohl fragt ja nie"]);if w<0:return 0
	match w:
		0:
			a.offen.append("wache");var ja:=a.person("Wachführer Janssen",Spiel.ort("wache","theke")+Vector3(1.2,0,1.6),PI*.5,"stehen1",true)
			if not await a.sprich("Bring den Umschlag zur Stadtwache",ja,[["Wachführer Janssen","Wo ist Pohl?"],[ICH,"Knie."],["Wachführer Janssen","Aha. Und Sie sind …?"],[ICH,"Jemand, der nichts fragt."],["Wachführer Janssen","Solche Leute kann man brauchen. Ich sage den Jungs im Hafen, dass Sie in Ordnung sind."]]):return 0
			Folgen.merke("umschlag_treu");Folgen.plus({"nord":1,"wache":1});h().hinweis("Die Wachen am Frachthafen kennen jetzt dein Gesicht.",5.0)
		1:
			a.offen.append("bote");var ik:=a.person("Inken Sörgel",Spiel.ort("bote","schreibtisch"),4.71,"stehen1",true)
			if not await a.sprich("Bring den Umschlag zu Inken",ik,[["Inken Sörgel","«Dienstag bleibt es dunkel.» Mika, das ist keine Notiz, das ist ein Fahrplan."],[ICH,"Druckst du es?"],["Inken Sörgel","Ich fotografiere es. Und dann klebst du ihn wieder zu und Pohl bringt ihn hin. Wenn die merken, dass wir es wissen, bleibt es nie wieder dunkel."]]):return 0
			Folgen.merke("umschlag_inken");Folgen.plus({"presse":2});Spiel.meldung("WAS KOSTET EIN DUNKLER TURM? DER BOTE RECHNET NACH")
		2:
			s().geld+=60;Ton.spiele("kasse",-4.0);Folgen.merke("umschlag_weg");Folgen.plus({"nord":-1,"hafen":-1});Folgen.post("Bürodiener Pohl","Hier Pohl. Es fehlte ein Umschlag, sagen sie. Ich trage jetzt keine Umschläge mehr. Ich trage jetzt gar nichts mehr. … Meinem Knie geht es besser. Danke der Nachfrage.",90.0)
	return 1
# ==== Stillstand (nach Auftrag 4) =============================================
func q_z2(je_:Passant)->int:
	if not await a.gespraech(je_,[["Jette Brandt","Sechs Wochen kein Lohn, und nachts laden wir Kisten, über die wir nicht reden dürfen. Morgen steht hier alles still. Wenn alle mitmachen."],[ICH,"Und wenn nicht?"],["Jette Brandt","Dann stehe ich allein still. Das sieht dann aus wie Pause."],["Jette Brandt","Uwe und Fiete wackeln noch. Auf mich hören sie nicht, ich bin nur die Vorarbeiterin. Red du mit ihnen."]]):return 0
	var dabei:=0;var mit:=[false,false]
	var uw:=a.person("Kranführer Uwe",b(214.0,190.5),1.57,"warten")
	if not await a.sprich("Rede mit Kranführer Uwe",uw,[["Kranführer Uwe","Streik? Ich habe drei Kinder und einen Kredit auf ein Boot, das nicht schwimmt."]]):return 0
	var w:=await a.wahl("Was sagst du Uwe?",["Rolvering verlässt sich darauf, dass du Angst hast","Dann sei eben feige","Deine Kinder essen auch keinen versprochenen Lohn"]);if w<0:return 0
	if w==1:if not await a.gespraech(uw,[["Kranführer Uwe","Feige? Ich hänge jeden Tag dreißig Meter über dem Wasser. Geh mir aus der Sonne."]]):return 0
	if w!=1:
		dabei+=1;mit[0]=true;if not await a.gespraech(uw,[["Kranführer Uwe","… Meine Frau sagt das auch. Nur lauter. Gut. Der Kran bleibt unten."]]):return 0
	var fi:=a.person("Stauer Fiete",b(196.0,190.5),1.57,"warten")
	if not await a.sprich("Rede mit Stauer Fiete",fi,[["Stauer Fiete","Ich bin nicht gegen Streik. Ich bin nur dagegen, dass man mir danach die Finger bricht. Das haben die nämlich gesagt. Mit Zeigen."]]):return 0
	w=await a.wahl("Was sagst du Fiete?",["Heute Abend stehe ich neben dir","Finger wachsen nach","Wer war das? Beschreib ihn mir"]);if w<0:return 0
	if w==1:if not await a.gespraech(fi,[["Stauer Fiete","Tun sie nicht. Ich habe das nachgelesen."]]):return 0
	if w!=1:
		dabei+=1;mit[1]=true;if not await a.gespraech(fi,[["Stauer Fiete","Der mit der gelben Weste und zwei Kleiderschränke. … Na gut. Aber du stehst links. Rechts höre ich schlecht."]]):return 0
	Spiel.fahndung_aus=true;if not await a.zeitsprung(20.3,"20:18 Uhr, das Tor bleibt zu",b(232,191.5),PI):return 0
	var j2:=a.person("Jette Brandt",b(235,192.5),PI,"nervoes");for i in 2:if mit[i]:a.person(["Kranführer Uwe","Stauer Fiete"][i],b(229.0-i*2.0,193.0),PI,"nervoes")
	if not await a.rede([["Jette Brandt",["Wir sind zu zweit. Ich habe mir das voller vorgestellt.","Zu dritt! Das ist fast eine Gewerkschaft.","Alle da! Mit Thermoskanne! Jetzt können sie kommen."][dabei]]]):return 0
	Ton.musik("kampf");var l:=[];var zahl:=5-dabei
	for i in zahl:l.append(a.gegner(["Male_Adult_09","Construction_Male_07","Delivery_Male_01","Male_Adult_11","Construction_Male_03"][i],206-i*1.6,188.5+(i%3)*1.7,-1.57,"schlaeger",62.0))
	_treffer(l);if dabei<2:h().hinweis("Weniger Leute am Tor, mehr Schläger davor.",4.0)
	if not await a.besiege("Halte das Tor",l):return 0
	Ton.musik("");if not await a.sprich("Rede mit Jette",j2,[["Jette Brandt","Die kommen wieder. Aber heute nicht. Rolvering hat angerufen. Er bietet drei Wochen Lohn, sofort, wenn morgen gearbeitet wird."],[ICH,"Und die anderen drei?"],["Jette Brandt","„Später.“ Er hat das Wort sehr schön ausgesprochen."]]):return 0
	w=await a.wahl("Jette fragt dich. Alle schauen.",["Kein Finger rührt sich, bis alles bezahlt ist","Nehmt die drei Wochen. Kinder essen heute"]);if w<0:return 0
	if w==0:Folgen.merke("streik");Folgen.plus({"hafen":3,"nord":-2});Spiel.meldung("FRACHTHAFEN STEHT STILL: „WIR MACHEN PAUSE, BIS JEMAND ZAHLT“");Spiel.ruf(j2,"Ihr habt es gehört! Hinsetzen!",3.0)
	else:Folgen.merke("verhandelt");Folgen.plus({"hafen":1,"nord":1});s().geld+=20;Spiel.meldung("LOHN IM HAFEN: DREI WOCHEN GEZAHLT, DREI WOCHEN VERSPROCHEN");Spiel.ruf(j2,"Drei Wochen. Besser als eine Rede.",3.0)
	return 1
# ==== Schwarz, sagt er (nach Auftrag 6) =======================================
func q_z3(bo:Passant)->int:
	if not await a.gespraech(bo,[["Kapitän Bohlen","Ich fahre die Aldebaran. Schauen Sie nicht so, jemand muss es ja tun."],[ICH,"Sie waren in der Nacht dabei."],["Kapitän Bohlen","Ich war dabei. Und danach war ich noch woanders dabei. … Ich brauche Verbandszeug und Kaffee. Für einen Freund. Ich selbst werde beobachtet."],[ICH,"Was für ein Freund?"],["Kapitän Bohlen","Einer mit Fieber. Und mit Meinungen."]]):return 0
	a.offen.append("schiff");Spiel.leute.immer.append("schiff");var q:=await a.tresen("Hol Verbandszeug bei Quast","schiff");if q==null:return 0
	if not await a.gespraech(q,[["Herr Quast","Verbandszeug? Schon wieder? Der Kapitän Bohlen kauft hier seit Wochen Mullbinden. Und Kaffee. Schwarz."],[ICH,"Seit wie vielen Wochen genau?"],["Herr Quast","Seit … Moment. Seit dem Unglück. Komisch, nicht?"]]):return 0
	var o:=await a.wahl("Bohlen versteckt jemanden. Seit der Nacht des Unglücks.",["Das Paket hinbringen und nicht fragen","Bohlen zur Rede stellen","Der Stadtwache Bescheid geben"]);if o<0:return 0
	match o:
		0:
			if not await a.nimm("Leg das Paket am Waldrand ab, wo Bohlen gesagt hat",b(30.0,-318.0),"Paket ablegen",2.4,{"hoch":.8}):return 0
			s().fig.tu("aufheben",1.0);if not await a.zettel("Ein Zettel unter einem Stein","Danke. Er sagt, der Kaffee ist zu dünn.\nEr sagt auch, er trinkt ihn schwarz.\nIch habe zwei Löffel Zucker hineingetan. Er hat nichts gemerkt.\n\nB."):return 0
			if not await a.rede([[ICH,"Schwarz. Zwei Löffel. … Das kann nicht sein."]]):return 0
			Folgen.merke("bohlen_hilft");Folgen.plus({"hafen":1})
		1:
			if not await a.sprich("Stell Bohlen am Kai zur Rede",bo,[[ICH,"Seit dem Unglück kaufen Sie Mullbinden. Wer ist es?"],["Kapitän Bohlen","Wenn ich es sage, und Stang fragt Sie danach, dann müssen Sie lügen. Können Sie lügen?"],[ICH,"Nein."],["Kapitän Bohlen","Eben. Fragen Sie mich an Bord noch einmal. Wenn es so weit ist, sage ich es. Vor allen."]]):return 0
			Folgen.merke("bohlen_wort")
		2:
			a.offen.append("wache");var ja:=a.person("Wachführer Janssen",Spiel.ort("wache","theke")+Vector3(1.2,0,1.6),PI*.5,"stehen1",true)
			if not await a.sprich("Erzähl es der Stadtwache",ja,[["Wachführer Janssen","Bohlen, sagen Sie. Mullbinden, sagen Sie. … Das war sehr richtig, dass Sie damit zu mir kommen."],[ICH,"Sie schreiben gar nichts auf."],["Wachführer Janssen","Ich merke mir das. Verlassen Sie sich darauf."]]):return 0
			Folgen.merke("bohlen_verraten");Folgen.plus({"nord":1,"hafen":-1});Folgen.post("Kapitän Bohlen","Zwei Männer waren im Wald, Reents. Sie haben nichts gefunden. Diesmal. Ich frage nicht, wer geredet hat. Ich weiß es.",70.0)
	return 1
# ==== Nachspiel Genossenschaft ================================================
func q_e1(je_:Passant)->int:
	if not await a.gespraech(je_,[["Jette Brandt","Erster Auftrag der Genossenschaft! Drei Lieferungen. Fisch zum Markt, Kaffee zum Strand, und ein Grabstein zur Kirche. Bitte nicht verwechseln."],[ICH,"Wer fährt?"],["Jette Brandt","Wir haben abgestimmt. Du."],[ICH,"Ich war nicht dabei."],["Jette Brandt","Deshalb war es einstimmig."]]):return 0
	var v:=a.auto("lieferwagen",strasse(250,190),PI*.5,2);v.kraft=6400.0;v.robust=1.4;var t:=[380.0 if Einstellungen.schwer<2 else 290.0]
	var je:=func()->bool:t[0]=maxf(0.0,t[0]-(.05 if Spiel.fahndung==0 else 0.0));h().zeit_bis=t[0];return true
	for z in [["Fisch zum Markt",strasse(30,-70),"Der Fisch! Und er riecht nach Fisch! Rolvering hat immer Seife mitgeliefert."],["Kaffee zum Strand",strasse(-280,200),"Endlich Kaffee! Die Möwen haben mich schon bemitleidet."],["Grabstein zur Kirche",strasse(-60,-80),"Der ist für Eckhards Karriere, oder? Ich frage nur."]]:
		if not await fahre(v,z[0],z[1],9.0,je):return 0
		Ton.spiele("klotz",-6.0);if not await a.rede([["Kundschaft",z[2]]]):return 0
	var puenktlich:bool=t[0]>0.0;h().zeit_bis=-1.0
	if not await fahre(v,"Bring den Wagen zurück zum Frachthafen",strasse(250,190),10.0):return 0
	if s().auto:s().aussteigen(true)
	var j2:=a.person("Jette Brandt",b(254,192.5),PI,"stehen1")
	if not await a.sprich("Sag Jette Bescheid",j2,[["Jette Brandt","Pünktlich! Alle drei! Ich habe Rolverings alte Uhr verkauft, wir brauchen sie nicht mehr." if puenktlich else "Zu spät. Aber angekommen. Das ist im Hafen schon die halbe Meisterschaft."],["Jette Brandt","Und da ist noch einer. Er will sich bewerben. Als Nachtwächter. Erschrick nicht."]]):return 0
	if puenktlich:s().geld+=40
	var st:=a.person("Dierk Stang",b(258,191.5),-1.57,"stehen1")
	if not await a.sprich("Hör dir den Bewerber an",st,[["Dierk Stang","Ich kann nachts wach sein. Und Leute verschwinden lassen. Also, Leute, die da nicht hingehören. Durch Hinschauen."],[ICH,"Sie haben meinen Onkel gejagt."],["Dierk Stang","Ja. Und Sie haben mich dafür verprügelt. Zweimal. Ich finde, wir sind weiter als die meisten Kollegen."]]):return 0
	var w:=await a.wahl("Bekommt Stang die Stelle?",["Probezeit. Mit Weste, aber einer anderen","Nein. Es gibt Dinge, die wäscht kein Hafen ab"]);if w<0:return 0
	if w==0:Folgen.merke("stang_waechter");Folgen.plus({"nord":-1})
	else:Folgen.merke("stang_nein");Folgen.plus({"hafen":1})
	w=await a.wahl("Der erste Gewinn. Die Genossenschaft fragt dich zuerst.",["Das Leuchtfeuer: neue Linse, neues Schloss","Löhne. Alle sechs Wochen, rückwirkend","Ein Stein für die Männer der „Swantje Marie“"]);if w<0:return 0
	Folgen.merke(["gewinn_turm","gewinn_lohn","gewinn_stein"][w]);Folgen.plus({"hafen":2});Spiel.meldung(["LEUCHTTURM BEKOMMT NEUE LINSE: SCHIFFE GEBLENDET, ABER GLÜCKLICH","SECHS WOCHEN LOHN AUF EINMAL: KNEIPE MELDET REKORD","EIN STEIN AM KAI: DIE STADT SCHWEIGT EINE MINUTE, OHNE BEZAHLUNG"][w]);return 1
# ==== Nachspiel Stadtwache: Wer nimmt noch Umschlaege? ========================
func q_e2(ti:Passant)->int:
	if not await a.gespraech(ti,[["Wachtmeisterin Tietje","Heute früh lag wieder ein Umschlag im Fundbüro. Ohne Fund. Die Nordlinie gibt es nicht mehr, aber jemand hier kassiert weiter."],["Wachtmeisterin Tietje","Drei hatten Dienst: Brodersen, Ohlsen und Kück. Ich kann nicht gegen eigene Leute ermitteln, die merken das."],[ICH,"Ich bin nur ein besorgter Bürger."],["Wachtmeisterin Tietje","Der besorgteste, den wir haben. Drei Spuren. Bringen Sie mir einen Namen. Einen, Reents. Den richtigen."]]):return 0
	a.offen.append("wache");if not await a.nimm("Sieh dir das Dienstbuch in der Wache an",Spiel.ort("wache","theke")+Vector3(.4,.9,1.3),"Dienstbuch lesen",2.4):return 0
	Ton.spiele("papier",-6.0);if not await a.zettel("Dienstbuch, Freitagnacht","Brodersen: Streife Hafen, 22 bis 6 Uhr\nOhlsen: Innendienst, 22 bis 6 Uhr\nKück: krank ab 23 Uhr (Zahn)\n\nFundbüro aufgeschlossen: 2:10 Uhr"):return 0
	a.offen.append("kontor");if not await a.nimm("Durchsuche den alten Schreibtisch im Kontor",Spiel.ort("kontor","schreibtisch"),"Quittungen durchsehen",2.4,{"hoch":.8}):return 0
	Ton.spiele("papier",-6.0);if not await a.zettel("Quittung, letzte Woche","Erhalten: 45 Taler. Unterschrift unleserlich.\nDie Tinte ist nach rechts verwischt,\nwie bei jemandem, der mit links schreibt.\n\nAm Rand: ein Abdruck. Kaffee, runder Becher."):return 0
	a.offen.append("anker");Spiel.leute.immer.append("anker");var wi:=await a.tresen("Frag in der Kneipe „Zum trockenen Anker“ nach den dreien","anker");if wi==null:return 0
	if not await a.gespraech(wi,[["Wirt Ubbo","Die drei von der Wache? Brodersen war Freitag bis halb drei hier. Dienstlich, sagt er. Vier Bier, dienstlich."],["Wirt Ubbo","Kück lag beim Zahnarzt. Der hat bis zur Kirche geschrien."],["Wirt Ubbo","Und Ohlsen? Der hebt sein Glas immer mit links. Stößt damit jedem die Brille herunter. Netter Kerl sonst."]]):return 0
	var t2:=a.person("Wachtmeisterin Tietje",b(234.6,-95.5),-1.57,"warten")
	if not await a.sprich("Bring Tietje einen Namen",t2,[["Wachtmeisterin Tietje","Und?"]]):return 0
	var w:=await a.wahl("Wer nimmt noch Umschläge?",["Brodersen","Ohlsen","Kück"]);if w<0:return 0
	if w==1:
		Folgen.merke("ohlsen");Folgen.plus({"wache":3});Spiel.meldung("LETZTER UMSCHLAG GEFUNDEN: WACHTMEISTER OHLSEN GESTEHT MIT LINKS");s().geld+=40
		return 1 if await a.gespraech(t2,[["Wachtmeisterin Tietje","Ohlsen. Innendienst, Schlüssel zum Fundbüro, Linkshänder. … Er hat mir zum Geburtstag einen Kaktus geschenkt."],[ICH,"Das tut mir leid."],["Wachtmeisterin Tietje","Muss es nicht. Dem Kaktus geht es gut. Danke, Reents. Jetzt ist es wirklich meine Wache."]]) else 0
	Folgen.merke("falscher_name");Folgen.plus({"wache":-2,"presse":-1});Spiel.meldung("WACHE VERDÄCHTIGT DEN FALSCHEN: %s FORDERT ENTSCHULDIGUNG UND KUCHEN"%["BRODERSEN","","KÜCK"][w])
	return 2 if await a.gespraech(t2,[["Wachtmeisterin Tietje",("Brodersen saß bis halb drei in der Kneipe. Das ist peinlich, aber kein Verbrechen." if w==0 else "Kück lag beim Zahnarzt. Mit Zeugen. Die ganze Kirchgasse.")],["Wachtmeisterin Tietje","Ich habe ihn vor allen gefragt. Und der Richtige hat zugehört und gelächelt. Den kriege ich jetzt nicht mehr."]]) else 0
# ==== Nachspiel Nordlinie =====================================================
func q_e3(ve:Passant)->int:
	if not await a.gespraech(ve,[["Vesna Rolvering","Zwei Rückstände. Die Kaffeerösterei und die Fischhalle. Sie kennen die Leute. Das ist ja der Witz."],[ICH,"Und wenn sie nicht zahlen können?"],["Vesna Rolvering","Dann zahlen sie mit dem Laden. Man nennt das Stadtentwicklung."]]):return 0
	var bi:=a.person("Birte Lönn",b(3.7,104.0),1.57,"nervoes")
	if not await a.sprich("Geh zu Birte in die Ankergasse",bi,[["Birte Lönn","Ich habe dir den ersten Kaffee ausgegeben, als du hier ankamst. Erinnerst du dich?"],[ICH,"Dreißig Taler, Birte. Bis heute."],["Birte Lönn","Das sagst du sehr ruhig. Dein Onkel hat dabei wenigstens auf den Boden geschaut."]]):return 0
	var w:=await a.wahl("Birte hat zwölf Taler in der Kasse.",["Nimm die zwölf und schreib dreißig","Leg die dreißig selbst hinein","Dann eben der Laden"]);if w<0:return 0
	match w:
		0:s().geld+=12;Folgen.plus({"hafen":-1})
		1:s().geld=maxi(0,s().geld-30);Folgen.merke("birte_gedeckt");Folgen.plus({"hafen":2})
		2:Folgen.merke("birte_enteignet");Folgen.plus({"hafen":-4,"nord":1});Spiel.meldung("KAFFEERÖSTEREI LÖNN WECHSELT BESITZER: „FREIWILLIG“, SAGT DER NEUE")
	var l:=[];for x in [["Construction_Male_06",150,227],["Construction_Male_08",148,229.5],["Delivery_Male_01",152,231]]:var e:=a.gegner(x[0],x[1],x[2],-1.57,"schlaeger",64.0);e.a=Gegner.A.FEST;l.append(e)
	var fr:=a.person("Frauke",b(160,227),1.57,"reden_wut")
	if not await a.sprich("Geh zur Fischhalle",fr,[["Frauke","Du traust dich her. Mit der Hand in der Tasche und der Tasche voll Kontor."],["Frauke","Wir zahlen nicht. Und heute sind wir nicht drei. Heute sind wir alle."]]):return 0
	Ton.musik("kampf");_treffer(l);if not await a.besiege("Die Fischhalle wehrt sich",l):return 0
	Ton.musik("");if not await a.sprich("Rede mit Frauke",fr,[["Frauke","Schlag ruhig alle um. Morgen stehen hier andere. Und du stehst immer noch da. Allein."],[ICH,"…"]]):return 0
	var v2:=a.person("Vesna Rolvering",b(72.0,173.6),PI,"stehen1")
	if not await a.sprich("Geh zurück zu Vesna",v2,[["Vesna Rolvering","Nun? Ihr Stuhl steht oben. Mit Blick aufs Wasser."]]):return 0
	w=await a.wahl("Vesna wartet. Unten liegt der Hafen.",["Setzen. Der Blick ist gut","Das ist mein Stuhl. Das Kassenbuch habe ich kopiert","Tietje steht schon hinter Ihnen"]);if w<0:return 0
	match w:
		0:Folgen.merke("nord_treu");Folgen.plus({"nord":3,"hafen":-2});return 1 if await a.gespraech(v2,[["Vesna Rolvering","Ich wusste es. Wissen Sie, was das Schöne an Aussicht ist? Man sieht die Leute nur noch ganz klein."],[ICH,"Ja. Das ist das Schreckliche daran."]]) else 0
		1:
			Folgen.merke("boss");Folgen.plus({"nord":-2});Spiel.meldung("ÜBERRASCHUNG IM KONTOR: VESNA ROLVERING „AUF LÄNGERER SEEREISE“")
			return 1 if await a.gespraech(v2,[["Vesna Rolvering","Sie erpressen mich. In meinem eigenen Kontor."],[ICH,"In meinem. Seit eben. Die Fähre geht um sechs."],["Vesna Rolvering","… Eckhard hatte recht. Ihr seid wie Rost."]]) else 0
	Folgen.merke("umkehr");Folgen.merke("ende_nord",false);Folgen.plus({"wache":4,"hafen":4,"nord":-8});Spiel.meldung("SPÄTE WENDE: MIKA REENTS BRINGT NORDLINIE ZU FALL")
	a.person("Wachtmeisterin Tietje",b(70.7,174.0),PI,"stehen1")
	return 1 if await a.gespraech(v2,[["Vesna Rolvering","Sie bluffen."],["Wachtmeisterin Tietje","Tut Mika nicht. Kann Mika gar nicht. Hände auf den Rücken, bitte.",ICH],[ICH,"Es hat gedauert. Aber der Weg vom Kontor zum Kai ist kürzer, als ich dachte."]]) else 0
