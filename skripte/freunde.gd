class_name Freunde extends KaltesWasser
## Freiwillige Abende mit Leuten, die Mika naeherkommen. Kein Auftrag draengt dahin, aber wer hingeht, hat in der Sturmnacht Hilfe.
const LISTE_F:=[
	{"id":"f1","haupt":true,"name":"Zwei Angeln, kein Fisch","wer":"Hauke Tamms","modell":"Gardener_Male_01","ort":[-116.0,187.4,0.0],"wo":"an der Kaimauer","von":17,"bis":24,"anim":"warten","ruf":["Ich habe zwei Angeln dabei. Rein zufällig.","Setz dich. Oder steh. Hauptsache, du redest nicht so viel."],"lohn":0,"ruhm":1,"ab":8,"nach":["h1"],"sperre":["h7","k6"]},
	{"id":"f2","haupt":true,"name":"Dreizehn Uhr dreißig, nachts","wer":"Wachtmeisterin Tietje","modell":"Police_Female_02","ort":[234.6,-95.5,-1.57],"wo":"vor der Stadtwache","von":19,"bis":28,"anim":"warten","ruf":["Mein Kollege hat Zahnweh. Oder Angst. Fahren Sie mit?","Streife, Reents. Eine Runde. Sie dürfen die Sirene nicht anfassen."],"lohn":20,"ruhm":1,"ab":8,"nach":["h3"],"sperre":["k4","e2","h3"]},
	{"id":"f3","haupt":true,"name":"Die Schlagzeile von morgen","wer":"Inken Sörgel","modell":"Female_Adult_14","ort":[-3.6,128.5,-1.57],"wo":"vor dem Boten, Ankergasse","von":18,"bis":26,"anim":"notiz","ruf":["Mir fehlt eine Schlagzeile. Und Schlaf.","Mika! Ein Wort. Oder besser sechs, für Seite eins."],"lohn":0,"ruhm":1,"ab":8,"nach":["h4"],"sperre":["h1","h4","k3"]},
	{"id":"f4","haupt":true,"name":"Die Glocke","wer":"Swantje","modell":"Female_Adult_03","ort":[-90.0,187.0,0.0],"wo":"an der Kaimauer","von":0,"bis":24,"anim":"umsehen","ruf":["Eine Sache liegt noch unten, Mika.","Hast du noch einmal Luft übrig?"],"lohn":0,"ruhm":3,"ab":8,"nach":["k6"],"sperre":["k1"],"meldung":"GLOCKE DER „SWANTJE MARIE“ LÄUTET WIEDER: TÄGLICH, UM 2:17 UHR NACHMITTAGS"}]
# ==== Zwei Angeln, kein Fisch =================================================
func q_f1(hk:Passant)->int:
	if not await a.gespraech(hk,[["Hauke Tamms","Da. Das dicke Ende in die Hand, das dünne ins Wasser."],[ICH,"Was beißt hier?"],["Hauke Tamms","Nichts. Seit neunzehn Jahren. Das ist der Trick: Man hat seine Ruhe."]]):return 0
	Requisit.gib(hk.fig,"angel");hk.ruhe="angeln";hk.steh("angeln",.4);var sp:=s();var kai:=b(hk.global_position.x+1.7,189.2);sp.fest(true);Requisit.gib(sp.fig,"angel");sp.fig.zustand("angeln",.4)
	var auf:=func()->int:
		Requisit.weg(sp.fig);sp.fig.zustand("");sp.fest(false);Spiel.kamera.frei();h().leiste=0.0;if is_instance_valid(hk):Requisit.weg(hk.fig)
		return 0
	if not await a.zeitsprung(fmod(Zeit.stunde+1.0,24.0),"Eine Stunde später. Kein Fisch",kai,PI):return auf.call()
	hk.setze(b(kai.x-1.7,189.2),PI);hk.schau(kai+Vector3(-1.7,0,30));sp.fest(true);sp.fig.zustand("angeln",.1);hk.steh("angeln",.1)
	h().leiste=1.0;var mi:=kai+Vector3(-.85,1.25,0);Spiel.kamera.zeige(mi+Vector3(2.9,.35,3.6),mi,38.0);var z:=[["Hauke Tamms","Dein Onkel und ich haben hier als Jungen gesessen. Er wollte Kapitän werden. Ich wollte, dass er mir seine Angel leiht."]]
	if Folgen.hat("pakt"):z.append(["Hauke Tamms","Mit dem Kontor, das nehme ich dir noch übel. Nur damit du es weißt. Reich mir mal den Köder."])
	elif Folgen.hat("jonte_bruch"):z.append(["Hauke Tamms","Er sitzt jetzt in Dänemark und angelt da nichts. Das ist weit weg für nichts."])
	else:z.append(["Hauke Tamms","Seit du wieder da bist, lacht er sogar. Es sieht aus, als hätte er Schmerzen, aber es ist Lachen."])
	z.append([ICH,"Warum bist du nie weggegangen, Hauke?"]);z.append(["Hauke Tamms","Einmal schon. Bis zum Bahnhof."])
	if not await a.rede(z):return auf.call()
	var w:=await a.wahl("Hauke schaut aufs Wasser.",["Nichts sagen","Ich gehe auch nicht mehr weg","Du hättest es ruhig versuchen sollen"]);if w<0:return auf.call()
	sp.fest(true);sp.fig.zustand("angeln",.2)   # die Wahl gibt die Figur sonst frei
	if not await a.rede([[["Hauke Tamms","… Genau. Du lernst das noch."],["Hauke Tamms","Hm. … Dann brauchst du eine eigene Angel. Die da ist geliehen."],["Hauke Tamms","Vielleicht. Aber wer hätte dann hier gesessen, als du zurückkamst?"]][w]]):return auf.call()
	auf.call();Requisit.weg(hk.fig);hk.ruhe="stehen1";hk.steh("stehen1",.4);Folgen.merke("hauke_freund");Folgen.plus({"hafen":1})
	if not await a.gespraech(hk,[["Hauke Tamms","Hör mal. Wenn es irgendwann hart auf hart kommt: Ich bin alt, aber ich bin da. 212 Stufen inklusive."],[ICH,"Welche 212 Stufen?"],["Hauke Tamms","Nur so. Ich sag das immer."]]):return 0
	return 1
# ==== Dreizehn Uhr dreissig, nachts ===========================================
func q_f2(ti:Passant)->int:
	if not await a.gespraech(ti,[["Wachtmeisterin Tietje","Eine Runde durch die Stadt. Sie fahren, ich schaue streng."],[ICH,"Warum steht auf dem Plan „dreizehn Uhr dreißig, nachts“?"],["Wachtmeisterin Tietje","Den hat Janssen geschrieben. Wir haben ihn aus Respekt nie verbessert. Also, aus Faulheit."]]):return 0
	Spiel.fahndung_aus=true;var v:=a.auto("wache",b(243,-90),PI);v.kraft=6600.0;v.robust=1.5;v.fahrgast("Police_Female_02");v.licht_an=true;ti.verschwinde(.4)
	if not await fahre(v,"Fahr mit Tietje Streife: zum Marktplatz",strasse(-60,-74),11.0):return 0
	if not await a.rede([["Wachtmeisterin Tietje","Sehen Sie das Fenster da oben? Frau Petersen. Ruft jede Nacht an, weil es zu still ist."],[ICH,"Und was machen Sie dann?"],["Wachtmeisterin Tietje","Ich hupe einmal. Machen Sie mal."]]):return 0
	Ton.spiele("hupe",-4.0);if not await a.warte(1.4):return 0
	if not await a.rede([["Frau Petersen","Danke, Frau Wachtmeisterin! Gute Nacht!"]]):return 0
	if not await fahre(v,"Weiter zum Kai. Dort soll jemand eine Gans singen lassen",strasse(20,176),11.0):return 0
	if s().auto:s().aussteigen(true)
	if is_instance_valid(v):v.leeren()
	var si:=a.person("Siggi",b(18,186.6),0.0,"lachen");var t2:=a.person("Wachtmeisterin Tietje",b(15.5,184.8),0.0,"stehen1")
	if not await a.sprich("Rede mit Siggi",si,[["Siggi","Ist das verboten? Die singt freiwillig!"],["Wachtmeisterin Tietje","Es ist halb zwei, Siggi.",ICH],["Siggi","Sie kann die Uhr nicht lesen!"]]):return 0
	var w:=await a.wahl("Tietje schaut dich an. Deine Runde, deine Entscheidung.",["Verwarnung. Für die Gans","Siggi, geh schlafen. Beide","Eine Strophe noch. Dann ist Schluss"]);if w<0:return 0
	if w==2:si.fig.spiele("jubeln",.3);Ton.musik("titel");if not await a.warte(4.0):return 0
	Ton.musik("");if not await a.gespraech(t2,[["Wachtmeisterin Tietje",["Eine Verwarnung für eine Gans. Das hefte ich mir ein. Gerahmt.","Beide. Das ist erstaunlich vernünftig. Sie enttäuschen mich fast.","Eine Strophe. … Ich habe seit elf Jahren nicht mehr im Dienst gelacht. Schreiben Sie das nirgends hin."][w]],["Wachtmeisterin Tietje","Wissen Sie, warum ich Sie mitnehme? Weil Sie nicht wegschauen. Das ist hier eine seltene Augenkrankheit."],[ICH,"Und wenn ich mal selbst eine Verwarnung brauche?"],["Wachtmeisterin Tietje","Dann kriegen Sie eine. Aber ich komme auch, wenn Sie mich brauchen. Einmal hupen genügt."]]):return 0
	Folgen.merke("tietje_freund");Folgen.plus({"wache":2});return 1
# ==== Die Schlagzeile von morgen ==============================================
func q_f3(ik:Passant)->int:
	if not await a.gespraech(ik,[["Inken Sörgel","Drei Geschichten, ein Platz auf Seite eins. Ich schaue seit vier Stunden drauf, und alle drei schauen zurück."],[ICH,"Und das soll ich entscheiden?"],["Inken Sörgel","Der Verlag hat jahrelang entschieden, und du weißt, wer den bezahlt hat. Also ja. Heute entscheidet jemand, der nicht gekauft ist."]]+([["Inken Sörgel","Also, nicht mehr gekauft ist."]] if Folgen.hat("pakt") else [])):return 0
	if not await a.zettel("Drei Entwürfe","1. FISCHHALLE: KINDER ESSEN MITTAGS UMSONST\nHat Frauke nie erzählt. Will es auch nicht.\n\n2. ZWEITER STADTRAT TRINKT AUF SPESEN\nStimmt. Belegt. Er hat eine kranke Frau.\n\n3. WETTER: WIE GESTERN\nTut niemandem weh."):return 0
	var w:=await a.wahl("Was steht morgen auf Seite eins?",["Fraukes Mittagessen","Der Stadtrat und die Spesen","Das Wetter"]);if w<0:return 0
	Folgen.merke(["zeile_frauke","zeile_rat","zeile_wetter"][w]);Spiel.meldung(["FISCHHALLE: KINDER ESSEN MITTAGS UMSONST, CHEFIN STREITET ALLES AB","STADTRAT TRINKT AUF SPESEN: DREIHUNDERT TALER, KEIN SPRUDEL","WETTER: WIE GESTERN. MORGEN VERMUTLICH AUCH"][w])
	match w:
		0:Folgen.plus({"hafen":2,"presse":1});Folgen.post("Frauke","WER hat das gedruckt?! Jetzt stehen hier vierzig Kinder! … Hauke schält Kartoffeln. Er sagt, er ist glücklich. Also. Danke. Glaube ich.",70.0)
		1:Folgen.plus({"presse":3,"wache":1});Folgen.post("Inken Sörgel","Er ist zurückgetreten. Und dann hat er angerufen und sich bedankt. Er hätte allein nicht mehr aufgehört. Ich weiß nicht, was ich fühlen soll. Ich glaube, ich nehme Kuchen.",70.0)
		2:Folgen.plus({"presse":-1});Folgen.post("Inken Sörgel","Das Wetter war falsch. Es hat geregnet. Drei Leserbriefe. Das nächste Mal nehmen wir etwas mit Rückgrat, ja?",70.0)
	if not await a.gespraech(ik,[["Inken Sörgel",["Sie wird uns umbringen. Mit einem Hering. Schön.","Gut. Das wird wehtun. Aber es stimmt, und das war lange nicht mehr der Grund.","Das Wetter. … Weißt du, manchmal ist Mut auch anstrengend. Gute Nacht, Mika."][w]]]):return 0
	Folgen.merke("inken_freund");return 1
# ==== Die Glocke ==============================================================
func q_f4(sw:Passant)->int:
	if not await a.gespraech(sw,[["Swantje","Sie haben mich gefragt, ob das Wrack gehoben werden soll. Ich habe nein gesagt. Da wohnen jetzt Fische."],["Swantje","Aber die Glocke hätte ich gern. Er hat sie jeden Abend einmal geläutet, damit meine Mutter weiß, dass er in Sichtweite ist."],[ICH,"Ich hole sie."]]):return 0
	var w0:=Szenen.WRACK;var gl:=a.ding("eimer",w0+Vector3(-3.4,.5,-1.2),.0);gl.rotation=Vector3(PI*.86,.4,.2);gl.scale=Vector3.ONE*.8
	if not await a.nimm("Tauch zur „Swantje Marie“ und hol die Glocke",gl,"Glocke lösen",2.6,{"wasser":true,"hoch":.9}):return 0
	Ton.spiele("glocke_kirche_klein",-3.0,.8);a.dinge.erase(gl);gl.queue_free()
	if not await a.sprich("Bring Swantje die Glocke",sw,[["Swantje","Die ist kleiner als in meinem Kopf. … Alles war größer in meinem Kopf."],[ICH,"Willst du allein sein?"],["Swantje","Nein. Bleib. Du musst zuhören, sonst zählt es nicht."]]):return 0
	var w:=await a.wahl("Wohin mit der Glocke?",["An die Kaimauer. Für alle Schiffe","In den Turm, neben das Feuer","Behalt sie. Läute, wenn dir danach ist"]);if w<0:return 0
	Folgen.merke(["glocke_kai","glocke_turm","glocke_swantje"][w]);Folgen.plus({"hafen":2})
	for i in 2:Ton.spiele("glocke_kirche_klein",-2.0,.8);if not await a.warte(2.2):return 0
	return 1 if await a.gespraech(sw,[["Swantje",["Dann hört er, wie viele heimkommen. Das hätte ihm gefallen. Und die Möwen werden sich beschweren.","212 Stufen, jeden Abend. Jonte sagt, er macht das. Er sagt, das ist das Mindeste. Er hat recht.","Um 2:17 Uhr. Aber nachmittags. Nachts sollen die Leute schlafen. … Danke, Mika."][w]]]) else 0
