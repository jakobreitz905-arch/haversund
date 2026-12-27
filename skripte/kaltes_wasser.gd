class_name KaltesWasser extends Zwischenspiel
## Dritter Teil der Geschichte: "Kaltes Wasser". Das Wrack der "Swantje Marie", eine zweite Lampe und eine Buergermeisterwahl.
## Wer gegen Dr. Harms antritt, haengt vom Ende des zweiten Teils ab; das Wahlergebnis wird aus allem gerechnet, was vorher entschieden wurde.
const MODELL_K:={"Swantje":"Female_Adult_03","Volontär Bosse":"Male_Adult_02"}
const LISTE_K:=[
	{"id":"k1","haupt":true,"name":"Sechs Meter tief","wer":"Swantje","modell":"Female_Adult_03","ort":[-90.0,187.0,0.0],"wo":"an der Kaimauer","von":0,"bis":24,"anim":"umsehen","ruf":["Mika? Kannst du tauchen?","Drei Jahre liegt sie jetzt da unten."],"lohn":40,"ruhm":2,"ab":8,"nach_eins":["e1","e2","e3"]},
	{"id":"k2","haupt":true,"name":"Die andere Lampe","wer":"Levke","modell":"Female_Adult_02","ort":[-318.0,212.0,0.0],"wo":"an der Strandpromenade","von":0,"bis":24,"anim":"warten","ruf":["Peilung dreihundertvierzig. Ich wusste es.","Komm her, Kind. Ich bin alt, aber nicht blind."],"lohn":40,"ruhm":2,"ab":8,"nach":["k1"]},
	{"id":"k3","haupt":true,"name":"Harms hält Kurs","wer":"Inken Sörgel","modell":"Female_Adult_14","ort":[-3.6,128.5,-1.57],"wo":"vor dem Boten, Ankergasse","von":0,"bis":24,"anim":"notiz","ruf":["Mika! Haversund wählt! Und du glaubst nicht, wen!","Hast du die Plakate gesehen? Die lächeln!"],"lohn":0,"ruhm":4,"ab":8,"nach":["k1"]},
	{"id":"k4","haupt":true,"name":"Der Mann mit dem Knie","wer":"Wachtmeisterin Tietje","modell":"Police_Female_02","ort":[234.6,-95.5,-1.57],"wo":"vor der Stadtwache","von":0,"bis":24,"anim":"warten","ruf":["Reents! Mir fehlt ein Bürodiener.","Der Kaffee war noch warm. Der Mann nicht mehr da."],"lohn":70,"ruhm":2,"ab":8,"nach":["k2"]},
	{"id":"k5","haupt":true,"name":"Nacht der Stimmen","wer":"Volontär Bosse","modell":"Male_Adult_02","ort":[24.0,-71.0,3.14],"wo":"am Rathausplatz","von":0,"bis":24,"anim":"nervoes","ruf":["Die Urne! Die Urne vom Hafen ist weg!","Frau Sörgel sagt, ich soll ruhig bleiben! ICH BIN RUHIG!"],"lohn":50,"ruhm":2,"ab":8,"nach":["k3","k4"]},
	{"id":"k6","haupt":true,"name":"Feuer an, Feuer aus","wer":"Hauke Tamms","modell":"Gardener_Male_01","ort":[-104.0,187.0,0.0],"wo":"an der Kaimauer","von":0,"bis":24,"anim":"umsehen","ruf":["Siehst du das Feuer, Mika? Ich auch nicht.","Da draußen ist ein Schiff. Und hier ist es dunkel."],"lohn":150,"ruhm":0,"ab":8,"nach":["k5"]}]
# ---- Die Wahl ----------------------------------------------------------------
static func gegenkandidat()->String:
	if Folgen.hat("ende_wache") or Folgen.hat("umkehr"):return "Wachtmeisterin Tietje"
	return "Frauke" if Folgen.hat("ende_hafen") else "Hauke Tamms"
static func kandidat()->String:return "Mika Reents" if Folgen.hat("kand_selbst") else ("Dr. Harms" if Folgen.hat("kand_harms") else gegenkandidat())
static func _kurz(n:String)->String:return {"Wachtmeisterin Tietje":"Tietje","Hauke Tamms":"Hauke","Mika Reents":"Mika"}.get(n,n)
## Anteil der Kandidatur, die man selbst unterstuetzt, in Prozent
static func umfrage()->int:
	var p:=45.0+clampf(Folgen.wert("hafen"),-6,8)*1.1+clampf(Folgen.wert("presse"),-4,6)*.8+clampf(Folgen.wert("wache"),-5,6)*.5
	for x in [["log_inken",3.0],["pohl_presse",5.0],["harms_gefasst",9.0],["schiff_gerettet",5.0],["schiff_verloren",-4.0],["cafe_gerettet",2.0],["birte_enteignet",-3.0],["streik",1.0],["urne_verloren",-6.0]]:if Folgen.hat(x[0]):p+=float(x[1])
	if Folgen.hat("kand_selbst"):p+=(-2.0 if Folgen.hat("boss") or Folgen.hat("ende_nord") else 2.0)-(2.0 if Folgen.hat("jonte_bloss") else 0.0)
	if Folgen.hat("kand_harms"):p=100.0-p
	return clampi(roundi(p+Folgen.wert("stimmen")*2.0),9,91)
func stimmen(n:int)->void:
	Folgen._d().wert["stimmen"]=clampi(Folgen.wert("stimmen")+n,-12,12);h().hinweis("Umfrage des Boten: %s %d %%, %s %d %%"%[_kurz(kandidat()),umfrage(),"Dr. Harms" if not Folgen.hat("kand_harms") else _kurz(gegenkandidat()),100-umfrage()],5.0)
# ---- Bausteine ---------------------------------------------------------------
## Einem Wagen nachsetzen, bis er steht: 0 abgebrochen, 1 gestoppt, 2 entkommen
func _hetze(f:Fahrzeug,name_:String,text:String,von:int,rund:Array,leben:=85.0)->int:
	var ki:=Streifenwagen.neu(f,"flucht");ki.ziel_ort=Vector3.ZERO;ki.tempo=16.0;ki.route=Spiel.auftraege.g._fluchtweg(von,rund);f.leben=leben;h().fortschritt_name=name_;var t:=0.0;var weit:=0.0
	a._ziel(text,f,{"farbe":Hud.SIGNAL,"hoch":2.4,"nah":0.0});if s().hat_waffe("pistole"):h().hinweis("Im Auto: {auto_zielen} zielen, {auto_schuss} schießen",6.0)
	while is_instance_valid(f) and f.leben>0.0:
		if not await a.warte(.05):return 0
		if not is_instance_valid(ki) or not is_instance_valid(f) or f.leben<=0.0:break
		t+=.05;h().fortschritt_=f.leben/leben;var e:=f.global_position.distance_to(s().global_position);var pl:=0;for x in f.platt:if x:pl+=1
		ki.tempo=(lerpf([14.0,17.0,18.5][Einstellungen.schwer],9.5,clampf((e-12.0)/60.0,0,1))-pl*2.5) if e<95.0 else 5.0;if e<7.0:f.leben-=.1
		if t>75.0:f.leben-=.06
		if ki.fertig or ki.ri>=ki.route.size()-1:ki.fertig=false;ki.route=Spiel.auftraege.g._fluchtweg(int(rund[-1]),[8,9,4,3,2,7,8]);ki.ri=0
		weit=weit+.05 if e>210.0 else 0.0
		if weit>14.0:h().fortschritt_=-1.0;return 2
	h().fortschritt_=-1.0;h().ziele=[];if is_instance_valid(ki):ki.queue_free()
	if is_instance_valid(f):f.steuern(0,0,true);f.verkehr={};f.linear_velocity*=.2
	return 1
## Lampe auf drei Beinen, die alle sechs Sekunden aufleuchtet, wie ein Leuchtfeuer
func _lampe(o:Vector3)->Node3D:
	var k:=a.ding("fass",o,.3);var l:=a.ding("krug",o+Vector3.UP*.9,0.0);l.scale=Vector3.ONE*1.5
	var li:=OmniLight3D.new();li.light_color=Color(1,.90,.70);li.omni_range=26.0;li.name="Licht";k.add_child(li);li.position.y=1.5
	var ku:=MeshInstance3D.new();var sp:=SphereMesh.new();sp.radius=.16;sp.height=.32;ku.mesh=sp;var m:=StandardMaterial3D.new();m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED;ku.material_override=m;ku.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;k.add_child(ku);ku.position.y=1.45;k.set_meta("an",true)
	var t:=k.create_tween().set_loops();t.tween_method(func(x:float)->void:
		var w:=smoothstep(.0,.08,x)*smoothstep(.30,.20,x)*(1.0 if k.get_meta("an") else 0.0);var b_:=Zeit.vor/maxf(Zeit.belichtung*Zeit.anpassung,1.0);li.light_energy=w*b_*22.0;m.albedo_color=Color(1,.93,.76)*(.05+w*b_*9.0),0.0,1.0,6.0)
	return k
func _sturm_an()->void:Zeit.setze(Zeit.stunde,1.0,.85,1.0);Zeit.sturm=1.0;Zeit._wetter_t=900.0
func _sturm_aus()->void:Zeit.sturm=0.0;Zeit._wetter_t=300.0
# ==== 1 Sechs Meter tief ======================================================
func q_k1(sw:Passant)->int:
	var z:=[["Swantje","Ich heiße wie ein Schiff. Oder das Schiff heißt wie ich. Mein Vater fand das lustig."],[ICH,"Die „Swantje Marie“."],["Swantje","Drei Jahre liegt sie jetzt da unten. In der Nacht war das Feuer aus. Wegen deinem Onkel. Das weiß ich inzwischen."]]
	if Folgen.hat("jonte_ja"):z.append(["Swantje","Er war bei uns. Mit einer Kiste voll Geld und einem Gesicht wie ein leerer Eimer. Ich habe ihm Kaffee gemacht. Zwei Löffel Zucker."])
	elif Folgen.hat("jonte_aussage"):z.append(["Swantje","Er hat es zugegeben. Vor allen. Das hat hier noch nie einer gemacht. Die Leute wussten gar nicht, wo sie hinschauen sollen."])
	else:z.append(["Swantje","Bei uns war er nie. Nur einmal lag Geld im Briefkasten. Ohne Absender. Es roch nach Bootslack."])
	z.append_array([["Swantje","Aber eins passt nicht. Mein Vater kannte die Mole im Schlaf. Wenn es dunkel ist, bleibt man draußen und wartet. Der ist nicht gegen Steine gefahren, weil er nichts gesehen hat."],[ICH,"Sondern?"],["Swantje","Weil er etwas gesehen hat. Kannst du tauchen?"]])
	if not await a.gespraech(sw,z):return 0
	if not await a.gehe("Geh auf die Mole, bis das Wrack querab liegt",b(-108,340),7.0):return 0
	h().hinweis("Spring ins Wasser. {ducken} taucht ab, {springen} bringt dich nach oben. Achte auf die Luft.",8.0);Ton.musik("spannung")
	var bo:=a.ding("boje1",Vector3(Szenen.WRACK.x+6.0,-.1,Szenen.WRACK.z+2.0));bo.visibility_range_end=240.0;var w0:=Szenen.WRACK
	for x in [[Vector3(-.6,1.9,.2),"Uhr ansehen","Die Borduhr","Sie steht auf 2:17 Uhr.\nDas Glas ist heil. Das Werk ist ersoffen, nicht zerbrochen.\n\nZwei Uhr siebzehn. Da war das Feuer seit einer Stunde aus."],[Vector3(.7,1.7,.6),"Ruder ansehen","Das Ruder","Hart nach Steuerbord gelegt und mit einem Seil gesichert.\nNiemand sichert ein Ruder, wenn er ausweichen will.\nSo macht man es, wenn man auf etwas zuhält.\n\nDer Kompass zeigt noch die letzte Fahrt: 340 Grad. Zum Strand."],[Vector3(3.2,.7,3.4),"Kiste öffnen","Logbuch, in Öltuch gewickelt","2:05 Uhr. Feuer Haversund in Sicht. Peilung 340.\nSteht heute weiter westlich als sonst. Wird wohl an mir liegen.\n2:11 Uhr. Alle sechs Sekunden, wie es sich gehört. Halte drauf zu.\n\nDanach kommt nichts mehr."]]:
		if not await a.nimm("Untersuche das Wrack der „Swantje Marie“",w0+(x[0] as Vector3),x[1],2.5,{"wasser":true,"hoch":.9,"dy":3.0}):return 0
		if x[1]=="Kiste öffnen":Ton.spiele("fund",-4.0)
		s().luft=maxf(s().luft,30.0);if not await a.zettel(x[2],x[3]):return 0
	if not await a.rede([[ICH,"Ein Feuer. Alle sechs Sekunden. Aber der Turm war aus."],[ICH,"Da hat jemand ein zweites angemacht. An der falschen Stelle."]]):return 0
	var l:=[a.gegner("Construction_Male_03",-114,333,2.2,"schlaeger",62.0),a.gegner("Security_Male_01",-103,344,2.2,"schlaeger",62.0)];for e in l:e.a=Gegner.A.FEST
	if not await a.gehe("Kletter zurück auf die Mole",b(-108,338),8.0,{"dy":2.2}):return 0
	if not await a.rede([["Mann im Anorak","Baden verboten. Anordnung vom Rathaus."],[ICH,"Seit wann?"],["Mann im Anorak","Seit du nass bist."]]):return 0
	Ton.musik("kampf");_treffer(l);if not await a.besiege("Räum die Badeaufsicht aus dem Weg",l):return 0
	Ton.musik("");if not await a.nimm("Sieh nach, wer sie geschickt hat",l[0].global_position,"Zettel aus der Tasche ziehen",2.6):return 0
	Ton.spiele("papier",-6.0);if not await a.zettel("Ein Dienstzettel","Stadt Haversund, Der Stadtsyndikus\n\nZwei Mann zur Mole. Es wird nicht getaucht.\nAuch nicht aus Versehen.\n\ngez. Dr. Harms"):return 0
	if not await a.sprich("Bring Swantje das Logbuch",sw,[["Swantje","„Wird wohl an mir liegen.“ Das hat er immer gesagt. Bei allem. … Lag es nicht. Lag es nie."],[ICH,"Jemand hat ihn auf die Steine gewinkt, Swantje. Mit einer Lampe."],["Swantje","Dann will ich wissen, wer. Und dann will ich, dass der eine Weile in die Sonne schaut. Ohne Mütze."]]):return 0
	var w:=await a.wahl("Was passiert mit dem Logbuch?",["Es gehört dir, Swantje","Inken soll es drucken","Kein Wort zu niemandem. Er soll sich sicher fühlen"]);if w<0:return 0
	match w:
		0:Folgen.merke("log_swantje");Folgen.plus({"hafen":2});if not await a.gespraech(sw,[["Swantje","Danke. Ich lese es heute Abend. Und morgen noch einmal. Seine Schrift war furchtbar, das dauert."]]):return 0
		1:Folgen.merke("log_inken");Folgen.merke("harms_gewarnt");Folgen.plus({"presse":2});Spiel.meldung("LOGBUCH AUS DEM WRACK: WER MACHTE DAS ZWEITE LICHT?")
		2:Folgen.merke("log_still");if not await a.gespraech(sw,[["Swantje","Ich kann schweigen. Ich habe drei Jahre geübt."]]):return 0
	Folgen.post("Levke","Hier ist die alte Levke. Dreihundertvierzig Grad, sagt Swantje? Das ist nicht der Turm, das ist der Strand. Komm vorbei. Ich habe damals etwas gesehen und für Alter gehalten.",30.0);return 1
# ==== 2 Die andere Lampe ======================================================
func q_k2(le:Passant)->int:
	if not await a.gespraech(le,[["Levke","Mein Vater war Leuchtturmwärter. Alle sechs Sekunden ein Schlag. Das zählt man im Schlaf mit, ein Leben lang."],["Levke","In der Nacht bin ich aufgewacht, weil es stimmte. Eins, zwei, drei, vier, fünf, Licht. Nur kam es aus dem falschen Fenster."],[ICH,"Vom Strand."],["Levke","Von den Dünen im Westen. Ich dachte, jetzt geht es los, Levke, jetzt wirst du wunderlich. Also habe ich nichts gesagt. Das werfe ich mir vor."],["Levke","Und gestern Nacht hat es wieder gestimmt."]]):return 0
	if not await a.zeitsprung(23.6,"23:36 Uhr, in den Dünen",b(-352,236),PI*.5):return 0
	Spiel.fahndung_aus=true;Ton.musik("spannung");var o:=b(-400,262);var k:=_lampe(o);var gz:=[0];var l:=[]
	for x in [["Security_Male_01",-396,258,2.2],["Construction_Male_07",-403,259,-2.0]]+([["Male_Adult_09",-392,268,0.0]] if Folgen.hat("harms_gewarnt") else []):
		var e:=a.gegner(x[0],x[1],x[2],x[3],"schlaeger",64.0);e.folgt_nicht=true;e.entdeckt_neu.connect(func():gz[0]+=1);l.append(e)
	h().hinweis("Da zählt jemand mit. Schleich dich heran, dann hörst du mehr. {ducken} ducken",6.0);var nah:=[false]
	if not await a.gehe("Folge dem falschen Licht",o,12.5,{"je":func()->bool:nah[0]=gz[0]==0;return true}):return 0
	if gz[0]==0:
		Folgen.merke("belauscht");if not await a.rede([["Mann an der Lampe","… vier, fünf, Licht. Eins, zwei …"],["Zweiter Mann","Warum üben wir das eigentlich? Ich kann bis sechs."],["Mann an der Lampe","Harms sagt, Wahlnacht. Da kommt die „Nordstern“ mit der Prüferin vom Land an Bord. Und mit ihren Akten. Und dann kommt sie eben nicht."],["Zweiter Mann","Vier, fünf … jetzt hast du mich rausgebracht."]]):return 0
	else:if not await a.rede([["Mann an der Lampe","Da ist wer! Licht aus! Nein, an! Ich will sehen, wen ich haue!"]]):return 0
	Ton.musik("kampf");_treffer(l);if not await a.besiege("Schnapp dir die Lampenwärter",l):return 0
	Ton.musik("");if not await a.nimm("Untersuche die Lampe",k,"Lampe untersuchen",2.2,{"hoch":1.5}):return 0
	Ton.spiele("papier",-6.0);if not await a.zettel("Ein Schild am Lampenfuß","Eigentum der Stadt Haversund\nInventar Nr. 212\n\nAusgegeben an: Dr. Harms, Stadtsyndikus\nZweck: „Gartenfest“\nAusgabe quittiert: Pohl, Bürodiener\n\nDas Datum ist der Tag vor dem Unglück."):return 0
	var opt:=["Mitnehmen. Das ist ein Beweis","Mit dem Stiefel ausmachen. Für immer","Stehen lassen und den Docht kürzen"];var w:=await a.wahl("Die Lampe blinkt weiter. Alle sechs Sekunden.",opt);if w<0:return 0
	k.set_meta("an",w==2);Folgen.merke(["lampe_beweis","lampe_kaputt","lampe_falle"][w])
	match w:
		0:Folgen.plus({"wache":1});s().fig.tu("aufheben",1.0)
		1:Ton.spiele("glasbruch1",-2.0);Folgen.plus({"hafen":1});Folgen.merke("harms_gewarnt")
		2:if not await a.rede([[ICH,"Noch zehn Minuten Docht. Dann steht ihr im Dunkeln. Genau wie die „Swantje Marie“."]]):return 0
	var l2:=a.person("Levke",b(-354,236),-1.57,"stehen1")
	if not await a.sprich("Erzähl es Levke",l2,[["Levke","Harms. Der kleine Harms! Dem habe ich mal eine Flaschenpost geschenkt. Er hat das Pfand verlangt."],[ICH,"Er hat zwei Männer auf dem Gewissen."],["Levke","Und dein Onkel hat drei Jahre geglaubt, er wäre es. Sag es ihm. Heute noch. Sonst sage ich es, und ich bin nicht so sanft."]]):return 0
	if Folgen.hat("jonte_bruch"):
		var wj:=await a.wahl("Levke hat Jontes Adresse. In Dänemark.",["Schreib ihm: Komm nach Hause, Onkel","Er weiß, wo er uns findet"]);if wj<0:return 0
		if wj==1:return 1
		Folgen.post("Jonte","Mika? Ich bin in Dänemark. Levke hat mich gefunden, frag mich nicht wie. … Ein zweites Licht, sagt sie. Ich habe es trotzdem ausgelassen, meins. Aber … danke, dass ihr nachgesehen habt. Ich glaube, ich komme zurück.",60.0);Folgen.merke("jonte_zurueck");return 1
	Folgen.post("Jonte","Levke war hier. Sie hat gebrüllt, und dann hat sie mich umarmt. … Ein zweites Licht. Drei Jahre, Mika. Ich habe jede Nacht bis sechs gezählt.",50.0)
	return 1
# ==== 3 Harms haelt Kurs ======================================================
func q_k3(ik:Passant)->int:
	var g:=gegenkandidat();var gk:=_kurz(g)
	if not await a.gespraech(ik,[["Inken Sörgel","Der Bürgermeister ist zurückgetreten. „Gesundheitliche Gründe.“ Er ist gesund, aber das Kassenbuch war es nicht."],["Inken Sörgel","Dr. Harms will das Amt. Spruch: „Harms hält Kurs.“ Er hat sogar das Schweigen im Saal bezahlt."],[ICH,"Auf die Mole hält er Kurs. Wer tritt gegen ihn an?"],["Inken Sörgel",{"Frauke":"Frauke. Sie hat gesagt, sie macht es nur, wenn sie die Schürze anbehalten darf.","Wachtmeisterin Tietje":"Tietje. Sie sagt, wenn sie schon aufräumt, dann auch den Keller.","Hauke Tamms":"Hauke. Er weiß es noch nicht genau. Wir haben ihn vorgeschlagen, als er auf dem Klo war."}[g]],["Inken Sörgel","Und auf der Liste steht noch ein Name. Mit Bleistift. Deiner."]]):return 0
	var o:=["%s unterstützen"%gk,"Den Bleistift nachziehen. Ich trete selbst an"];if Folgen.wert("nord")>=1 or Folgen.hat("ende_nord"):o.append("Harms zahlt 200 Taler. Harms hält Kurs")
	var w:=await a.wahl("Wer soll Haversund regieren?",o);if w<0:return 0
	match w:
		0:Folgen.merke("kand_rival");Folgen.plus({"hafen":1})
		1:Folgen.merke("kand_selbst");if not await a.gespraech(ik,[["Inken Sörgel","Du weißt, dass man da vormittags anwesend sein muss?"],[ICH,"Jeden?"],["Inken Sörgel","Ich sage es ihnen schonend."]]):return 0
		2:Folgen.merke("kand_harms");Folgen.plus({"hafen":-3,"nord":2,"presse":-2});s().geld+=200;Ton.spiele("kasse",-4.0);if not await a.gespraech(ik,[["Inken Sörgel","… Das meinst du ernst."],[ICH,"Zweihundert Taler ernst."],["Inken Sörgel","Dann nimm die Plakate selbst. Ich fasse die nicht an."]]):return 0
	stimmen(0);var n:=0;var orte:=[[-12,184.6,"am Kai"],[98,184.6,"am Kai, hinten"],[30,3,"am Marktplatz"],[-27,-60,"vor dem Rathaus"]];var gestoert:=false
	for x in orte:
		var p:=b(x[0],x[1]);if not await a.nimm("Kleb ein Plakat an die Litfaßsäule %s  (%d von 4)"%[x[2],n],p,"Plakat ankleben",2.6,{"hoch":2.0}):return 0
		s().fig.tu("greifen",1.0);Ton.spiele("papier",-3.0);n+=1;if not await a.warte(.8):return 0
		if n==2 and not gestoert:
			gestoert=true;var l:=[a.gegner("Delivery_Male_01",x[0]+9.0,x[1]+2.0,1.57,"schlaeger",60.0),a.gegner("Construction_Male_08",x[0]+11.0,x[1]+3.2,1.57,"schlaeger",60.0)];for e in l:e.a=Gegner.A.FEST
			if not await a.rede([["Plakatkleber",("Das ist unsere Säule. Harms hält Kurs, und du hältst Abstand." if not Folgen.hat("kand_harms") else "Du klebst für den? Mein Bruder war auf der „Swantje Marie“!")]]):return 0
			var w2:=await a.wahl("Zwei Plakatkleber, ein Eimer Kleister.",["Den Eimer umtreten","Ihr kriegt die Rückseite","Zwanzig Taler, und ihr klebt für uns"] if s().geld>=20 else ["Den Eimer umtreten","Ihr kriegt die Rückseite"]);if w2<0:return 0
			match w2:
				0:
					Ton.musik("kampf");_treffer(l);if not await a.besiege("Klär die Eigentumsverhältnisse an der Säule",l):return 0
					Ton.musik("");stimmen(-1)
				1:Folgen.merke("saeule_geteilt");stimmen(1);if not await a.rede([["Plakatkleber","Die Rückseite? … Da ist mehr Schatten. Einverstanden."]]):return 0
				2:s().geld-=20;stimmen(1);if not await a.rede([["Plakatkleber","Zwanzig? Harms zahlt acht. Und der Kleister ist eigener."]]):return 0
	return await _marktrede(g,gk)
func _marktrede(g:String,_gk:String)->int:
	if not await a.zeitsprung(17.0,"17 Uhr, Kundgebung auf dem Markt",b(-4.0,-9.0),PI):return 0
	var harms:=Folgen.hat("kand_harms");var leute_:=[]
	for i in 11:var w:=-.95+i*.19;leute_.append(statist(b(-4.0+sin(w)*(6.0+(i%3)*1.3),-9.0+cos(w)*(6.0+(i%3)*1.3)),PI+w+PI,["stehen1","hoeren1","hoeren2","warten"][i%4]))
	for p in leute_:p.schau(b(-4.0,-9.0)+Vector3.UP*1.5)
	if not Folgen.hat("kand_selbst"):a.person("Dr. Harms" if harms else g,b(-6.0,-9.8),PI,"hoeren1")
	Ton.musik("titel");var punkte:=0
	if not await a.rede([["Inken Sörgel","Haversund! Mika Reents hat das Wort! Kurz, bitte, der Fisch wird warm!"]]):return 0
	var fragen:=[["Hafenarbeiter","Sechs Wochen ohne Lohn hatten wir schon! Was machst du anders?",["Lohn am Freitag. Und wenn keiner da ist, zahle ich ihn eigenhändig","Man muss auch die Lage der Wirtschaft sehen","Mehr Bänke"],[2,-1,1],["Eigenhändig! Das will ich sehen! Freitag!","Die Wirtschaft? Die heißt bei uns Anker und hat ab fünf auf!","Bänke … also gegen Bänke habe ich nichts."]],
		["Frau Petersen","Der Turm frisst Strom! Wer bezahlt das?",["Alle ein bisschen. Dafür kommen alle nach Hause","Dann eben nachts aus","Wir verlangen Eintritt. 212 Stufen, ein Taler"],[2,-2,1],["Alle nach Hause. … Mein Mann kam auch mal nicht. Gut. Einverstanden.","NACHTS? Wann denn sonst, mittags?!","Ein Taler! Dafür will ich oben Kaffee!"]],
		["Zwischenrufer","Reents! Dein Onkel hat das Feuer ausgemacht! Zwei Mann sind tot!",["Ja, hat er. Und er steht dazu. Fragt Harms nach dem zweiten Licht" if not harms else "Darum geht es heute nicht","Lüge! Alles Lüge!","Komm nach vorn und sag das noch mal"],[3 if not harms else -1,-3 if Folgen.hat("jonte_bloss") else -1,0],["… Welches zweite Licht? He! WELCHES ZWEITE LICHT?" if not harms else "Doch! Genau darum geht es!","Es stand in der Zeitung! Mit Bild!" if Folgen.hat("jonte_bloss") else "Wer schreit, hat unrecht. Oder Durst.","Ich … ich höre von hier ganz gut."]]]
	for f in fragen:
		var wer:Passant=leute_[punkte*3%11 if punkte>0 else 4];wer.fig.spiele("reden_eifrig",.3)
		if not await a.rede([[f[0],f[1]]]):return 0
		var w:=await a.wahl("%s will eine Antwort."%f[0],f[2]);if w<0:return 0
		var pk:int=f[3][w];punkte+=pk;for p in leute_:if is_instance_valid(p):p.fig.spiele(("jubeln" if pk>=2 else ("ja" if pk>0 else "nein")) if randf()<.7 else "hoeren1",.3)
		if not await a.rede([[f[0],f[4][w]]]):return 0
		for p in leute_:if is_instance_valid(p):p.fig.spiele("hoeren1",.5)
	stimmen(punkte/2+(1 if punkte>5 else 0));Folgen.merke("rede_gut",punkte>=4)
	Spiel.meldung("KUNDGEBUNG AM MARKT: "+("REENTS REDET, LEUTE HÖREN ZU, BEIDES NEU" if punkte>=4 else ("LAUWARMER BEIFALL, WARMER FISCH" if punkte>=0 else "REDE GEHT UNTER, REDNER FAST AUCH")))
	Ton.musik("");return 1 if await a.rede([["Inken Sörgel",["Hm. Man hat dich gehört. Das ist nicht dasselbe wie verstanden.","Das war gut. Unheimlich gut. Hast du geübt? Du hast geübt."][1 if punkte>=4 else 0]]]) else 0
# ==== 4 Der Mann mit dem Knie =================================================
func q_k4(ti:Passant)->int:
	var weg:=Folgen.hat("umschlag_weg")
	if not await a.gespraech(ti,[["Wachtmeisterin Tietje","Pohl hat die Lampe ausgegeben. Der Bürodiener. Seine Unterschrift, sein Stempel, sein Knie."],["Wachtmeisterin Tietje","Und seit gestern ist er weg. Die Wohnung offen, der Kaffee warm. Seine Schwester sagt, er redet oft von der alten Funkhütte im Tannenwald."],[ICH,"Sucht Harms ihn auch?"],["Wachtmeisterin Tietje","Zwei Wagen sind heute früh nach Norden. Ohne Angelzeug."]]+([["Wachtmeisterin Tietje","Er ist übrigens nicht gut auf Sie zu sprechen. Irgendetwas mit einem Umschlag."]] if weg else [])):return 0
	if not await a.gehe("Fahr in den Tannenwald und finde die Funkhütte",b(-19.6,-433.0),14.0,{"dy":8.0}):return 0
	var po:=a.person("Bürodiener Pohl",b(-19.6,-432.0),0.0,"nervoes")
	if weg:
		if not await a.sprich("Rede mit Pohl",po,[["Bürodiener Pohl","Sie! Sechzig Taler und ein Zettel! Elf Jahre habe ich getragen, und dann kommen Sie, und ich habe nichts mehr zu tragen!"]]):return 0
		var w:=await a.wahl("Pohl hält einen Spaten.",["Hier sind sechzig. Es tut mir leid","Sie waren der Bote für Verbrecher. Seien Sie froh"] if s().geld>=60 else ["Es tut mir leid. Wirklich","Sie waren der Bote für Verbrecher. Seien Sie froh"]);if w<0:return 0
		if w==0:
			if s().geld>=60:s().geld-=60
			Folgen.merke("pohl_versoehnt");if not await a.gespraech(po,[["Bürodiener Pohl","… Es ist nicht das Geld. Doch, es ist auch das Geld. Danke."]]):return 0
		else:if not await a.gespraech(po,[["Bürodiener Pohl","Froh! Ich sitze in einem Wald! Ich bin allergisch gegen Wald!"]]):return 0
	elif not await a.sprich("Rede mit Pohl",po,[["Bürodiener Pohl","Oh, Gott sei Dank. Sie. Ich dachte schon, es wäre jemand."],[ICH,"Das Knie?"],["Bürodiener Pohl","Tut weh, wenn ich lüge. In letzter Zeit konnte ich kaum noch laufen."]]):return 0
	if not await a.gespraech(po,[["Bürodiener Pohl","Dr. Harms wollte eine Lampe. Für ein Gartenfest, im November. Ich habe das eingetragen. Ich trage alles ein."],["Bürodiener Pohl","Am nächsten Morgen kam er mit nassen Schuhen. Er hat mich gefragt, wie spät es ist, und dann hat er gesagt: „Nein, Pohl. Viel früher.“"],[ICH,"Warum das alles? Wegen zwei Fischern?"],["Bürodiener Pohl","Der Kapitän hatte die Kisten mit dem Bernstein gesehen. Er wollte am Morgen zum Boten. Zur Zeitung, meine ich. Nicht zu mir. Zu mir will nie jemand."]]):return 0
	Ton.spiele("motor",-8.0);if not await a.rede([["Bürodiener Pohl","Hören Sie das? Das sind keine Rehe. Rehe fluchen nicht."]]):return 0
	po.ruhe="hocken";po.fig.spiele("hocken",.3);var l:=[]
	for x in [["Construction_Male_03",-36,-446],["Security_Male_01",-6,-448],["Male_Adult_09",-40,-430],["Construction_Male_07",2,-436]]:l.append(a.gegner(x[0],x[1],x[2],0.0,"schlaeger",62.0))
	Ton.musik("kampf");_treffer(l);if not await a.besiege("Beschütz Pohl",l):return 0
	Ton.musik("");po.ruhe="stehen1";po.fig.spiele("stehen1",.4)
	if not await a.sprich("Hilf Pohl auf",po,[["Bürodiener Pohl","Alle vier! Und ich habe einen davon mit dem Spaten bedroht! Innerlich."],[ICH,"Die kommen wieder. Wir müssen los. Und Sie müssen reden."]]):return 0
	var w3:=await a.wahl("Wem soll Pohl es erzählen?",["Tietje. Mit Protokoll und Stempel","Inken. Morgen weiß es die ganze Stadt","Niemandem. Levke versteckt ihn bis zur Wahl"]);if w3<0:return 0
	var hin:Vector3=[b(243,-90),strasse(10,78),strasse(-331,186)][w3]
	if not await a.zeitsprung(fmod(Zeit.stunde+.4,24.0),"Am Waldrand",b(121,-345),0.0):return 0
	var v:=a.auto("gelaende",b(126,-349),PI,1);v.kraft=6900.0;v.v_max=33.0;v.robust=1.8;v.fahrgast("Business_Male_06");var ver:Array[Streifenwagen]=[];var t:=[0.0,false];Spiel.fahndung_aus=true
	var je:=func()->bool:
		if s().auto==v:t[0]+=.05
		if not t[1] and t[0]>7.0:t[1]=true;ver.append(_verfolger(v.global_position+v.global_basis.z*50.0,18.5));Ton.musik("jagd");a.rede([["Bürodiener Pohl","Da ist einer hinter uns! Fahren Sie! Aber schütteln Sie mich nicht, ich bin Beweismittel!"]])
		return true
	var aus:=[false];if not await _fahre_weiter(v,"Bring Pohl "+["zur Stadtwache","zu Inken in die Altstadt","zu Levke an den Strand"][w3],hin,11.0,je,aus):return 0
	Ton.musik("");for k in ver:if is_instance_valid(k) and is_instance_valid(k.auto):k.auto.steuern(0,0,true);k.queue_free()
	if s().auto:s().aussteigen(true)
	if aus[0]:
		Folgen.merke("pohl_klinik");Folgen.plus({"wache":-1});Spiel.meldung("UNFALL IM NORDEN: BÜRODIENER MIT GEBROCHENEM KNIE. DEM ANDEREN")
		Folgen.post("Bürodiener Pohl","Klinik, Station zwei. Jetzt sind es beide Knie. Ich sage aus, sobald ich stehen kann. Das hat Dr. Harms auch gesagt: Sobald Sie stehen können, Pohl. Er hat Blumen mitgebracht. Ich habe Angst vor Blumen.",40.0);return 2
	if is_instance_valid(v):v.leeren()
	match w3:
		0:
			Folgen.merke("pohl_wache");Folgen.plus({"wache":3});var t2:=a.person("Wachtmeisterin Tietje",b(234.6,-95.5),-1.57,"stehen1")
			if not await a.sprich("Übergib Pohl an Tietje",t2,[["Wachtmeisterin Tietje","Er diktiert schon. Mit Komma. Ich bekomme einen Haftbefehl, aber erst nach der Wahl. Der Richter kandidiert für den Rat."],[ICH,"Nach der Wahl ist Harms Bürgermeister."],["Wachtmeisterin Tietje","Dann sorgen Sie dafür, dass er es nicht wird."]]):return 0
		1:
			Folgen.merke("pohl_presse");Folgen.merke("harms_gewarnt");Folgen.plus({"presse":3});Spiel.meldung("„NEIN, POHL. VIEL FRÜHER“: BÜRODIENER BELASTET STADTSYNDIKUS HARMS");stimmen(0)
			var i2:=a.person("Inken Sörgel",s().global_position+Vector3(2.0,0,1.2),0.0,"notiz");if not await a.sprich("Übergib Pohl an Inken",i2,[["Inken Sörgel","Herr Pohl, setzen Sie sich. Von Anfang an. Und bitte mit den nassen Schuhen."],["Inken Sörgel","Mika, das wird die erste Ausgabe, die ich selbst zweimal kaufe."]]):return 0
		2:
			Folgen.merke("pohl_versteckt");Folgen.plus({"hafen":1});var l3:=a.person("Levke",b(-331,206),0.0,"stehen1")
			if not await a.sprich("Übergib Pohl an Levke",l3,[["Levke","Kann er Kartoffeln schälen?"],[ICH,"Er kann alles eintragen."],["Levke","Dann trägt er ein, wie viele er geschält hat. Hier sucht ihn keiner. Mich sucht ja auch keiner."]]):return 0
	return 1
# ==== 5 Nacht der Stimmen =====================================================
func q_k5(bs:Passant)->int:
	var harms:=Folgen.hat("kand_harms")
	if not await a.gespraech(bs,[["Volontär Bosse","Ich sollte nur zählen! Vier Urnen! Markt, Strand, Vorort, Hafen! Ich habe dreimal gezählt, und es sind drei!"],[ICH,"Die vom Hafen fehlt."],["Volontär Bosse","Vierhundertzwölf Stimmen! Ein Lieferwagen hat sie abgeholt! Mit Quittung! Auf der Quittung steht „Mfg“!"]]+([["Volontär Bosse","Und Sie … Sie kleben doch für Harms. Oh nein. Sind Sie jetzt … gut oder schlecht?"],[ICH,"Das entscheide ich unterwegs."]] if harms else [[ICH,"Wo ist er hin?"],["Volontär Bosse","Richtung Osten! Nehmen Sie den Flitzer von der Redaktion! Er zieht nach links! Politisch auch!"]])):return 0
	if not await a.zeitsprung(21.6,"21:36 Uhr, Wahlnacht",b(20,-70),-PI*.5):return 0
	Spiel.fahndung_aus=true;var n:=Spiel.netz;var sp:Dictionary=n.spuren[n.route(7,8)[0]];var pk:PackedVector3Array=sp.p;var auf:=func(m:float)->Array:var p0:=Verkehr.punkt(pk,m);var r:=Verkehr.punkt(pk,m+2.0)-p0;return [p0,atan2(-r.x,-r.z),r.normalized()]
	var x1:Array=auf.call(22.0);var x2:Array=auf.call(58.0);var au:=a.auto("flitzer",x1[0],x1[1],2);au.kraft=7200.0;au.v_max=36.0;au.robust=1.6;au.licht_an=true;s().einsteigen(au);Spiel.auto_gesperrt=true;Ton.musik("jagd")
	var f:=a.auto("lieferwagen",x2[0],x2[1],0);f.licht_an=true;f.setz_hinein(Figur.neu("Delivery_Male_01"),0);f.linear_velocity=(x2[2] as Vector3)*8.0
	var e:=await _hetze(f,"Lieferwagen","Stopp den Lieferwagen mit der Urne: rammen oder auf die Reifen schießen",8,[13,14,9,8,7,12,13,8,3,2,7,8]);Spiel.auto_gesperrt=false
	if e==0:return 0
	Ton.musik("");if e==2:
		Folgen.merke("urne_verloren");Folgen.plus({"presse":-1});Spiel.meldung("WAHLURNE VERSCHWUNDEN: HAFEN WÄHLT ZWEIMAL ODER GAR NICHT");if s().auto:s().aussteigen(true)
		Folgen.post("Volontär Bosse","Man hat sie gefunden. Im Hafenbecken. Die Stimmen sind … weich. Frau Sörgel sagt, es ist nicht meine Schuld. Sie hat es sehr laut gesagt.",40.0);return 2
	if not await a.warte(1.4):return 0
	if s().auto:s().aussteigen(true)
	var ort_:=f.global_position+f.global_basis.z*(float(f.d.L)+1.0) if is_instance_valid(f) else s().global_position;ort_=b(ort_.x,ort_.z)
	# Steht der Wagen im Zaun oder an einer Wand, liegt die Urne trotzdem da, wo man hinkommt
	if not await a.warte(.3):return 0
	var np:=Navi.aktuell.punkt(ort_);var we:=Navi.aktuell.weg(s().global_position,np);ort_=np if np.distance_to(ort_)<6.0 and we.size()>1 and we[we.size()-1].distance_to(np)<1.5 else b(s().global_position.x+s().vorn().x*1.3,s().global_position.z+s().vorn().z*1.3)
	var ur:=a.ding("kiste2",ort_,.4);ur.scale=Vector3.ONE*.55
	if not await a.nimm("Hol die Urne von der Ladefläche",ur,"Urne nehmen",2.6,{"hoch":1.0}):return 0
	s().fig.tu("aufheben",1.0);Ton.spiele("klotz",-5.0);var o:=["Ungeöffnet ins Rathaus bringen","Den Deckel anheben. Nur gucken"];if harms:o.append("Ab ins Hafenbecken damit")
	var w:=await a.wahl("Vierhundertzwölf Stimmen, und niemand sieht zu.",o);if w<0:return 0
	if w==1:
		if not await a.zettel("Obenauf liegen ein paar Zettel","„%s“\n„%s“\n„%s, aber nur mit Bänken“\n„Der Leuchtturm“\n„Ist das hier für die Post?“\n„%s“ (mit Herz)\n\nDaneben liegt ein Bleistift. Er ist gespitzt."%(["Harms",_kurz(kandidat()),_kurz(gegenkandidat()),_kurz(kandidat())] if not harms else ["Harms",_kurz(gegenkandidat()),_kurz(gegenkandidat()),_kurz(gegenkandidat())])):return 0
		var w2:=await a.wahl("Der Bleistift liegt gut in der Hand.",["Deckel zu","Sechzig Kreuze. Merkt keiner"]);if w2<0:return 0
		if w2==0:Folgen.merke("urne_ehrlich")
		else:Folgen.merke("urne_gefaelscht");Folgen.plus({"presse":-1})
	elif w==0:Folgen.merke("urne_ehrlich");Folgen.plus({"presse":1})
	else:Folgen.merke("urne_versenkt");Folgen.plus({"hafen":-3,"nord":1});Ton.spiele("platsch",-2.0)
	if w!=2:
		var b2:=a.person("Volontär Bosse",b(24,-71),PI,"nervoes")
		if not await a.sprich("Bring die Urne ins Rathaus",b2,[["Volontär Bosse","Vier! Es sind wieder vier! Ich könnte Sie küssen! Ich meine: Quittung?"],[ICH,"Schreib „Mfg“ drauf."]]+([["Volontär Bosse","Komisch. Da sind auffällig viele Kreuze mit demselben Schwung."],[ICH,"Hafenleute. Die sind sich einig."]] if Folgen.hat("urne_gefaelscht") else [])):return 0
	else:Folgen.post("Volontär Bosse","Es bleibt bei drei Urnen. Der Hafen hat dann eben nicht gewählt, sagt Dr. Harms. Er hat dabei meine Schulter getätschelt. Ich habe geduscht.",35.0)
	Folgen.post("Hauke Tamms","Mika. Hauke. Komm zur Kaimauer. Es zieht Wind auf, richtiger. Und irgendetwas stimmt mit dem Turm nicht.",40.0);return 1
# ==== 6 Feuer an, Feuer aus ===================================================
func q_k6(hk:Passant)->int:
	var jonte:=not Folgen.hat("jonte_bruch") or Folgen.hat("jonte_zurueck");var hilfe:=jonte or Folgen.hat("hauke_freund");var tietje:=Folgen.hat("pohl_wache") or Folgen.hat("tietje_freund") or Folgen.wert("wache")>=3;var falle:=Folgen.hat("lampe_falle")
	if not await a.gespraech(hk,[["Hauke Tamms","Die „Nordstern“ ist überfällig. Dreißig Leute an Bord. Und die Prüferin vom Land, mit einem Koffer voll Fragen an Dr. Harms."],["Hauke Tamms","Und jetzt schau zum Turm."],[ICH,"Er ist aus."],["Hauke Tamms","Seit zehn Minuten. Und jetzt schau zum Strand."]]):return 0
	if not await a.zeitsprung(23.4,"23:24 Uhr, Sturm",b(-143,196),PI):return 0
	Leuchtfeuer.aus();_sturm_an();Spiel.fahndung_aus=true;Ton.musik("finale");var k:=_lampe(b(-400,262))
	var schiff:=a.ding("kutter1",Vector3(-60,-.2,760),0.0);schiff.scale=Vector3.ONE*3.6;(schiff as GeometryInstance3D).visibility_range_end=2000.0;var sl:=OmniLight3D.new();sl.omni_range=30.0;sl.light_color=Color(1,.75,.45);sl.light_energy=9.0*Zeit.vor/maxf(Zeit.belichtung*Zeit.anpassung,1.0);schiff.add_child(sl);sl.position.y=4.0
	var kurs:=schiff.create_tween();kurs.tween_property(schiff,"global_position",Vector3(-240,-.2,520),260.0)
	var zu:=func()->int:_sturm_aus();Leuchtfeuer.an(Spiel.welt);return 0
	if not await a.rede([["Hauke Tamms",("Alle sechs Sekunden, vom Strand! Die halten auf das falsche Feuer zu!" if falle else "Er hat eine neue Lampe! Alle sechs Sekunden, vom Strand! Die halten auf das falsche Feuer zu!")]]+([["Hauke Tamms","Dein Onkel ist hier, Mika. Er sagt, 212 Stufen schafft er noch. Einmal."]] if jonte else ([["Hauke Tamms","Ich gehe hoch, wenn du willst. 212 Stufen. Ich habe es dir beim Angeln versprochen. Du hast es nur nicht gemerkt."]] if hilfe else [["Hauke Tamms","Ich würde ja selbst. Aber mein Rücken und 212 Stufen, das wird nichts vor Weihnachten."]]))+([["Hauke Tamms","Und Tietje steht mit laufendem Motor an der Promenade."]] if tietje else [])):return zu.call()
	var w:=await a.wahl("Draußen ein Schiff. Am Strand Dr. Harms.",["Zum Turm. Das Feuer muss an","Zum Strand. Harms darf nicht entkommen"]);if w<0:return zu.call()
	var gut:=0
	if w==0:gut=await _k6_turm(k,schiff)
	else:gut=await _k6_strand(k,falle,tietje)
	if gut==0:_sturm_aus();Leuchtfeuer.an(Spiel.welt);return 0
	if w==0:
		if gut==1:Folgen.merke("schiff_gerettet")
		else:Folgen.merke("schiff_verloren")
		if tietje:Folgen.merke("harms_gefasst")
		else:Folgen.merke("harms_weg")
	elif hilfe:Folgen.merke("schiff_gerettet");Folgen.merke("jonte_feuer" if jonte else "hauke_feuer")
	else:Folgen.merke("schiff_verloren")
	return await _wahltag(w==0,jonte,tietje)
func _k6_turm(_k:Node3D,schiff:Node3D)->int:
	var l:=[];for x in [["Security_Male_01",-140,288],["Male_Adult_09",-106,341],["Construction_Male_07",-60,374]]:var e:=a.gegner(x[0],x[1],x[2],0.0,"schlaeger",58.0);l.append(e)
	var t:=[[190.0,165.0,140.0][Einstellungen.schwer]];var je:=func()->bool:t[0]=maxf(0.0,t[0]-a._dt);h().zeit_bis=t[0];return true
	h().hinweis("Du musst nicht jeden umhauen. Du musst nur schneller sein.",5.0);if not await a.nimm("Lauf zum Leuchtturm, bevor das Schiff auf die Steine läuft",Vector3(-25.6,2.7,387.9),"Hinaufsteigen",2.4,{"je":je}):return 0
	var recht:bool=t[0]>0.0;Ton.spiele("tuer_auf",-3.0);s().fest(true);await h().blende(1.0,.6);s().fest(false);s().versetze(Spiel.ort("leuchtturm","oben")+Vector3.UP*.05,PI);h().blende(0.0,.8)
	if not await a.nimm("Leg den Hebel um",Spiel.ort("leuchtturm","licht")-Vector3.UP*1.3,"Leuchtfeuer einschalten",4.2,{"dy":4.0,"je":je}):return 0
	recht=recht and t[0]>0.0;h().zeit_bis=-1.0;Ton.spiele("hebel",-2.0);var lf:=Leuchtfeuer.an(Spiel.welt);lf.rotation.y=2.6
	Spiel.in_gespraech=true;s().fest(true);h().leiste=1.0;var sp:=schiff.global_position;Spiel.kamera.fliege([[Vector3(-46,27,404),Vector3(-26,26,392)],[Vector3(-70,30,420),sp],[sp+Vector3(40,9,-50),sp+Vector3.UP*4.0],[sp+Vector3(-34,6,-46),sp+Vector3.UP*4.0]],17.0);a.spaeter(3.0,func():Ton.spiele("nebelhorn",-3.0))
	a.rede([["Funk der „Nordstern“","Haversund, hier Nordstern! Wir haben zwei Feuer! Eins muss lügen! … Turm steht! Ruder hart Backbord!"],["Funk der „Nordstern“","Wir sind frei! Wir sind frei, ihr verrückten Landratten!" if recht else "Grundberührung! Wir sitzen auf! Alle Mann an Deck, alle wohlauf, aber der Koffer schwimmt!"]])
	while not Spiel.kamera.flug_fertig():if not await a.warte(.05):Spiel.in_gespraech=false;h().leiste=0.0;Spiel.kamera.frei();return 0
	Spiel.in_gespraech=false;h().leiste=0.0;s().fest(false);Spiel.kamera.frei();return 1 if recht else 2
func _k6_strand(k:Node3D,falle:bool,tietje:bool)->int:
	if not await a.zeitsprung(23.6,"23:36 Uhr, am Strand",b(-352,236),PI*.5):return 0
	_sturm_an();var l:=[];var viele:=2 if falle else (5 if Folgen.hat("harms_gewarnt") else 4)
	for x in [["Security_Male_01",-394,259],["Construction_Male_07",-405,258],["Male_Adult_09",-398,269],["Construction_Male_03",-388,265],["Security_Female_01",-410,266]].slice(0,viele):l.append(a.gegner(x[0],x[1],x[2],-1.57,"schlaeger",64.0))
	if falle:
		k.set_meta("an",false);if not await a.rede([["Mann an der Lampe","Vier, fünf … nichts. Vier, fünf … NICHTS! Der Docht ist weg!"],["Zweiter Mann","Ich hol eine Kerze!"],["Mann an der Lampe","Bei Windstärke neun?!"]]):return 0
	Ton.musik("kampf");_treffer(l);if not await a.besiege("Räum die Lampenwärter weg",l):return 0
	if not falle:
		if not await a.nimm("Mach das falsche Feuer aus",k,"Lampe löschen",2.4,{"hoch":1.5}):return 0
		k.set_meta("an",false);Ton.spiele("klotz",-4.0)
	Ton.musik("spannung");var ha:=a.person("Dr. Harms",Vector3(-331.0,3.1,343.0),PI,"nervoes");ha.fest_y=3.1
	if not await a.sprich("Harms ist auf die Seebrücke gelaufen. Da geht es nicht weiter",ha,[["Dr. Harms","Reents. Bleiben Sie stehen. Ich bin Beamter."],[ICH,"Sie sind am Ende. Wörtlich. Dahinter kommt Dänemark."],["Dr. Harms","Zwei Fischer, Reents. Zwei! Dafür elf Jahre Ordnung! Wissen Sie, wie viele Straßenlaternen diese Stadt mir verdankt?"],[ICH,"Eine zu viel."]]):return 0
	var w:=await a.wahl("Dr. Harms schaut ins Wasser. Dann zu dir.",["Tietje wartet am Strand. Gehen wir" if tietje else "Wir gehen jetzt zu Tietje. Zu Fuß. Durch den Regen","Es sind vierzig Meilen. Viel Spaß","Was ist Ihnen mein Schweigen wert?"]);if w<0:return 0
	match w:
		0:Folgen.merke("harms_gefasst");Folgen.plus({"wache":2});if not await a.gespraech(ha,[["Dr. Harms","Ich verlange einen Anwalt."],[ICH,"Sie sind einer."],["Dr. Harms","… Dann verlange ich einen besseren."]]):return 0
		1:
			Folgen.merke("harms_weg");Folgen.plus({"hafen":-1});if not await a.gespraech(ha,[["Dr. Harms","Sie lassen mich …? Bei DEM Wetter?"],[ICH,"Ihr Schlagwort war doch „Harms hält Kurs“."]]):return 0
		2:
			Folgen.merke("harms_geld");Folgen.plus({"nord":2,"hafen":-2,"presse":-1});s().geld+=500;Ton.spiele("kasse",-3.0);if not await a.gespraech(ha,[["Dr. Harms","Fünfhundert. Sofort. Und wir haben uns nie gesehen."],[ICH,"Wen?"],["Dr. Harms","Sie lernen schnell. Das ist das Traurige an dieser Stadt."]]):return 0
	return 1
## Der Morgen danach: Wer regiert Haversund?
func _wahltag(turm:bool,jonte:bool,tietje:bool)->int:
	var eigen:=kandidat();var p:=umfrage();var gefasst:=Folgen.hat("harms_gefasst");var harms_vorn:=false
	if Folgen.hat("urne_gefaelscht") or (Folgen.hat("urne_versenkt") and not gefasst):p=maxi(p,54)
	harms_vorn=(p>=50)==Folgen.hat("kand_harms")
	var sieger:=("Bürodiener Pohl" if gefasst and harms_vorn else ("Dr. Harms" if harms_vorn else (gegenkandidat() if Folgen.hat("kand_harms") else eigen)))
	Folgen.merke({"Bürodiener Pohl":"bm_pohl","Dr. Harms":"bm_harms","Mika Reents":"bm_selbst"}.get(sieger,"bm_rival"))
	if not await a.zeitsprung(9.4,"Am nächsten Morgen, auf dem Marktplatz",b(-4.0,-5.0),0.0):return 0
	_sturm_aus();Zeit.setze(9.4,.25,.2,0.0);Leuchtfeuer.an(Spiel.welt);Ton.musik("titel");var volk:=[]
	for i in 10:var w:=-1.0+i*.22;volk.append(statist(b(-4.0+sin(w)*(6.5+(i%3)),-9.6+cos(w)*(6.5+(i%3))),w,["hoeren1","warten","stehen1","hoeren2"][i%4]))
	var ik:=a.person("Inken Sörgel",b(-4.0,-9.6),PI,"notiz");var harms_text:="Und Dr. Harms sitzt auf der Wache und diktiert Beschwerden." if gefasst else ("Dr. Harms wurde zuletzt gesehen, wie er sehr entschlossen nach Dänemark ruderte." if Folgen.hat("harms_weg") else "Dr. Harms lässt grüßen. Er sagt, er sei die ganze Nacht zu Hause gewesen. Mit nassen Schuhen.")
	if Folgen.hat("harms_weg") and sieger=="Dr. Harms":sieger="Bürodiener Pohl";Folgen.merke("bm_harms",false);Folgen.merke("bm_pohl")
	var pr:=maxi(p,100-p)
	var z:=[["Inken Sörgel","Haversund! Die „Nordstern“ "+("liegt am Kai. Dreißig Leute, alle nass, alle da!" if Folgen.hat("schiff_gerettet") else "liegt auf den Steinen. Alle dreißig sind an Land. Die Akten nicht.")],["Inken Sörgel",harms_text]]
	if Folgen.hat("jonte_feuer"):z.insert(1,["Inken Sörgel","Angezündet hat das Feuer Jonte Reents. 212 Stufen. Oben hat er sich hingesetzt und bis sechs gezählt. Die ganze Nacht."])
	elif Folgen.hat("hauke_feuer"):z.insert(1,["Inken Sörgel","Angezündet hat das Feuer Hauke Tamms. 212 Stufen, mit Rücken. Er sitzt noch oben, weil er nicht mehr herunterkommt. Wir bringen ihm Suppe."])
	z.append(["Inken Sörgel",{"Bürodiener Pohl":"Und jetzt die Wahl. Gewonnen hat mit %d Prozent: Dr. Harms. Er ist leider verhindert. Nach Paragraf neun übernimmt der dienstälteste Angestellte. Das ist … Herr Pohl?"%maxi(pr,51),"Dr. Harms":"Und jetzt die Wahl. Mit %d Prozent gewinnt … Dr. Harms. Er hält Kurs. Wohin, hat er nicht gesagt."%maxi(pr,51),"Mika Reents":"Und jetzt die Wahl. Mit %d Prozent gewinnt der Name mit dem Bleistift. Mika. Du musst jetzt etwas sagen."%maxi(pr,51)}.get(sieger,"Und jetzt die Wahl. Mit %d Prozent gewinnt: %s!"%[maxi(pr,51),sieger])])
	if not await a.sprich("Hör dir das Ergebnis an",ik,z):return 0
	for v in volk:if is_instance_valid(v):v.fig.spiele("jubeln" if sieger!="Dr. Harms" else "nein",.3)
	var w4:=0
	match sieger:
		"Mika Reents":
			w4=await a.wahl("Dein erster Erlass. Ganz Haversund hört zu.",["Der Turm bekommt zwei Wärter. Immer zwei","Freitags um vier ist Feierabend. Für alle","Eine Bank am Kai. Für die Männer der „Swantje Marie“"]);if w4<0:return 0
			Folgen.merke(["dekret_turm","dekret_freitag","dekret_bank"][w4]);if not await a.rede([["Inken Sörgel",["Zwei Wärter! Dann hat der eine wen zum Streiten!","Freitags um vier! Herr Pohl weint!","Eine Bank. … Swantje, setz dich als Erste."][w4]]]):return 0
		"Bürodiener Pohl":
			var po:=a.person("Bürodiener Pohl",b(-6.6,-9.2),PI,"nervoes");if not await a.sprich("Gratuliere dem Bürgermeister",po,[["Bürodiener Pohl","Bürgermeister. Ich. Elf Jahre habe ich alles getragen, und jetzt soll ich es auch noch verantworten?"],[ICH,"Wie geht es dem Knie?"],["Bürodiener Pohl","… Gut. Es tut überhaupt nicht weh. Das ist mir unheimlich."]]):return 0
		"Dr. Harms":
			var dh:=a.person("Dr. Harms",b(-6.6,-9.2),PI,"stehen1");if not await a.sprich("Tritt vor den neuen Bürgermeister",dh,[["Dr. Harms","Reents. Sehen Sie? Die Leute wollen gar nicht wissen, wer das Licht macht. Hauptsache, es leuchtet."],[ICH,"Alle sechs Sekunden, Herr Bürgermeister. Ich zähle mit."]]):return 0
		_:
			var ka:=a.person(sieger,b(-6.6,-9.2),PI,"stehen1");if not await a.sprich("Gratuliere",ka,[[sieger,{"Frauke":"Also gut. Erste Amtshandlung: Der Fisch bleibt billig. Zweite: Ich brauche jemanden, der im Hafen nach dem Rechten sieht.","Wachtmeisterin Tietje":"Ich übernehme das. Unter Protest. Und ich brauche jemanden für den Hafen, der sich nicht kaufen lässt. Oder nur einmal.","Hauke Tamms":"Bürgermeister. Ich wollte nur kurz austreten. … Mika, ich brauche einen Hafenmeister. Der alte steht im Kassenbuch."}.get(sieger,"")]]):return 0
			w4=await a.wahl("Wirst du das neue Gesicht im Hafen?",["Hafenmeister Reents. Klingt gut","Nein danke. Ich habe schon ein Boot"]);if w4<0:return 0
			if w4==0:Folgen.merke("hafenmeister")
	var schluss:String="HAVERSUND HAT GEWÄHLT: "+{"Bürodiener Pohl":"BÜRODIENER POHL ÜBERNIMMT, KNIE GEHEILT","Dr. Harms":"HARMS HÄLT KURS, STADT HÄLT DIE LUFT AN","Mika Reents":"BLEISTIFT SCHLÄGT DOKTORTITEL"}.get(sieger,"%s ZIEHT INS RATHAUS"%_kurz(sieger).to_upper())
	Spiel.meldung(schluss);await h().blende(1.0,1.2);h().tafel("Im Frühling");if not await a.warte(2.6):return 0
	h().tafel("");Zeit.setze(18.6,.18,.3,0.0);s().versetze(b(-96.0,186.8)+Vector3.UP*.06,0.0);Spiel.leute.alle_weg();Spiel.verkehr.neu_ordnen();h().blende(0.0,1.4)
	if not await a.zettel("Haversunder Bote",schluss+"\n\n"+"\n".join(bilanz3(turm,jonte,tietje))):return 0
	h().titel("Kaltes Wasser","Und alle sechs Sekunden ist es hell",7.0);return 1
static func bilanz3(_turm:bool,_jonte:bool,_tietje:bool)->PackedStringArray:
	var o:PackedStringArray=[]
	if Folgen.hat("harms_gefasst"):o.append("Dr. Harms: vierzehn Jahre. Er vertritt sich selbst und ist unzufrieden mit sich.")
	elif Folgen.hat("harms_weg"):o.append("Vor Dänemark wurde ein Aktenkoffer angespült. Darin: nasse Schuhe.")
	elif Folgen.hat("harms_geld"):o.append("Dr. Harms war die ganze Nacht zu Hause. Das bestätigt jemand, der es wissen muss.")
	o.append("Die „Nordstern“ fährt wieder. Kapitän: „Euer Turm ist hässlich und wunderschön.“" if Folgen.hat("schiff_gerettet") else "Die „Nordstern“ wird abgewrackt. Der Steuermann behält das Ruder.")
	if Folgen.hat("jonte_feuer"):o.append("Jonte Reents ist neuer Leuchtturmwärter. Er zählt nicht mehr im Schlaf.")
	elif Folgen.hat("hauke_feuer"):o.append("Hauke Tamms ist wieder vom Turm herunter. Er nennt es „meine Weltreise“.")
	if Folgen.hat("jonte_zurueck") and not Folgen.hat("jonte_feuer"):o.append("Der Knurrhahn liegt wieder im Bootshaus. Der Kapitän trinkt mit zwei Löffeln Zucker.")
	if Folgen.hat("log_swantje"):o.append("Swantje Petersen hat das Logbuch weitergeschrieben. Seite eins: „Lag nicht an dir.“")
	if Folgen.hat("pohl_versteckt"):o.append("Levkes Kartoffelbuch, geführt von B. Pohl: 1.204 Stück, davon drei schief.")
	if Folgen.hat("urne_gefaelscht"):o.append("Leserbrief: „Sechzig Kreuze mit demselben Schwung. Ich frage nur.“")
	if Folgen.hat("dekret_bank"):o.append("Am Kai steht eine neue Bank. Zwei Plätze bleiben immer frei.")
	elif Folgen.hat("dekret_freitag"):o.append("Freitags um vier schließt die Stadt. Die Möwen sind verwirrt.")
	elif Folgen.hat("dekret_turm"):o.append("Die zwei Turmwärter reden nicht miteinander. Das Feuer brennt.")
	if Folgen.hat("hafenmeister"):o.append("Hafenmeisteramt neu besetzt. Der alte Stempel wurde versenkt.")
	return o
