class_name Gerede extends RefCounted
## Was die Leute sagen: abhaengig von Wetter, Uhrzeit, Ort, Beruf, Stand der Geschichte und dem Ruf der Spielfigur. Dazu die Tageszeitung.
const WETTER:={
	"regen":["Schietwetter. Aber der Garten freut sich.","Das ist kein Regen, das ist flüssige Luft.","Wo hab ich nur den Schirm gelassen?","Nass wird man nur von außen.","Bei dem Wetter jagt man keine Möwe vor die Tür."],
	"sturm":["Halt deinen Hut fest! Ach, zu spät.","Windstärke neun. Oder wie wir sagen: frische Brise.","Heute fährt keiner raus. Hoffe ich.","Mein Gartenstuhl ist gerade nach Dänemark aufgebrochen."],
	"sonne":["Sonne! Schnell, alle rausgehen, bevor sie es merkt.","So ein Licht gibt es nur hier.","Zwei Grad mehr und ich gehe baden. Also mit den Füßen.","Bei dem Wetter ist sogar der Bürgermeister freundlich.","Endlich mal kein Grund zu meckern. Verdächtig."],
	"grau":["Grau in Grau. Ich nenne es: Hafenfarbe.","Zieht sich zu. Meine Knie wissen das seit gestern.","Nicht Fisch, nicht Fleisch, dieses Wetter."]}
const ZEIT:={
	"morgen":["Moin! Schon wach oder noch?","Ohne Kaffee bin ich nur zur Dekoration hier.","Die Bäckerei hat noch warme Brötchen. Beeil dich.","So früh sind nur die Fischer und die Verrückten auf. Ich fische nicht."],
	"mittag":["Mahlzeit!","Ich sag nur ein Wort: Fischbrötchen.","Um diese Zeit ist auf dem Markt am meisten los.","Kurze Pause, langer Seufzer."],
	"abend":["Feierabend! Das schönste Wort der Welt.","Kommst du noch mit in den Anker?","Abends sieht der Hafen aus wie gemalt. Und riecht wie Hafen.","Früher hat jetzt der Leuchtturm angefangen."],
	"nacht":["Spät unterwegs, was?","Nachts hört man die Taue knarren.","Ich will nur noch nach Hause.","Die Laternen flackern wieder.","Hast du den Lieferwagen ohne Licht gesehen?","Um diese Zeit gehört die Stadt den Katzen."]}
const ORT:={
	"markt":["Am Brunnen liegt immer irgendwo eine Münze. Nie meine.","Der Käsestand gibt Proben. Ich war schon viermal da.","Rathaus? Da geht man rein und kommt mit einem Formular wieder raus.","Rolvering will aus dem Markt einen Parkplatz machen. Der spinnt doch."],
	"hafen":["Riecht nach Teer, Tang und Arbeit.","Die Knurrhahn kennt hier jeder. Dein Onkel hat sie mehr geliebt als seine Zähne.","Pass auf die Taue auf. Die liegen da nicht zum Spaß.","Der Frachter Aldebaran liegt schon seit drei Wochen. Komisch, oder?"],
	"strand":["Der Sand kommt mit nach Hause, ob du willst oder nicht.","Das Wasser hat vierzehn Grad. Gefühlt: Mut.","Mein Strandkorb hat Seeblick und eine Möwe.","Unter dem Pier findet man manchmal Flaschenpost."],
	"park":["Hier hört man den Wind in den Linden. Und die Schachspieler streiten.","Die Gänse gehören der Stadt. Die Stadt gehört den Gänsen.","Setz dich mal hin. Das ist erlaubt."],
	"kirche":["Die Glocke geht vier Minuten nach. Pünktlich seit Jahren.","Dienstags singt der Chor. Bring Watte mit. War ein Scherz."],
	"vorort":["Im Möwenweg wohnen mehr Hühner als Leute.","Mein Nachbar mäht um sieben. Sonntags um acht, aus Höflichkeit.","Hier passiert nie was. Deshalb wohnen wir hier.","Der Postbote kennt meinen Hund besser als ich."],
	"wald":["Pilze? Zeig ich dir nicht. Verrate ich nicht mal meiner Frau.","Hier gibt es Rehe. Wenn man still ist. Also nicht jetzt.","Bei der Funkhütte brennt nachts manchmal Licht."]}
const BERUF:={
	"Construction":["Pause. Seit wann? Seit jetzt.","Der Kran ist kaputt, der Rücken auch.","Beton trocknet schneller als meine Regenjacke."],"Wood":["Kutter raus, Kutter rein. Dazwischen Fisch.","Mein Boot, mein Netz, mein Rheuma."],
	"Business":["Termin um drei, Termin um vier, Leben um fünf.","Ich arbeite im Kontor. Ich darf nichts sagen. Aber ich verdrehe die Augen.","Die Zahlen stimmen nicht. Die Zahlen stimmen nie."],
	"Medical":["Klinik Haversund, Station zwei. Halt dich gesund, wir sind voll.","Drei verstauchte Knöchel, alle vom Kopfsteinpflaster.","Trink Wasser. Nein, nicht aus dem Hafen."],"Pilot":["Die Fähre legt um sechs ab. Mit dir oder ohne dich.","Ohne Leuchtturm fahre ich nach Gefühl. Ich fühle mich nicht gut."],
	"Sports":["Kann nicht. Reden. Letzte Runde!","Sonntag gegen Schlick 09. Drück uns die Daumen. Alle zehn."],"Fire":["Kein Einsatz ist der beste Einsatz.","Letzte Woche: Katze im Baum. Heute: Katze im Baum. Gleiche Katze."],"Delivery":["Zweiter Stock, kein Aufzug, natürlich.","Unterschreib hier. Nein, war nur Übung."],"Police":["Weitergehen. Oder stehenbleiben, ist mir gleich.","Wir haben alles im Blick. Fast alles."]}
const DABEI:={"schirm":["Der Schirm ist geliehen. Seit zwei Jahren.","Komm drunter! Nein? Auch gut."],"kaffee":["Rösterei Lönn. Mehr sag ich nicht.","Vorsicht, heiß. Der Kaffee auch."],"beutel":["Ich wollte nur Milch holen. Schau dir das an.","Acht Äpfel, ein Kabeljau, keine Milch. Mist."],"zeitung":["Steht nichts Gutes drin. Steht aber gut da.","Seite vier ist die beste. Da ist das Wetter."],"koffer":["Ich verreise. Einmal um den Block.","Da ist nur mein Pausenbrot drin."],"kiste":["Schwer. Frag nicht. Schieb!"],"foto":["Halt mal still! Ach, das Licht. Weg.","Hundert Bilder, neunzig Möwen."],"telefon":["Moment, ich telefoniere. … Nein, nicht mit dir."],"handy":["Kein Netz. Außer am Wasserturm. Und im Fischgang, komischerweise."],"hund":["Der tut nichts. Wirklich gar nichts. Den ganzen Tag.","Er will nur spielen. Schach, glaube ich."]}
## ab welchem Auftrag [Stand, Satz]
const STORY:=[[0,"Du bist doch Mika! Die Sache mit deinem Onkel tut mir leid. Der Turm ohne ihn … na ja."],[1,"Hast du von dem Einbruch bei Quast gehört? Ein Kompass! Wer klaut denn einen Kompass?"],[1,"Der Leuchtturm? Seit dem Unglück dunkel."],[2,"Vor dem Kontor lungert ständig dieser Stang herum. Mit Weste."],[3,"Halle 7 hat neue Schlösser. Für ein paar Kisten Fisch? Wer's glaubt."],[4,"Am Kai gab es Ärger, hab ich gehört. Und jemand hat den Ärger verloren."],[5,"Im Boten stand was über Rolvering. Er hat alle Ausgaben aufgekauft. War auch ein guter Tag für den Boten."],[6,"Man sagt, nachts klopft jemand im Funk. Bernstein oder so."],[7,"Sturm kommt auf. Und zwar nicht nur am Himmel."],[8,"Der Leuchtturm brennt wieder! Ich hab geheult. Sag das keinem."],[8,"Rolvering sitzt, das Licht steht. So muss das."],[8,"Mein Mann ist gestern bei Nebel heil reingekommen. Wegen dir. Danke."]]
const GRUSS:=["Moin, Mika!","Na, Mika! Alles klar?","Da geht unsere Mika-Nummer-eins!","Mika! Das neulich war stark.","Moin! Von dir erzählt man nur Gutes. Fast nur."]
const SCHLECHT:=["Dich kenne ich. Aus der Zeitung. Seite eins, unten.","Ich will keinen Ärger. Geh weiter, ja?","Du bist das doch, wegen dem die Sirenen gehen!","Hände weg von meinem Auto."]
## Kleine Gespraeche zwischen zwei Leuten
const PAARE:=[["Hast du die Möwe gesehen? Die hat mir das ganze Brötchen …","Mit Fisch oder ohne?"],["Er sagt, er kommt um acht.","Er sagt auch, er war mal Kapitän."],["Und dann hat sie den Dorsch geschlagen!","Mit der Hand?"],["Rolvering kauft jetzt auch die Bäckerei.","Hoffentlich nicht die Rosinenschnecken."],["Ich glaube, ich ziehe nach Schlick.","Mach keine Witze über sowas."],["Drei Taler für ein Ei!","War es wenigstens ein großes Ei?"],["Mein Arzt sagt, ich soll mehr Fisch essen.","Dein Arzt ist Fischhändler."],["Sie hat Nein gesagt.","Zu dir oder zum Hering?"],["Grünes Licht, sag ich dir! Mitten auf dem Wasser!","Das war Kalles Taschenlampe."],["Der neue Küster ist zwei Meter groß.","Praktisch. Der kommt ohne Leiter an die Glocke."],["Samstag ist Hafenfest.","Samstag regnet es. Ist ja Hafenfest."],["Ich hab die Lösung!","Ich hab nicht mal das Problem."],["Er schnarcht wie das Nebelhorn.","Dann ist er wenigstens nützlich."],["Kennst du den mit dem Wal und dem Beichtstuhl?","Den hast du mir erzählt. Zweimal. Auf der Beerdigung."],["Was kostet eigentlich so ein Boot?","Alles, was du hast. Jeden Monat."],["Ich höre auf zu rauchen.","Du rauchst doch gar nicht.","Dann geht es ja schnell."],["Warum heißt der Lotsengang Lotsengang?","Weil Gang der Lotsen schon weg war."],["Meine Tochter will Schmugglerin werden.","Hauptsache, sie hat einen Plan."],["Die Bahn war heute pünktlich.","Ist was passiert?"],["Der Käse läuft.","Lauf hinterher!"],["Ich hab geträumt, der Turm brennt wieder.","Im guten oder im schlechten Sinn?"],["Frau Petersen sucht schon wieder ihren Hund.","Der sucht sie bestimmt nicht."]]
static var _letzte:PackedStringArray=[]
static func _nimm(l:Array)->String:
	for i in 12:
		var t:String=l[randi()%l.size()]
		if not t in _letzte or i==11:
			_letzte.append(t);if _letzte.size()>30:_letzte.remove_at(0)
			return t
	return ""
static func viertel(p:Vector3)->String:
	if p.z<-270.0:return "wald"
	if p.x<-245.0 and p.z<100.0 or p.x>245.0 and p.z<150.0:return "vorort"
	if p.z>192.0 and p.x<-150.0:return "strand"
	if p.z>168.0:return "hafen"
	if absf(p.x)<46.0 and p.z<9.0 and p.z>-74.0:return "markt"
	if p.x<-128.0 and p.z<-82.0 and p.x>-232.0:return "park"
	if absf(p.x+30.0)<26.0 and p.z<-74.0 and p.z>-165.0:return "kirche"
	return "stadt"
static func ansehen()->int:return int(Spiel.stand.get("ansehen",0))
static func satz(l:Passant)->String:
	var an:=ansehen();if an>=14 and randf()<.30:return _nimm(GRUSS)
	if an<=-8 and randf()<.40:return _nimm(SCHLECHT)
	var k:=[];var w:="regen" if Zeit.regen>.3 else ("sturm" if Zeit.sturm>.5 else ("sonne" if Zeit.ziel_wolken<.5 else "grau"));var h:=Zeit.stunde
	if Zeit.ist_nacht():w="" if w=="sonne" or w=="grau" else w
	if w!="":k.append([WETTER[w],1.4 if w in ["regen","sturm"] else .8])
	k.append([ZEIT["nacht" if Zeit.ist_nacht() else ("morgen" if h<10.0 else ("mittag" if h<15.0 else "abend"))],1.0]);var v:=viertel(l.global_position);if ORT.has(v):k.append([ORT[v],1.2])
	for b in BERUF:if l.fig.modell.begins_with(b):k.append([BERUF[b],2.2])
	if l.hund:k.append([DABEI.hund,4.0])
	elif DABEI.has(l.halt):k.append([DABEI[l.halt],2.6])
	var fo:=Folgen.gerede();if fo.size()>0:k.append([fo,1.7])
	var st:=int(Spiel.stand.auftrag);var s:=[];for x in STORY:if x[0]==st or x[0]==st-1:s.append(x[1])
	if s.size()>0:k.append([s,1.1])
	k.append([Spiel.SPRUECHE_TAG if not Zeit.ist_nacht() else Spiel.SPRUECHE_NACHT,.7]);var g:=0.0;for x in k:g+=x[1]
	var r:=randf()*g;for x in k:
		r-=x[1];if r<=0.0:return _nimm(x[0])
	return _nimm(k[0][0])
static func gruss()->String:return _nimm(GRUSS)
## Zwei Leute unterhalten sich hoerbar, wenn die Spielfigur vorbeikommt
static func plausch(a:Passant,b:Passant)->void:
	var p:Array=PAARE[randi()%PAARE.size()];if p[0] in _letzte:p=PAARE[randi()%PAARE.size()]
	_letzte.append(p[0]);var i:=0
	for t in p:
		var w:Passant=a if i%2==0 else b;var d:=maxf(2.2,String(t).length()*.06);if not is_instance_valid(w) or w.ko or w.t==Passant.T.FLIEHT or Spiel.in_gespraech:return
		Spiel.ruf(w,t,d);i+=1;await Spiel.get_tree().create_timer(d+.15,false).timeout
# ---- Haversunder Bote -----------------------------------------------------------
const MELDUNGEN:=["MÖWE STIEHLT FISCHBRÖTCHEN, TÄTER WEITER FLÜCHTIG","KIRCHTURMUHR GEHT NACH: STADT EINIGT SICH AUF NEUE UHRZEIT","GRÜNES LEUCHTEN VOR DER MOLE: WAR ES WIEDER NICHTS?","SV HAVERSUND VERLIERT KNAPP: 0 ZU 7","HAFENFEST FINDET STATT, REGEN AUCH","ENTEN BESETZEN HAFENBECKEN, VERHANDLUNGEN LAUFEN","BÜRGERMEISTER ERÖFFNET BANK. ZUM SITZEN","REKORDDORSCH WAR NUR EIN GROSSER DORSCH","KLAVIER KLEMMT SEIT DREI WOCHEN IM TREPPENHAUS","NEBEL VERIRRT SICH IN DIE INNENSTADT","KATER MUCK GEFUNDEN. ER WAR NIE WEG","PARKPLATZ GEFUNDEN: BÖTTCHERGASSE JUBELT","LABSKAUS-VEREIN SUCHT NACHWUCHS MIT MAGEN","SCHAF ZU BESUCH IM RATHAUS: „WAR NETT“"]
const VERLAUF:=["LEUCHTFEUER BLEIBT DUNKEL: STADTWACHE SPRICHT VON „KOSTEN“","SCHIFFSBEDARF QUAST BESTOHLEN: KOMPASS WEG","KONTOR ROLVERING WEIST ALLES ZURÜCK, AUCH FRAGEN","HALLE 7: WAS LAGERT DORT NACHTS?","SCHLÄGEREI AM KAI: WACHE HAT „NICHTS GESEHEN“","ROLVERING UND DAS LEERE LAGER: DER BOTE FRAGT NACH","KLOPFZEICHEN IM FUNK: WER IST BERNSTEIN?","STURMWARNUNG FÜR HEUTE NACHT","DAS LEUCHTFEUER BRENNT WIEDER!"]
static func schlagzeilen()->Array:
	var st:=clampi(int(Spiel.stand.auftrag),0,8);var t:=int(Zeit.tag);var o:=[VERLAUF[st]];var an:=ansehen()
	var n:Array=Spiel.stand.get("meldungen",[]);if n.size()>0:o.append(n[n.size()-1])
	if int(Spiel.stand.get("unfug",0))>=3 and an<4:o.append("UNBEKANNTE PERSON HÄLT WACHE IN ATEM")
	var i:=0;while o.size()<3:
		var m:String=MELDUNGEN[(t*5+i*3)%MELDUNGEN.size()];i+=1;if not m in o:o.append(m)
	return o
static func zeitung_kaufen(a:Passant)->void:
	var sp:=Spiel.spieler;if sp.geld<1:Spiel.ruf(a,"Ohne Taler nur die Überschriften.",2.5);return
	sp.geld-=1;Ton.spiele("kasse",-10.0,1.3);var z:=schlagzeilen();var wet:="Regen, dazwischen Wasser." if Zeit.ziel_regen>.2 else ("Wechselhaft, also wie immer." if Zeit.ziel_wolken>.5 else "Sonne. Wir sind selbst überrascht.");var tip:=Spiel.neben.zeitungstipp() if Spiel.neben else ""
	await Spiel.auftraege.zettel("Haversunder Bote, Tag %d"%int(Zeit.tag),"%s\n\n%s\n\n%s\n\nWetter: %s%s"%[z[0],z[1],z[2],wet,("\nKleinanzeige: "+tip) if tip!="" else ""])
