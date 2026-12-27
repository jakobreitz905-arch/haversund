class_name Kapitel extends Nebenakte
## Zweiter Teil der Geschichte: "Stille Teilhaber". Nach der Sturmnacht ist die Reihenfolge frei. Jedes Kapitel haengt davon ab, was vorher entschieden wurde,
## und auch ein Fehlschlag geht weiter (Rueckgabe 2), statt neu zu laden. wenn/ohne: noetige und verbotene Entscheidungen, siehe folgen.gd
const MODELL_H:={"Vesna Rolvering":"Business_Female_02","Siggi":"Male_Adult_11","Dr. Harms":"Business_Male_02","Friedo Janssen":"Male_Adult_08","Lkw-Fahrer":"Construction_Male_03","Lehrling Malte":"Chef_Female_01"}
const LISTE_H:=[
	{"id":"h1","haupt":true,"name":"Die Schwester","wer":"Inken Sörgel","modell":"Female_Adult_14","ort":[-3.6,128.5,-1.57],"wo":"vor dem Boten, Ankergasse","von":0,"bis":24,"anim":"notiz","ruf":["Mika! Ein Rolvering kommt selten allein!","Du glaubst nicht, wer heute früh von der Fähre gestiegen ist."],"lohn":20,"ruhm":0,"ab":8},
	{"id":"h2a","haupt":true,"name":"Schwarze Ladung","wer":"Vesna Rolvering","modell":"Business_Female_02","ort":[70.5,173.9,3.14],"wo":"vor dem Kontor","von":0,"bis":24,"anim":"warten","ruf":["Pünktlich. Das gefällt mir.","Reents. Ich habe Arbeit."],"lohn":0,"ruhm":0,"ab":8,"nach":["h1"],"wenn":["pakt"]},
	{"id":"h2b","haupt":true,"name":"Kein Fußbreit","wer":"Frauke","modell":"Female_Adult_13","ort":[166.0,226.0,0.0],"wo":"vor der Fischhalle","von":0,"bis":24,"anim":"nervoes","ruf":["Mika! Die kommen heute Nacht!","Wir weichen nicht. Kein Fußbreit!"],"lohn":40,"ruhm":4,"ab":8,"nach":["h1"],"wenn":["h_nein"],"meldung":"FISCHHALLE BLEIBT FISCHHALLE: NÄCHTLICHER BESUCH ABGEWIESEN"},
	{"id":"h3","haupt":true,"name":"Der Zeuge","wer":"Wachtmeisterin Tietje","modell":"Police_Female_02","ort":[234.6,-95.5,-1.57],"wo":"vor der Stadtwache","von":0,"bis":24,"anim":"warten","ruf":["Reents! Haben Sie einen Moment? Und einen Führerschein?","Ich brauche jemanden, der schnell fährt und wenig fragt."],"lohn":70,"ruhm":2,"ab":8,"nach":["h1"]},
	{"id":"h4","haupt":true,"name":"Das Kassenbuch","wer":"Inken Sörgel","modell":"Female_Adult_14","ort":[-3.6,128.5,-1.57],"wo":"vor dem Boten, Ankergasse","von":0,"bis":24,"anim":"notiz","ruf":["Mika! Es gibt ein Kassenbuch!","Psst. Hast du heute Nacht was vor?"],"lohn":40,"ruhm":0,"ab":8,"nach":["h3"]},
	{"id":"h5","haupt":true,"name":"Zwei Löffel Zucker","wer":"Jonte","modell":"Male_Adult_05","ort":[-109.0,187.0,0.0],"wo":"am Kai beim Bootshaus","von":0,"bis":24,"anim":"stehen1","ruf":["Setz dich, Mika. Ich muss dir was sagen.","Du hast es gelesen. Ich sehe es dir an."],"lohn":0,"ruhm":0,"ab":8,"nach":["h4"]},
	{"id":"h6","haupt":true,"name":"Rauch über der Ankergasse","wer":"Birte Lönn","modell":"Female_Adult_09","ort":[3.7,104.0,1.57],"wo":"Ankergasse","von":0,"bis":24,"anim":"nervoes","ruf":["Feuer! Hilfe! Da sind noch Leute drin!","Mika! Mein Café!"],"lohn":0,"ruhm":0,"ab":8,"nach":["h4"]},
	{"id":"h7","haupt":true,"name":"Stille Teilhaber","wer":"Hauke Tamms","modell":"Gardener_Male_01","ort":[-104.0,187.0,0.0],"wo":"an der Kaimauer","von":0,"bis":24,"anim":"umsehen","ruf":["Morgen wird Halle 7 versteigert. Heute Nacht wird entschieden.","Alle warten auf dich, Mika."],"lohn":150,"ruhm":0,"ab":8,"nach":["h5","h6"]}]
func h()->Hud:return Spiel.hud
func _treffer(l:Array)->void:for e in l:if is_instance_valid(e):e.a=Gegner.A.RUHE;e.letzte=s().global_position;e.alarm(false)
## Schlaegertrupp im Auto, der den Spieler jagt, rammt und schiesst
func _verfolger(p:Vector3,tempo:=20.0)->Streifenwagen:
	var v:=Spiel.netz.naechste_spur(p);var q:PackedVector3Array=Spiel.netz.spuren[v[0]].p;var o:=Verkehr.punkt(q,v[1]);var r:=Verkehr.punkt(q,float(v[1])+2.0)-o
	var f:=a.auto("limousine",o,atan2(-r.x,-r.z),4);f.remove_meta("auftrag");f.v_max=36.0;f.kraft=6900.0;f.licht_an=true;f.setz_hinein(Figur.neu("Male_Adult_09"),0);f.setz_hinein(Figur.neu("Construction_Male_07"),1);var k:=Streifenwagen.neu(f);k.ziel=s();k.tempo=tempo;k.wild=true;return k
# ==== 1 Die Schwester =========================================================
func q_h1(ik:Passant)->int:
	# Was am Ende der Sturmnacht mit den Papieren geschah, zaehlt jetzt
	if not Folgen.hat("teil2"):Folgen.merke("teil2");Folgen.plus({"presse":2} if int(Spiel.stand.get("ende",0))==1 else {"wache":2})
	if not await a.gespraech(ik,[["Inken Sörgel","Eckhard Rolvering sitzt. Und heute früh steigt seine Schwester von der Fähre. Vesna. Zwei Koffer, drei Anwälte."],[ICH,"Er hatte eine Schwester?"],["Inken Sörgel","Er hatte vor allem Schulden. Sie hat sie alle gekauft. Kontor, Frachthafen, Halle 7: gehört jetzt der Nordlinie. Also ihr."],["Inken Sörgel","Und sie fragt nach dir. Mit Namen. Mit beiden."],[ICH,"Dann gehe ich mal Guten Tag sagen."]]):return 0
	a.offen.append("kontor");Spiel.leute.gesperrt.append("kontor");var ve:=a.person("Vesna Rolvering",Spiel.ort("kontor","schreibtisch"),3.12,"stehen1",true)
	if not await a.sprich("Geh ins Kontor und sprich mit Vesna Rolvering",ve,[["Vesna Rolvering","Mika Reents. Sie haben meinen Bruder von der Straße gedrängt. Mit einem Kombi."],[ICH,"Der zweite Gang klemmte."],["Vesna Rolvering","Eckhard war ein Dieb mit Briefkopf. Ich bin etwas anderes. Ich will, dass dieser Hafen Geld verdient. Mit richtigen Rechnungen. Meistens."],["Vesna Rolvering","Diese Stadt vertraut Ihnen. Das ist mehr wert als jede Halle. Arbeiten Sie für mich."],[ICH,"Und wenn nicht?"],["Vesna Rolvering","Dann werden wir beide sehr viel zu tun haben."]]):return 0
	var w:=await a.wahl("Was antwortest du Vesna?",["Ich arbeite nicht für Rolverings. Keinen von euch.","Abgemacht. Was zahlen Sie?","Abgemacht. (Und danach erzählst du es Tietje)"]);if w<0:return 0
	match w:
		0:
			Folgen.merke("h_nein");Folgen.plus({"hafen":2,"nord":-2})
			if not await a.gespraech(ve,[["Vesna Rolvering","Schade. Mein Bruder mochte Gegner. Ich finde sie nur teuer."],["Vesna Rolvering","Die Tür ist dort, wo sie vorhin auch war."]]):return 0
			var l:=[a.gegner("Construction_Male_07",70,178.5,0.0,"schlaeger",70.0),a.gegner("Male_Adult_09",78,178.8,0.0,"schlaeger",70.0)];for e in l:e.a=Gegner.A.FEST
			if not await a.gehe("Verlass das Kontor",b(74.5,176.6),2.2):return 0
			if not await a.rede([["Schläger","Die Chefin sagt, du sollst den Heimweg genießen."]]):return 0
			Ton.musik("kampf");_treffer(l);if not await a.besiege("Schüttel Vesnas Leute ab",l):return 0
			Ton.musik("");Folgen.post("Frauke","Mika? Frauke hier. Halb Haversund weiß schon, dass du ihr abgesagt hast. Die andere Hälfte ist schwerhörig. Komm zur Fischhalle, wir brauchen dich.",35.0)
		1:
			Folgen.merke("pakt");Folgen.plus({"nord":3,"hafen":-1});s().geld+=80;Ton.spiele("kasse",-4.0);h().hinweis("Vorschuss: +80 Taler",3.0)
			if not await a.gespraech(ve,[["Vesna Rolvering","Achtzig sofort, der Rest nach Leistung. Willkommen bei der Nordlinie."],[ICH,"Ich unterschreibe nichts."],["Vesna Rolvering","Kluge Leute tun das nie."]]):return 0
			Folgen.post("Hauke Tamms","Hauke hier. Sag mir, dass das nicht stimmt mit dir und dem Kontor. … Du sagst ja gar nichts. Na dann.",50.0)
		2:
			Folgen.merke("pakt");Folgen.merke("doppel");Folgen.plus({"nord":1});s().geld+=80;Ton.spiele("kasse",-4.0)
			if not await a.gespraech(ve,[["Vesna Rolvering","So schnell? Entweder sind Sie vernünftig oder ein schlechter Lügner."],[ICH,"Beides kommt vor."]]):return 0
			var ti:=a.person("Wachtmeisterin Tietje",b(30,-72),0.0,"warten")
			if not await a.sprich("Triff Tietje unauffällig am Rathaus",ti,[["Wachtmeisterin Tietje","Sie wollen also für sie arbeiten. Und für mich."],[ICH,"Für Haversund. Sie beide sind nur die Umstände."],["Wachtmeisterin Tietje","Wenn das auffliegt, kann ich Sie nicht schützen. Ich kann ja kaum mein Frühstück schützen."],["Wachtmeisterin Tietje","Merken Sie sich alles. Wege, Namen, Uhrzeiten."]]):return 0
			Folgen.plus({"wache":2})
	Spiel.leute.gesperrt.erase("kontor");return 1
# ==== 2 Schwarze Ladung (Pakt) ================================================
func q_h2a(ve:Passant)->int:
	if not await a.gespraech(ve,[["Vesna Rolvering","Im Frachthafen steht ein Lieferwagen. Er muss in den Wald, unter den Wasserturm. Unbeschädigt."],[ICH,"Was ist drin?"],["Vesna Rolvering","Fischmehl. … Das war ein Scherz. Mein Bruder hatte keinen Humor, nur Ausreden."],["Vesna Rolvering","Die Wache hat einen Tipp bekommen. Fahren Sie so, als wüssten Sie das."]]):return 0
	var v:=a.auto("lieferwagen",b(240,190),PI*.5);v.kraft=6600.0;v.robust=1.6;var los:=[false]
	var je:=func()->bool:
		if not los[0] and s().auto==v and v.global_position.distance_to(b(240,190))>90.0:
			los[0]=true;Spiel.fahndung_setzen(2);a.rede([["Funk der Stadtwache","Weißer Lieferwagen, Richtung Norden. Anhalten. Und höflich bleiben, falls es doch der Bäcker ist."]]);Ton.musik("jagd")
		return true
	if not await fahre(v,"Bring den Lieferwagen zur Waldstraße unter dem Wasserturm",b(126,-349),10.0,je):return 0
	Ton.musik("");s().aussteigen(true);var fa:=a.person("Lkw-Fahrer",b(121.5,-344.5),0.0,"warten");var zu:=v.leben>70.0
	if not await a.sprich("Übergib die Ladung",fa,[["Lkw-Fahrer","Alles da? "+("Kein Kratzer. Donnerwetter." if zu else "Der sieht ja aus, als hätte ihn einer gefaltet.")],["Lkw-Fahrer","Bernstein, erste Güte. Sag bloß, das hast du nicht gewusst."],[ICH,"Ich habe es gehofft. Falsch herum."]]):return 0
	var o:=["Abliefern, Geld nehmen, vergessen","Zwei Kisten bleiben „verschwunden“"];if Folgen.hat("doppel"):o.append("Tietje ein Zeichen geben")
	var w:=await a.wahl("Vierzig Kisten Bernstein. Was tust du?",o);if w<0:return 0
	match w:
		0:s().geld+=130 if zu else 90;Folgen.plus({"nord":2,"hafen":-2});Folgen.post("Vesna Rolvering","Saubere Arbeit, Reents. Ich gewöhne mich daran. Tun Sie das auch.",40.0)
		1:s().geld+=210;Folgen.merke("geklaut");Folgen.plus({"nord":-1});Folgen.post("Vesna Rolvering","Achtunddreißig Kisten, Reents. Ich kann zählen. Das war Ihre einzige Freifahrt.",70.0)
		2:
			if not await a.nimm("Gib Tietje das Zeichen vom Wasserturm",b(170,-289),"Taschenlampe schwenken",2.6):return 0
			Ton.spiele("nebelhorn",-10.0);if not await a.zeitsprung(fmod(Zeit.stunde+1.5,24.0),"Eine Stunde später",b(123.5,-341.5),0.0):return 0
			Folgen.merke("beweis");Folgen.plus({"wache":3,"nord":-2,"hafen":1});Spiel.meldung("BERNSTEIN AM WASSERTURM: WACHE FINDET VIERZIG KISTEN UND IHREN STOLZ");Folgen.post("Wachtmeisterin Tietje","Vierzig Kisten, Reents. Und ein Fahrer, der singt wie eine Möwe. Vesna glaubt noch an einen Zufall. Bleiben Sie dran.",50.0)
	Ton.spiele("kasse",-4.0);return 1
# ==== 2 Kein Fussbreit (Absage) ===============================================
func q_h2b(fr:Passant)->int:
	if not await a.gespraech(fr,[["Frauke","Die Nordlinie will die Fischhalle. Heute kam das Angebot. Morgen kommt der Bagger. Dazwischen kommen die Schläger."],[ICH,"Wie viele seid ihr?"],["Frauke","Hauke, ich und Malte. Malte ist siebzehn und hat Angst vor Krebsen."],[ICH,"Dann sind wir vier."]]):return 0
	Spiel.fahndung_aus=true;if not await a.zeitsprung(22.7,"22:42 Uhr, Fischhalle",b(168,226.5),0.0):return 0
	Ton.musik("spannung");var hk:=a.person("Hauke Tamms",b(174,225.6),0.0,"nervoes");var f2:=a.person("Frauke",b(163,225.6),0.0,"nervoes")
	if not await a.rede([["Hauke Tamms","Da kommt was. Ohne Licht. Wer ohne Licht kommt, bringt selten Kuchen."]]):return 0
	var l:=[]
	for x in [["Male_Adult_09",152,230],["Construction_Male_07",150,227],["Delivery_Male_01",154,233]]:l.append(a.gegner(x[0],x[1],x[2],-1.57,"schlaeger",66.0))
	Ton.musik("kampf");_treffer(l);if not await a.besiege("Haltet die Fischhalle",l):return 0
	h().hinweis("Kurz durchatmen. {kaffee} stärkt dich.",4.0);if not await a.warte(4.0):return 0
	var wg:=a.auto("lieferwagen",b(196,190),PI*.5,4);wg.licht_an=true;Ton.spiele3d("reifen",wg.global_position,0.0,1.0,90.0);l=[]
	for x in [["Male_Adult_11",188,226],["Construction_Male_03",190,229],["Male_Adult_09",186,231],["Construction_Male_07",192,232]]:l.append(a.gegner(x[0],x[1],x[2],1.57,"schlaeger",72.0))
	l[0].waffe_nehmen("brecheisen");l[0].schad_nah=11.0;_treffer(l);if not await a.besiege("Die zweite Welle!",l):return 0
	Ton.musik("");var li:=a.person("Schläger",b(184,227),-1.57,"hocken")
	if not await a.sprich("Einer ist noch wach",li,[["Schläger","Schon gut! Schon gut. Ich kriege zwölf Taler die Nacht. Dafür lasse ich mir nicht die Zähne sortieren."],[ICH,"Von Vesna?"],["Schläger","Von einem Umschlag. Den Umschlag kriegt man im Kontor."]]):return 0
	var w:=await a.wahl("Was machst du mit ihm?",["Lauf. Und richte Vesna aus: kein Fußbreit","Setz dich. Du erzählst mir alles über das Kontor","Zwölf Taler? Frauke zahlt vierzehn, und es gibt Suppe"]);if w<0:return 0
	match w:
		0:Folgen.plus({"hafen":2,"nord":-2});Spiel.ruf(li,"Mit ß. Hab ich mir gemerkt.",2.5)
		1:Folgen.merke("tipp_kontor");Folgen.plus({"hafen":1,"nord":-1});if not await a.gespraech(li,[["Schläger","Drei Wachen, nachts. Und ein Tresor hinten rechts. Der klemmt, wenn man flucht. Also nicht fluchen."]]):return 0
		2:Folgen.merke("ueberlaeufer");Folgen.plus({"hafen":2,"nord":-1});s().geld=maxi(0,s().geld-14);if not await a.gespraech(li,[["Schläger","Suppe? … Was für Suppe?"],["Frauke","Fisch."],["Schläger","Abgemacht."]]):return 0
	hk.ruhe="stehen1";f2.ruhe="stehen1";Folgen.merke("anteil_fisch");h().hinweis("Frauke beteiligt dich an der Fischhalle: jeden Tag 15 Taler",5.0);return 1
# ==== 3 Der Zeuge =============================================================
func q_h3(ti:Passant)->int:
	if not await a.gespraech(ti,[["Wachtmeisterin Tietje","Friedo Janssen will aussagen. Unser alter Wachführer. Gegen seinen Bruder im Geiste und gegen die ganze Nordlinie."],[ICH,"Und das glauben Sie ihm?"],["Wachtmeisterin Tietje","Ich glaube seiner Angst. Die Hälfte meiner Leute hat Umschläge genommen. Ich weiß nur nicht, welche Hälfte. Deshalb fahren Sie."],["Wachtmeisterin Tietje","Zum Museum am Markt. Da wartet der Richter. Er wollte es unauffällig. Er trägt einen Zylinder."]]):return 0
	Spiel.fahndung_aus=true   # im Auftrag der Wache: Tietje haelt den Ruecken frei
	var v:=a.auto("kombi",b(243,-90),PI,3);v.kraft=6900.0;v.v_max=34.0;v.robust=1.7;v.fahrgast("Male_Adult_08");var ver:Array[Streifenwagen]=[];var t:=[0.0,0];var aus:=[false]
	var je:=func()->bool:
		if s().auto!=v:return true
		t[0]+=.05
		if t[1]==0 and v.global_position.distance_to(b(243,-90))>55.0:
			t[1]=1;ver.append(_verfolger(v.global_position+v.global_basis.z*55.0,19.0));Ton.musik("jagd");a.rede([["Friedo Janssen","Hinter uns! Schwarze Limousine! Das sind die mit den Umschlägen!"]]);if s().hat_waffe("pistole"):h().hinweis("Im Auto: {auto_zielen} zielen, {auto_schuss} schießen",6.0)
		elif t[1]==1 and t[0]>26.0:t[1]=2;ver.append(_verfolger(v.global_position-v.global_basis.z*70.0,20.0));a.rede([["Friedo Janssen","Noch einer! Ich hätte Bäcker werden sollen!"]])
		return true
	# Der Umweg ist Absicht: erst nach Westen zum Wall, dann zurueck zum Markt
	if not await _fahre_weiter(v,"Fahr Janssen aus der Stadt, bis ihr allein seid",b(-238,-20),12.0,je,aus):return 0
	if not aus[0]:if not await _fahre_weiter(v,"Bring Janssen zum Museum am Marktplatz",b(-36,-8),11.0,je,aus):return 0
	Ton.musik("");for k in ver:if is_instance_valid(k) and is_instance_valid(k.auto):k.auto.steuern(0,0,true);k.queue_free()
	if aus[0]:   # Fehlschlag geht weiter
		if s().auto:s().aussteigen(true)
		Folgen.merke("janssen_klinik");Folgen.plus({"wache":-1,"nord":1});Spiel.meldung("SCHÜSSE IN DER ALTSTADT: ZEUGE SCHWER VERLETZT")
		Folgen.post("Wachtmeisterin Tietje","Janssen lebt. Aber er redet nicht mehr. Kein Wort. Bei dem Mann heißt das was. … Es war nicht Ihre Schuld, Reents. Jedenfalls nicht nur.",30.0);return 2
	if s().auto:s().aussteigen(true)
	v.leeren();var ja:=a.person("Friedo Janssen",b(-39.5,-9.5),1.57,"nervoes")
	if not await a.gespraech(ja,[["Friedo Janssen","Reents. Warten Sie. Da drin sitzt ein Richter, und danach sitze ich. Zwölf Jahre, sagt mein Anwalt. Er hat dabei gelächelt."],["Friedo Janssen","Ich habe etwas Besseres als eine Aussage. Es gibt ein Kassenbuch. Jeder Umschlag steht drin, jeder Name. Ich sage Ihnen, wo und wie der Tresor aufgeht. Und Sie haben mich nie gesehen."]]):return 0
	var w:=await a.wahl("Janssen will verschwinden.",["Du gehst da rein und sagst aus","Die Kombination. Und dann verschwinde"]);if w<0:return 0
	if w==0:
		Folgen.merke("janssen_aussage");Folgen.plus({"wache":3,"nord":-2});Spiel.meldung("EX-WACHFÜHRER PACKT AUS: „ICH HABE NICHTS GESEHEN, ABER DAS GENAU“")
		if not await a.gespraech(ja,[["Friedo Janssen","… Mein Vater war auch bei der Wache. Ein Anständiger. Vielleicht fange ich heute an. Spät ist das neue Pünktlich."]]):return 0
	else:
		Folgen.merke("janssen_weg");Folgen.merke("code");Folgen.plus({"wache":-2,"presse":1});if not await a.gespraech(ja,[["Friedo Janssen","Drei, elf, sieben. Mein Hochzeitstag. Sie hat ihn auch vergessen."],["Friedo Janssen","Danke. Ich schicke eine Karte. Ohne Absender."]]):return 0
		Folgen.post("Wachtmeisterin Tietje","Der Richter sagt, da kam niemand. Nur ein Kombi mit Einschusslöchern. Ich frage nicht, Reents. Aber ich merke es mir.",45.0)
	return 1
## Wie fahre(), aber ein zerstoerter Wagen beendet den Auftrag nicht: aus[0] wird wahr
func _fahre_weiter(v:Fahrzeug,text:String,z:Vector3,r:float,je:Callable,aus:Array)->bool:
	var drin:=-1
	while true:
		var j:=1 if s().auto==v else 0
		if j!=drin:
			drin=j
			if j==1:a._ziel(text,z,{"r":r-1.0})
			else:a._ziel("Steig in den Wagen",v,{"hoch":2.6})
		if not await a.warte(.05):return false
		if not is_instance_valid(v) or v.leben<=0.0:aus[0]=true;h().ziele=[];return true
		je.call()
		if j==1 and flach(v.global_position,z)<r and v.linear_velocity.length()<(30.0 if z.x<-200.0 else 3.0):break
	h().ziele=[];return true
# ==== 4 Das Kassenbuch ========================================================
func q_h4(ik:Passant)->int:
	var code:=Folgen.hat("code");var siggi:=Folgen.hat("siggi_frei");var tipp:=Folgen.hat("tipp_kontor")
	if not await a.gespraech(ik,[["Inken Sörgel","Ein Kassenbuch! Jeder Umschlag der letzten elf Jahre. Es liegt im Kontor, im Tresor."],[ICH,"Das klingt, als hättest du einen Plan."],["Inken Sörgel","Ich habe dich. Und eine Taschenlampe."]]+([["Inken Sörgel","Und da war ein Kerl, Siggi. Sagt, er schuldet dir was. Er lenkt zwei Wachen ab. Womit, wollte er nicht verraten. Er hatte eine Gans dabei."]] if siggi else [])):return 0
	if not await a.zeitsprung(1.7,"1:42 Uhr nachts",b(98,186),1.57):return 0
	Spiel.fahndung_aus=true;a.offen.append("kontor");Spiel.leute.gesperrt.append("kontor");Ton.musik("spannung");var gz:=[0];var wa:=[]
	for x in [["Security_Male_01",66,178.5,[[60,178.5],[88,178.5]]],["Security_Female_01",86,176.8,[[90,186],[62,186]]],["Security_Male_01",74.5,177.5,[]],["Security_Female_01",58,172,[[57,160],[57,178]]]]:
		if siggi and wa.size()>=2:break
		var e:=a.gegner(x[0],x[1],x[2],0.0,"schlaeger",62.0,x[3]);e.folgt_nicht=true;e.entdeckt_neu.connect(func():gz[0]+=1);wa.append(e)
	if siggi:var si:=a.person("Siggi",b(104,181),1.57,"lachen");Spiel.ruf(si,"Haltet die Gans! Haltet die Gans!",4.0)
	if tipp:h().hinweis("Der Überläufer hat es gesagt: Tresor hinten rechts, nicht fluchen.",5.0)
	if not await a.nimm("Schleich ins Kontor und öffne den Tresor",Spiel.ort("kontor","tresor"),"Tresor öffnen",1.9,{"hoch":.8}):return 0
	s().fig.tu("greifen",1.0)
	if not code:
		h().hinweis("Ohne Kombination dauert es. Und es knackt laut.",3.5);for i in 5:
			h().fortschritt_name="Tresor";h().fortschritt_=(i+1)/5.0;Ton.spiele("eisen",-12.0,1.3);if not tipp:Spiel.laerm.emit(s().global_position,13.0,s())
			if not await a.warte(1.1):return 0
		h().fortschritt_=-1.0
	Ton.spiele("fund",-3.0)
	if not await a.zettel("Kassenbuch Rolvering, Seite 212","F. Janssen: 60 Taler, monatlich\nHafenmeister: 40 Taler, monatlich\nBote, „Druckkosten“: 25 Taler, monatlich\n\nJ. Reents: 30 Taler, monatlich. Seit elf Jahren.\nVermerk: für die Dunkelheit."):return 0
	if not await a.rede([[ICH,"J. Reents. Jonte. … Elf Jahre."]]):return 0
	if not await a.gehe("Verschwinde ungesehen zum Rathausplatz",b(20,60),8.0):return 0
	Ton.musik("");for e in wa:if is_instance_valid(e) and not e.ko:e.a=Gegner.A.FEST
	Spiel.leute.gesperrt.erase("kontor");var i2:=a.person("Inken Sörgel",b(16,62),0.0,"nervoes")
	if not await a.sprich("Gib Inken das Kassenbuch",i2,[["Inken Sörgel","Zeig her. Janssen … Hafenmeister … „Bote, Druckkosten“. Das ist unser Verlag. Mika, die haben MICH bezahlt. Ich dachte, das wären Abonnenten."],["Inken Sörgel","Und hier unten … Oh."],[ICH,"Ja. Oh."],["Inken Sörgel","Das ist deine Familie. Sag mir, was ich drucken soll."]]):return 0
	var w:=await a.wahl("Jontes Name steht im Kassenbuch.",["Druck alles. Auch ihn","Druck alles, aber lass Jonte weg","Noch gar nichts. Erst rede ich mit ihm"]);if w<0:return 0
	match w:
		0:Folgen.merke("jonte_bloss");Folgen.plus({"presse":3,"hafen":-1,"nord":-2});Spiel.meldung("DAS KASSENBUCH: WER ELF JAHRE LANG WEGSAH")
		1:Folgen.merke("jonte_geschuetzt");Folgen.plus({"presse":-1,"hafen":1,"nord":-2});Spiel.meldung("DAS KASSENBUCH: EIN NAME FEHLT, SAGEN KENNER")
		2:Folgen.merke("jonte_frage");Folgen.plus({"presse":-1})
	if gz[0]==0:s().geld+=60;h().hinweis("Niemand hat dich gesehen: +60 Taler",4.0)
	Folgen.post("Vesna Rolvering","Mir fehlt ein Buch, Reents. Sie lesen doch gern? … Es ist trocken gewesen, diese Woche. So trocken, da reicht ein Funke.",55.0);return 1
# ==== 5 Zwei Loeffel Zucker ===================================================
func q_h5(jo:Passant)->int:
	var kalt:=Folgen.hat("jonte_bloss")
	if not await a.gespraech(jo,([["Jonte","Seite eins. Mit Bild. Ich sehe darauf aus wie mein eigener Vater."],[ICH,"Stimmt es?"]] if kalt else [["Jonte","Du hast das Buch gefunden."],[ICH,"Stimmt es?"]])+[["Jonte","Dreißig Taler im Monat. Damit ich nicht frage, warum das Feuer manchmal ausgeht. Beim ersten Mal war der Motor vom Knurrhahn hin. Beim zweiten Mal hatte ich mich schon daran gewöhnt."],[ICH,"Leute hätten auf die Mole laufen können."],["Jonte","Einer ist. Vor drei Jahren. Die „Swantje Marie“. Zwei Mann. Seitdem habe ich keinen Taler mehr angerührt."],["Jonte","Alles liegt in einer Kiste. Unter dem Kai, im Wasser. Mit einem Brief. In der Nacht, als ich sie rausbringen wollte … da warst du schon fast hier."]]):return 0
	h().hinweis("Spring ins Hafenbecken und schwimm zur Kiste.",5.0);var ki:=Vector3(-60,-.9,200.5);var bo:=a.ding("boje0",Vector3(-60,-.1,201.5));bo.visibility_range_end=200.0
	if not await a.nimm("Tauch nach Jontes Kiste unter der Boje",ki,"Kiste heraufholen",2.6,{"hoch":1.4,"wasser":true}):return 0
	Wirkung.spritzer(ki+Vector3.UP,1.0);Ton.spiele("platsch",-6.0,1.3)
	if not await a.zettel("Jontes Brief","An die Familien der „Swantje Marie“.\n\nDas Feuer war aus, und ich wusste es.\nHier sind 1.080 Taler. Es ist jeder einzelne.\nEs macht nichts gut. Aber behalten kann ich es auch nicht.\n\nJonte Reents"):return 0
	if not await a.sprich("Bring Jonte die Kiste",jo,[["Jonte","Du hast ihn gelesen."],[ICH,"Ja."],["Jonte","Dann sag was, Mika. Irgendwas."]]):return 0
	var w:=await a.wahl("Was sagst du deinem Onkel?",["Wir bringen die Kiste zusammen hin","Du gehst zu Tietje. Heute noch","Ich kenne dich nicht mehr"]);if w<0:return 0
	match w:
		0:
			Folgen.merke("jonte_ja");Folgen.plus({"hafen":2})
			if not await a.gespraech(jo,[["Jonte","Zusammen?"],[ICH,"Zwei Löffel Zucker, Onkel. Du musst nicht alles schwarz trinken."],["Jonte","… Danke."]]):return 0
			Folgen.post("Jonte","Wir waren da. Bei beiden. Eine hat mir die Tür vor der Nase zugemacht. Die andere hat mir Kaffee gegeben. Ich weiß nicht, was schlimmer war. Danke, dass du dabei warst.",60.0)
		1:
			Folgen.merke("jonte_aussage");Folgen.plus({"wache":2,"nord":-1})
			if not await a.gespraech(jo,[["Jonte","Dreißig Jahre Seefahrt, und dann muss mir mein Bruderkind den Kurs sagen."],["Jonte","Du hast recht. Halt mir den Knurrhahn trocken."]]):return 0
			Folgen.post("Wachtmeisterin Tietje","Ihr Onkel sitzt mir gegenüber und redet. Freiwillig. Das kommt hier so selten vor, dass ich erst das Formular suchen musste.",50.0)
		2:
			Folgen.merke("jonte_bruch");Folgen.plus({"nord":1,"hafen":-1})
			if not await a.gespraech(jo,[["Jonte","Nein. … Nein, das tust du wohl nicht."],["Jonte","Der Schlüssel vom Bootshaus gehört dir. Den Rest habe ich verspielt."]]):return 0
	return 1
# ==== 6 Rauch ueber der Ankergasse ============================================
func q_h6(bi:Passant)->int:
	Spiel.fahndung_aus=true;var fl:=[];var tresen:=Spiel.ort("cafe","theke");a.offen.append("cafe");Spiel.leute.gesperrt.append("cafe");Spiel.leute.raum_leeren("cafe");Ton.musik("jagd")
	for o:Vector3 in [Vector3(7.2,0,106.8),Vector3(9.5,0,105.6),Vector3(12.8,0,105.4),Vector3(15.0,0,110.8),Vector3(8.4,0,115.6),Vector3(14.6,0,115.2)]:
		var f:=Szenen.flamme(randf_range(1.0,1.7));Spiel.welt.add_child(f);f.global_position=Vector3(o.x,tresen.y,o.z);a.dinge.append(f);var li:=OmniLight3D.new();li.light_color=Color(1,.5,.18);li.omni_range=6.0;li.light_energy=.8*Zeit.vor/maxf(Zeit.belichtung*.2,1.0);f.add_child(li);li.position.y=1.0;fl.append(f)
	if not await a.gespraech(bi,[["Birte Lönn","Es ging so schnell! Eine Flasche, durchs Fenster! Malte ist noch drin, und zwei Gäste!"],[ICH,"Bleib hier. Zähl laut bis hundert."],["Birte Lönn","Bis hundert?!"],[ICH,"Dann hast du was zu tun."]]):return 0
	var drin:=[];for x in [["Lehrling Malte",Vector3(13.6,tresen.y,109.6)],["Gast",Vector3(8.0,tresen.y,113.4)],["Gast",Vector3(12.0,tresen.y,114.4)]]:
		var p:=a.person(x[0],x[1],randf()*TAU,"hocken",true) if x[0]!="Gast" else statist(x[1],randf()*TAU,"hocken");p.fest_y=tresen.y;drin.append(p)
	var t:=[95.0 if Einstellungen.schwer<2 else 75.0,0.0];var rette:=0
	var je:=func()->bool:
		t[0]-=a._dt;t[1]+=a._dt;h().zeit_bis=maxf(0.0,t[0])
		if t[1]>.35:
			t[1]=0.0;Wirkung.rauch((fl.pick_random() as Node3D).global_position+Vector3.UP*1.3)
			for f in fl:if is_instance_valid(f) and f.global_position.distance_to(s().global_position)<1.25:s().schaden(6.0,null,"feuer",f.global_position)
		return t[0]>0.0
	Ton.musik("kampf")
	for p in drin:
		if not await a.nimm("Hol alle aus dem brennenden Café  (%d von 3 draußen)"%rette,p,"Rausbringen",1.9,{"je":je,"nah":1.0}):
			if t[0]>0.0:return 0
			break
		Spiel.ruf(p,["Hier! Hier bin ich!","Meine Torte!","Danke! Danke!"][rette%3],2.0);p.fest_y=-999.0;p.t=Passant.T.ROLLE;p.geh([p.global_position,Vector3(5.6,tresen.y,111.0),b(2.6,111.0),b(1.0+rette*1.6,100.0)],3.6,"laufen");rette+=1
	h().zeit_bis=-1.0
	if rette==3 and t[0]>0.0:if not await a.gehe("Raus hier!",b(1.5,107.0),4.5):return 0
	Ton.musik("");Spiel.leute.gesperrt.erase("cafe")
	if not await a.zeitsprung(fmod(Zeit.stunde+2.0,24.0),"Zwei Stunden später",b(1.2,104.5),PI*.5):return 0
	for f in fl:if is_instance_valid(f):f.queue_free()
	var b2:=a.person("Birte Lönn",b(3.6,104.5),1.57,"stehen1")
	if rette==3:
		Folgen.merke("cafe_gerettet");Folgen.plus({"hafen":3,"nord":-1});Spiel.meldung("FEUER BEI LÖNN: ALLE GERETTET, KAFFEE FAST AUCH")
		if not await a.gespraech(b2,[["Birte Lönn","Alle drei. Du hast alle drei rausgeholt."],[ICH,"Malte wollte noch die Torte mitnehmen."],["Birte Lönn","Du trinkst hier umsonst. Bis einer von uns umfällt."],[ICH,"War es die Nordlinie?"],["Birte Lönn","Auf der Flasche klebte ein Etikett vom Kontor. Entweder sind die dumm, oder wir sollen es wissen."]]):return 0
		s().kaffee=maxi(s().kaffee,5);return 1
	Folgen.merke("cafe_zu");Folgen.plus({"hafen":-1,"nord":1});Spiel.meldung("FEUER BEI LÖNN: VERLETZTE, CAFÉ GESCHLOSSEN")
	if not await a.gespraech(b2,[["Birte Lönn","Die Feuerwehr hat den Rest rausgeholt. Sie leben. Irgendwie."],["Birte Lönn","Geh nach Hause, Mika. Du hast getan, was du konntest. … Glaube ich."]]):return 0
	Folgen.post("Birte Lönn","Das Café bleibt erst mal zu. Ich koche jetzt zu Hause. Der Kaffee schmeckt nach nichts. Man braucht wohl die Leute dazu.",80.0);return 2
# ==== 7 Stille Teilhaber: drei Enden ==========================================
func q_h7(hk:Passant)->int:
	var freunde:=Folgen.wert("hafen");var z:=[["Hauke Tamms","Morgen früh um neun kommt Halle 7 unter den Hammer. Mit dem Kai, dem Kontor und der halben Stadt dran."]]
	if freunde>=3:z.append(["Hauke Tamms","Wir haben zusammengelegt. Frauke, Birte, Quast, sogar der Pfarrer. Für eine Genossenschaft reicht es. Wenn keiner das Geld vor neun klaut."])
	else:z.append(["Hauke Tamms","Wir haben zusammengelegt. Es ist nicht viel. Nicht jeder traut dir noch über den Weg, Mika."])
	z.append([ICH,"Und Vesna?"]);z.append(["Hauke Tamms","Sitzt in der Halle, mit ihren Leuten und einem Koffer. Es ist dein Zug."]);if not await a.gespraech(hk,z):return 0
	var beweise:=0;for m in ["beweis","janssen_aussage","jonte_aussage","jonte_bloss"]:if Folgen.hat(m):beweise+=1
	var o:=["Halle 7 gehört der Stadt. Wir holen sie uns"];var art:=["hafen"]
	if beweise>0:o.append("Tietje rufen: Die Beweise reichen für eine Razzia");art.append("wache")
	if Folgen.wert("nord")>=2 or (Folgen.hat("pakt") and not Folgen.hat("beweis")):o.append("Zu Vesna gehen: Du nimmst den Posten an");art.append("nord")
	var w:=await a.wahl("Auf wessen Seite stehst du heute Nacht?",o);if w<0:return 0
	Spiel.fahndung_aus=true
	match art[w]:
		"hafen":return await _ende_hafen()
		"wache":return await _ende_wache(beweise)
		_:return await _ende_nord()
func _halle(l:Array)->Array:
	var o:=[];for x in l:o.append(a.gegner(x[0],x[1],x[2],x[3],x[4],x[5]))
	return o
func _ende_hafen()->int:
	if not await a.zeitsprung(23.2,"23:12 Uhr, vor Halle 7",b(262,192),-1.57):return 0
	var hk:=a.person("Hauke Tamms",b(258,190.5),-1.57,"nervoes");var fr:=a.person("Frauke",b(259,193.5),-1.57,"nervoes");Ton.musik("spannung")
	if not await a.rede([["Frauke","Wir halten die Straße. Du gehst rein. Und Mika: Die Halle bleibt heil. Wir haben sie noch nicht bezahlt."]]):return 0
	var wenig:=Folgen.hat("ueberlaeufer") or Folgen.hat("streik");var l:=_halle([["Security_Male_01",270,206,0.0,"schlaeger",66.0],["Male_Adult_09",276,214,0.0,"schlaeger",70.0],["Construction_Male_07",284,217,0.0,"schlaeger",70.0],["Security_Female_01",280,222,PI,"schuetze",60.0]]+([] if wenig else [["Construction_Male_03",288,212,0.0,"schlaeger",74.0],["Security_Male_01",291,221,PI,"schuetze",60.0]]))
	if wenig:Spiel.ruf(l[0],"Zwei von uns essen jetzt Suppe. Verräter!" if Folgen.hat("ueberlaeufer") else "Wo bleibt die Verstärkung? … Wie, die streiken?",3.0)
	Ton.musik("finale");if not await a.besiege("Räum Halle 7",l):return 0
	# Stang: Wer ihn damals laufen liess, bekommt es jetzt zurueck
	if Folgen.hat("stang_weg"):
		var st:=a.person("Dierk Stang",Spiel.ort("halle7","tor")+Vector3(-4,0,-10),0.0,"stehen1",true)
		if not await a.sprich("Dierk Stang steht im Weg",st,[["Dierk Stang","Reents. Du hast mich damals gehen lassen. Mit Schmerzen, aber gehen."],[ICH,"Und?"],["Dierk Stang","Und jetzt gehst du. Da lang. Ich habe nichts gesehen. Das kann ich gut, das habe ich von Janssen."]]):return 0
	else:
		var st:=a.gegner("Business_Male_04",280,208,0.0,"schlaeger",240.0);st.waffe_nehmen("brecheisen");st.schad_nah=13.0;st.name_anzeige="Dierk Stang";st.a=Gegner.A.FEST
		if not await a.rede([["Dierk Stang","Frisch aus dem Gefängnis. Gute Führung. Damit ist jetzt Schluss."]]):return 0
		_treffer([st]);h().fortschritt_name="Dierk Stang";if not await a.besiege("Besiege Dierk Stang",[st],{"je":func()->bool:h().fortschritt_=st.leben/st.leben_max if not st.ko else -1.0;return true}):return 0
		h().fortschritt_=-1.0
	Ton.musik("");var ve:=a.person("Vesna Rolvering",Spiel.ort("halle7","buero"),0.0,"stehen1",true)
	if not await a.sprich("Stell Vesna zur Rede",ve,[["Vesna Rolvering","Sie prügeln sich quer durch meine Halle, um sie zu kaufen?"],[ICH,"Um neun gehört sie der Stadt."],["Vesna Rolvering","Für wie viel? … Ach, das ist ja niedlich. Das sind Münzen."]]):return 0
	var w:=await a.wahl("Vesnas Koffer liegt offen auf dem Tisch.",["Gehen Sie. Die Fähre legt um sechs ab","Den Koffer nehmen. Der Rest ist Verhandlung"]);if w<0:return 0
	if w==0:
		Folgen.merke("vesna_weg");if not await a.gespraech(ve,[["Vesna Rolvering","Sie lassen mich gehen. Mein Bruder hätte darüber gelacht."],[ICH,"Ihr Bruder sitzt."],["Vesna Rolvering","… Gut. Behalten Sie Ihren Hafen. Er riecht ohnehin."]]):return 0
	else:Folgen.merke("koffer");s().geld+=300;Ton.spiele("kasse",-3.0);if not await a.gespraech(ve,[["Vesna Rolvering","Das ist Diebstahl."],[ICH,"Das ist Bergelohn. Fragen Sie Quast."]]):return 0
	Folgen.merke("ende_hafen");return await _nachspiel("HALLE 7 GEHÖRT DER STADT: GENOSSENSCHAFT ERSTEIGERT FRACHTHAFEN")
func _ende_wache(beweise:int)->int:
	var ti:=a.person("Wachtmeisterin Tietje",b(234.6,-95.5),-1.57,"warten")
	if not await a.sprich("Bring Tietje die Beweise",ti,[["Wachtmeisterin Tietje","Zeigen Sie her. … %s"%("Das reicht für zwei Rolverings und einen halben Stadtrat." if beweise>=2 else "Dünn. Aber ich habe schon mit weniger geklingelt.")],["Wachtmeisterin Tietje","Heute Nacht. Sie fahren vor, wir kommen nach. Offiziell sind Sie ein besorgter Bürger."]]):return 0
	if not await a.zeitsprung(4.4,"4:24 Uhr, Hafenstraße",b(236,190.5),-1.57):return 0
	Ton.musik("spannung");var gz:=[0];var l:=_halle([["Security_Male_01",262,197.5,0.0,"schlaeger",62.0],["Security_Female_01",274,206,0.0,"schlaeger",62.0],["Security_Male_01",287,214,0.0,"schuetze",60.0]]+([] if beweise>=2 else [["Male_Adult_09",280,221,PI,"schlaeger",70.0],["Security_Female_01",291,221,PI,"schuetze",60.0]]))
	for e in l:e.folgt_nicht=true;e.entdeckt_neu.connect(func():gz[0]+=1)
	if not await a.nimm("Schleich zu Vesnas Büro in Halle 7",Spiel.ort("halle7","unterlagen"),"Verträge sichern",2.0,{"hoch":.6}):return 0
	if not await a.rede([["Vesna Rolvering","Wagen vor! Sofort! Das Kind ist hier!"],["Wachtmeisterin Tietje","Hier Tietje! Zugriff! Reents, sie flieht nach Osten! Mein Wagen steht am Tor!"]]):return 0
	if not await a.zeitsprung(4.7,"Vesna flieht!",b(300,190.0),1.57):return 0
	for e in l:if is_instance_valid(e):a.dinge.erase(e);e.queue_free()   # sonst laufen die Wachen vor die Autos
	var au:=a.auto("wache",Vector3(300,Spiel.welt.hoehe(300,185.5),185.5),PI*.5);au.kraft=7200.0;au.v_max=36.0;s().einsteigen(au);au.sirene_an(true);au.licht_an=true;Spiel.auto_gesperrt=true;Ton.musik("finale")
	var f:=a.auto("limousine",Vector3(266,Spiel.welt.hoehe(266,185.2),185.2),PI*.5,4);f.licht_an=true;f.setz_hinein(Figur.neu("Business_Female_02"),0);var ki:=Streifenwagen.neu(f,"flucht");ki.ziel_ort=Vector3.ZERO;ki.tempo=17.0;ki.route=Spiel.auftraege.g._fluchtweg(19,[14,13,12,17,16,11,6,1,2,7,8,13,18,17,12,11,10,5,0,1,2,3,8,9,14]);f.leben=85.0;f.linear_velocity=Vector3(-9,0,0);h().fortschritt_name="Vesnas Wagen";var t:=0.0;a._ziel("Stopp Vesnas Wagen: rammen oder auf die Reifen schießen",f,{"farbe":Hud.SIGNAL,"hoch":2.4,"nah":0.0});if s().hat_waffe("pistole"):h().hinweis("Im Auto: {auto_zielen} zielen, {auto_schuss} schießen",6.0)
	while f.leben>0.0:
		if not await a.warte(.05):return 0
		if not is_instance_valid(ki) or f.leben<=0.0:break
		t+=.05;h().fortschritt_=f.leben/85.0;var e:=f.global_position.distance_to(s().global_position);var pl:=0;for x in f.platt:if x:pl+=1
		ki.tempo=(lerpf([15.0,18.0,19.5][Einstellungen.schwer],10.0,clampf((e-12.0)/60.0,0,1))-pl*2.5) if e<95.0 else 4.0;if e<7.0:f.leben-=.05*2.0
		if t>80.0:f.leben-=.05*1.2
		if ki.fertig or ki.ri>=ki.route.size()-1:ki.fertig=false;ki.route=Spiel.auftraege.g._fluchtweg(14,[13,12,17,16,11,6,1,2,7,8,13]);ki.ri=0
		if au.leben<=5.0:au.leben=5.0
		if e>240.0:a.scheitere("Vesna ist entkommen.");return 0
	h().fortschritt_=-1.0;if is_instance_valid(ki):ki.queue_free()
	f.steuern(0,0,true);f.verkehr={};f.linear_velocity*=.2;Ton.musik("");if not await a.warte(1.5):return 0
	Spiel.auto_gesperrt=false;if not await a.zeitsprung(5.2,"Kurz darauf",b(234.4,-90),0.0):return 0
	var ve:=a.person("Vesna Rolvering",b(234.7,-92.6),PI,"nervoes");var t2:=a.person("Wachtmeisterin Tietje",b(233.8,-93.4),PI,"stehen1")
	if not await a.gespraech(ve,[["Vesna Rolvering","Ein Anruf, Reents, und ich bin in einer Stunde draußen."],["Wachtmeisterin Tietje","Das Telefon ist kaputt. Schon länger. Eine Schande."],[ICH,"Ein Jammer."]]):return 0
	t2.schau(s().global_position);Folgen.merke("ende_wache");return await _nachspiel("RAZZIA IN HALLE 7: NORDLINIE ZERSCHLAGEN, TIETJE WIRD WACHFÜHRERIN")
func _ende_nord()->int:
	a.offen.append("kontor");var ve:=a.person("Vesna Rolvering",b(72.0,173.6),PI,"stehen1")
	if not await a.sprich("Sprich mit Vesna vor dem Kontor",ve,[["Vesna Rolvering","Sie kommen. Ich hatte zehn Taler dagegen gewettet. Mit mir selbst."],["Vesna Rolvering","Ihre Freunde sammeln Münzen für Halle 7. Rührend. Die Kasse liegt in der Fischhalle. Morgen früh liegt sie da nicht mehr."],[ICH,"Und niemand wird verletzt."],["Vesna Rolvering","Das liegt ganz an Ihnen. Wie alles ab heute."]]):return 0
	if not await a.zeitsprung(2.6,"2:36 Uhr, Fischhalle",b(150,227),1.57):return 0
	Ton.musik("spannung");var l:=_halle([["Construction_Male_03",164,226,1.57,"schlaeger",64.0],["Construction_Male_07",178,226,-1.57,"schlaeger",64.0]]);for e in l:e.folgt_nicht=true
	a.offen.append("fischhalle");if not await a.nimm("Hol die Kasse aus der Fischhalle",Spiel.ort("fischhalle","mitte"),"Kasse nehmen",2.2,{"hoch":1.0}):return 0
	Ton.spiele("fund",-4.0);var hk:=a.person("Hauke Tamms",b(171,226.5),PI,"stehen1")
	if not await a.sprich("Verschwinde aus der Halle",hk,[["Hauke Tamms","Ich habe gesagt, das wird keiner von uns sein. Ich habe darauf gewettet, Mika. Mit Birte."],[ICH,"Geh aus dem Weg, Hauke."]]):return 0
	var w:=await a.wahl("Hauke bewegt sich nicht.",["Weitergehen","Die Kasse abstellen und gehen"]);if w<0:return 0
	if w==1:   # Umkehr im letzten Moment fuehrt zum Kampf um Halle 7
		Folgen.plus({"hafen":3,"nord":-4});if not await a.gespraech(hk,[["Hauke Tamms","… Na also. Hat ja nur elf Jahre und eine Nacht gedauert."],["Hauke Tamms","Komm. Wir holen uns die Halle."]]):return 0
		return await _ende_hafen()
	Folgen.plus({"nord":4,"hafen":-6});Folgen.merke("hauke_bruch");Spiel.fahndung_aus=false;Spiel.fahndung_setzen(4);Ton.musik("jagd");h().hinweis("Hauke hat die Wache gerufen. Bring die Kasse zum Kontor.",5.0)
	if not await a.gehe("Häng die Wache ab und bring die Kasse zum Kontor",b(74.5,177.5),4.0,{"je":func()->bool:
		if Spiel.fahndung>0 and s().global_position.distance_to(b(74.5,177.5))<9.0:h().hinweis("Erst die Wache abhängen!",1.0)
		return true}):return 0
	while Spiel.fahndung>0:if not await a.warte(.2):return 0
	Ton.musik("");s().geld+=250;Ton.spiele("kasse",-3.0);Folgen.merke("ende_nord");return await _nachspiel("NORDLINIE ERSTEIGERT FRACHTHAFEN: „NEUES GESICHT“ AN DER SPITZE")
## Eine Woche spaeter: Der Bote zaehlt auf, was aus den Entscheidungen wurde
func _nachspiel(zeile:String)->int:
	Spiel.meldung(zeile);await h().blende(1.0,1.2);h().tafel("Eine Woche später");if not await a.warte(2.6):return 0
	h().tafel("");Zeit.setze(9.2,.2,.35,0.0);s().versetze(b(-110.0,186.8)+Vector3.UP*.06,0.0);Spiel.leute.alle_weg();Spiel.verkehr.neu_ordnen();Ton.musik("titel");h().blende(0.0,1.4)
	if not await a.zettel("Haversunder Bote",zeile+"\n\n"+"\n".join(bilanz())):return 0
	h().titel("Haversund","Und morgen ist wieder ein Tag",6.0);return 1
static func bilanz()->PackedStringArray:
	var o:PackedStringArray=[]
	o.append("Halle 7 zahlt wieder Lohn statt Schweigegeld." if Folgen.hat("ende_hafen") else ("Im Rathaus wird gelüftet, sogar im Archiv." if Folgen.hat("ende_wache") else "Die neue Leitung bittet, von Fragen abzusehen."))
	if Folgen.hat("jonte_ja"):o.append("Jonte Reents fährt jeden Sonntag zu zwei Familien. Eine macht inzwischen auf.")
	elif Folgen.hat("jonte_aussage"):o.append("Jonte Reents: ein Jahr auf Bewährung und hundert Stunden Leuchtturm putzen.")
	elif Folgen.hat("jonte_bruch"):o.append("Das Bootshaus steht leer. Der Knurrhahn ist fort. Niemand hat Jonte ablegen sehen.")
	if Folgen.hat("cafe_gerettet"):o.append("Bei Lönn gibt es eine neue Torte: „Malte“, mit Raucharoma.")
	elif Folgen.hat("cafe_zu"):o.append("Kaffeerösterei Lönn: Wiedereröffnung verschoben, Trost auch.")
	if Folgen.hat("janssen_aussage"):o.append("Friedo Janssen verteilt jetzt Strafzettel. Als Strafe.")
	elif Folgen.hat("janssen_weg"):o.append("Eine Postkarte ohne Absender traf ein. Motiv: Palme.")
	elif Folgen.hat("janssen_klinik"):o.append("Friedo Janssen wurde aus der Klinik entlassen. Er hat dazu nichts gesagt.")
	if Folgen.hat("ueberlaeufer"):o.append("Fraukes Suppenküche sucht größere Töpfe.")
	if Folgen.hat("siggi_frei"):o.append("Gans gefunden. Besitzer: „Siggi, freier Mitarbeiter“.")
	if Folgen.hat("vesna_weg"):o.append("Vesna Rolvering wurde an Bord der Fähre gesehen. Sie hat gewinkt. Mit einem Finger.")
	return o
