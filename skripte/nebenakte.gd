class_name Nebenakte extends RefCounted
## Die Nebenauftraege. Jede Funktion gibt 1 (geschafft) oder 0 (abgelehnt oder abgebrochen) zurueck.
## Ein Abbruch von aussen (K.O., Pausenmenue) laesst alle Wartestellen in auftraege.gd false liefern.
var a:Auftraege;var n:Neben
const ICH:=Auftraege.ICH
const MODELL:={"Levke":"Female_Adult_02","Wiebke":"Sports_Female_02","Frau Doktor Ahlers":"Business_Female_04","Opa Tönnies":"Male_Adult_13","Kapitän Wobbe":"Pilot_Male_01","Telse":"Female_Adult_02","Herr Albers":"Male_Adult_10","Torwart Hinnerk":"Sports_Male_03","Frau Notenboom":"Female_Adult_13"}
## ort: x, z, Blick. von/bis: Uhrzeit, ueber 24 heisst bis in die Nacht. ab: so viele Auftraege muessen geschafft sein
const LISTE:=[
	{"id":"admiral","name":"Käpt'n Schnauze","wer":"Frau Petersen","modell":"Female_Adult_11","ort":[-34.0,-14.0,-1.57],"wo":"Marktplatz","von":7,"bis":20,"anim":"nervoes","ruf":["Admiral! Admiiiral! Nein, nicht Sie.","Hat jemand einen Beagle gesehen? Er ist rund und hört nicht.","He, du! Du hast doch junge Beine!"],"lohn":25,"ruhm":4,"meldung":"BEAGLE ADMIRAL WIEDER AN LAND"},
	{"id":"rennen","name":"Rund um den Wall","wer":"Wiebke","modell":"Sports_Female_02","ort":[17.6,6.4,0.0],"wo":"Fahrradladen am Marktplatz","von":8,"bis":20,"anim":"stehen2","halt":"handy","ruf":["Radrennen! Zehn Taler Startgeld, Ruhm inklusive!","Du da! Du siehst aus, als könntest du treten!","Noch ein Startplatz frei! Helm ist Ansichtssache!"],"lohn":40,"lohn2":25,"wieder":true,"ruhm":4,"meldung":"RUND UM DEN WALL: NEULING SCHLÄGT ZAHNARZT"},
	{"id":"taxi","name":"Taxi Edda","wer":"Taxi-Edda","modell":"Female_Adult_17","ort":[52.0,172.6,3.14],"wo":"Am Kai","von":6,"bis":23,"anim":"telefon","halt":"telefon","ruf":["Kannst du Auto fahren? Also so halbwegs?","He! Ich brauche jemanden mit zwei gesunden Füßen!","Drei Fahrten, dann ist Feierabend. Und ich habe schon Feierabend."],"lohn":45,"lohn2":45,"wieder":true,"ruhm":4,"meldung":"TAXI KOMMT PÜNKTLICH: STADT VERUNSICHERT"},
	{"id":"klavier","name":"Vorsicht, Klavier","wer":"Herr Notenboom","modell":"Business_Male_03","ort":[-34.0,172.4,3.14],"wo":"Musikladen Am Kai","von":8,"bis":19,"anim":"denken","ruf":["Ein Klavier trägt sich nicht von allein. Ich habe es versucht.","Hättest du kurz Zeit? Und einen starken Rücken?","Vorsichtig! Ach, da ist ja noch gar keiner."],"lohn":35,"ruhm":4,"meldung":"KLAVIER ERREICHT DRITTEN STOCK, TREPPENHAUS NICHT MEHR"},
	{"id":"fotos","name":"Seite drei","wer":"Volontär Bosse","modell":"Male_Adult_02","ort":[-3.9,121.2,-1.57],"wo":"Haversunder Bote, Ankergasse","von":8,"bis":19,"anim":"umsehen","halt":"foto","ruf":["Seite drei ist leer! Seit gestern! Seite DREI!","Hast du ein Auge? Am besten zwei?","Ich brauche Bilder. Von Dingen. Bis heute Abend!"],"lohn":40,"ruhm":5,"meldung":"SEITE DREI ERSTMALS MIT BILD"},
	{"id":"kairunde","name":"Die Kairunde","wer":"Ringrichter Knut","modell":"Construction_Male_07","ort":[180.0,229.0,0.0],"wo":"Frachthafen","von":20,"bis":27,"anim":"stehen1","ruf":["Drei Runden! Drei Gegner! Keine Zähne!","Na, traust du dich? Verbandszeug ist umsonst.","Hier wird fair gehauen. Meistens."],"lohn":60,"lohn2":40,"wieder":true,"ruhm":5,"meldung":"UNBEKANNTE PERSON RÄUMT KAIRUNDE AB","ab":2},
	{"id":"licht","name":"Grünes Leuchten","wer":"Dr. Alke Wieck","modell":"Business_Female_03","ort":[-43.6,-12.0,-1.57],"wo":"Heimatmuseum am Marktplatz","von":16,"bis":26,"anim":"notiz","halt":"film","ruf":["Hast du es auch gesehen? Das grüne Licht?","Entschuldigung! Glaubst du an Phosphoreszenz?","Draußen vor der Mole. Jede Nacht. Grün!"],"lohn":35,"ruhm":6,"ab":2},
	{"id":"maexchen","name":"Einundzwanzig","wer":"Würfel-Onno","modell":"Male_Adult_16","ort":[62.0,188.6,0.0],"wo":"Kaikante","von":12,"bis":25,"anim":"stehen2","ruf":["Fünf Taler Einsatz! Ich lüge nie!","Ein Spielchen? Ich verliere eigentlich immer.","Zwei Würfel, ein Becher, keine Moral!"],"lohn":0,"lohn2":0,"wieder":true,"ruhm":2,"meldung":"WÜRFEL-ONNO BEIM LÜGEN ERWISCHT","ding":["fass",0.0,-.75]},
	{"id":"angeln","name":"Der rechte Stiefel","wer":"Angel-Hinni","modell":"Male_Adult_18","ort":[-330.0,339.5,0.0],"wo":"Seebrücke","von":6,"bis":21,"anim":"stehen1","fest":true,"ruf":["Psst! … Ja, genau dich meine ich.","Du. Kannst du mal kurz meine Rute halten?","Heute beißen sie. Ich spüre es im Knie."],"lohn":25,"lohn2":15,"wieder":true,"ruhm":3,"meldung":"LINKER STIEFEL NICHT LÄNGER ALLEIN"},
	{"id":"elfmeter","name":"Nervensache","wer":"Trainer Kalli","modell":"Sports_Male_02","ort":[-436.5,249.0,-1.57],"wo":"Weststrand","von":9,"bis":20,"anim":"stehen2","ruf":["Wir brauchen einen Schützen! Irgendeinen!","Hast du schon mal gegen einen Ball getreten? Absichtlich?","TuS Schlick lacht über uns! Komm her!"],"lohn":30,"lohn2":15,"wieder":true,"ruhm":4,"meldung":"SV HAVERSUND FINDET FUSS"},
	{"id":"post","name":"Nur vier Pakete","wer":"Postbote Enno","modell":"Delivery_Male_01","ort":[3.5,134.6,1.57],"wo":"Post, Ankergasse","von":8,"bis":18,"anim":"strecken","halt":"tasche","ruf":["Mein Knie! Und noch vier Pakete!","Läufst du gern? Ich nicht. Mehr.","Hallo! Schnelle Beine gesucht!"],"lohn":30,"lohn2":20,"wieder":true,"ruhm":3,"meldung":"POST AM SELBEN TAG ZUGESTELLT"},
	{"id":"schafe","name":"Fünf fehlen","wer":"Schäferin Gesche","modell":"Female_Adult_06","ort":[-117.0,-205.5,3.14],"wo":"Schafweide im Norden","von":6,"bis":20,"anim":"umsehen","ruf":["Fünf Stück! Einfach raus! Wie auf Klassenfahrt!","He! Hast du Angst vor Schafen? Gut. Die nämlich vor dir.","Kannst du von hinten böse gucken?"],"lohn":30,"ruhm":4,"meldung":"SCHAFE BEENDEN LANDGANG"},
	{"id":"verehrer","name":"Unter Wasser","wer":"Fischer Focke","modell":"Male_Adult_08","ort":[-16.0,188.8,0.0],"wo":"Kaikante","von":8,"bis":17,"anim":"nervoes","ruf":["Du kennst dich doch mit Worten aus, oder?","Ich habe zwölf Stürme überlebt. Aber das hier …","Psst. Hast du kurz? Es geht um Blumen."],"lohn":25,"ruhm":4,"meldung":"FISCHER SPRICHT GANZEN SATZ, ERFOLGREICH"},
	{"id":"unterschriften","name":"Acht Namen","wer":"Swantje","modell":"Female_Adult_03","ort":[-20.0,-60.0,3.14],"wo":"Marktplatz","von":9,"bis":19,"anim":"notiz","halt":"zeitung","ruf":["Licht an! Unterschreibt für den Leuchtturm!","Du! Kannst du gut mit Leuten?","Acht Namen fehlen noch. Acht!"],"lohn":25,"ruhm":4,"meldung":"LISTE FÜR DEN LEUCHTTURM IST VOLL","bis_auftrag":6}]
func b(x:float,z:float)->Vector3:return Vector3(x,Spiel.fauna._hoehe(x,z),z)
func s()->Spieler:return Spiel.spieler
func lauf(id:String,wer:Passant)->int:return await call("q_"+id,wer)
static func flach(x:Vector3,y:Vector3)->float:return Vector2(x.x-y.x,x.z-y.z).length()
## Nebenfigur, die nur in einem Anliegen vorkommt
func leute(name_:String,o:Vector3,blick:float,anim:="stehen1")->Passant:var p:=a.person(name_,o,blick,anim);return p
func statist(o:Vector3,blick:float,anim:String,modell:="")->Passant:
	var p:=Passant.neu(modell if modell!="" else Spiel.leute._modell(Vector3.ZERO));Spiel.leute.add_child(p);p.rolle="rolle";p.unverletzlich=true;p.ansprechbar=false;p.setze(o,blick);p.t=Passant.T.STEHT;p.ruhe=anim;p.steh(anim,.2,randf());Spiel.leute.leute.append(p);a.dinge.append(p);return p
## Mit einem Wagen zu einem Ort fahren und anhalten. je: laeuft alle 0,05 s, false bricht ab
func fahre(v:Fahrzeug,text:String,z:Vector3,r:=9.0,je:=Callable())->bool:
	var drin:=-1;var h:=Spiel.hud
	while true:
		var j:=0 if s().auto!=v else (2 if Spiel.fahndung>0 else 1)
		if j!=drin:
			drin=j
			if j==1:a._ziel(text,z,{"r":r-1.0})
			elif j==2:h.auftrag(a.titel_akt,"Häng die Stadtwache ab");h.ziele=[]
			else:a._ziel("Steig in den Wagen",v,{"hoch":2.6})
		if not await a.warte(.05):return false
		if not is_instance_valid(v) or v.leben<=0.0:a.scheitere("Der Wagen ist hinüber.");return false
		if je.is_valid() and not je.call():return false
		var d:=flach(v.global_position,z)
		if j==1 and d<r and v.linear_velocity.length()<2.2:
			break
		elif j==1 and d<r+4.0:h.hinweis("Halt hier an",1.0)
	h.ziele=[];return true
## Balken fuer Laune oder Ladung: Stoesse und Raserei kosten
func _laune(v:Fahrzeug,m:Array,hart:float,schnell:float)->bool:
	if s().auto!=v:return true
	var w:=v.linear_velocity;var dv:=(w-(m[1] as Vector3)).length();m[1]=w;m[2]=maxf(0.0,float(m[2])-.05)
	if dv>2.6 and float(m[2])<=0.0:m[0]=float(m[0])-clampf(dv*.045,.06,.4)*hart;m[2]=.6;Ton.spiele("blech",-14.0)
	if v.tacho()>schnell:m[0]=float(m[0])-.05*.045
	Spiel.hud.fortschritt_=maxf(0.0,m[0]);return true
# ==== Kaept'n Schnauze ===========================================================
func q_admiral(p:Passant)->int:
	if not await a.gespraech(p,[["Frau Petersen","Hast du einen Beagle gesehen? Dreifarbig, rund, beleidigt?"],[ICH,"Heute noch nicht."],["Frau Petersen","Admiral ist weg! Das Akkordeon am Kai hat angefangen, und er ist gelaufen. So schnell war er seit der Wurst von 2019 nicht mehr."],[ICH,"Hört er auf seinen Namen?"],["Frau Petersen","Auf gar nichts. Außer auf Fischbrötchen. Jorid weiß Bescheid, der Junge hat dort Kredit."]]):return 0
	var jo:=await a.tresen("Hol bei Jorid in der Fischhandlung ein Fischbrötchen","fisch");if jo==null:return 0
	if not await a.gespraech(jo,[[ICH,"Ein Fischbrötchen. Für Admiral."],["Fischhändlerin Jorid","Mit Zwiebeln, ohne Remoulade. Er achtet auf seine Linie."],["Fischhändlerin Jorid","Vorhin lief er hier vorbei Richtung Wasser. Sah aus, als wollte er anheuern."]]):return 0
	Ton.spiele("nehmen",-5.0);var d:=Tier.neu("Dog_Beagle_01");Spiel.fauna.add_child(d);a.dinge.append(d);d.verhalten=Tier.V.RUHE;d.scheu=0.0;d.setze(b(-92,186.4),PI);d._sitz=9.0
	if not await a.nimm("Such Admiral an der Kaikante",d,"Fischbrötchen zeigen",2.4,{"name":"Admiral"}):return 0
	s().fig.tu("greifen",1.2);d.laut(-1.0);d.besitzer=s();d.verhalten=Tier.V.FOLGT;a.rede([[ICH,"Na also. Käpt'n auf der Brücke. Und jetzt Kurs Marktplatz."]])
	var text:=[["Admiral sitzt. Er betrachtet eine Möwe.","Die Möwe gewinnt. Komm jetzt."],["Admiral hat eine Laterne gefunden.","Sehr schöne Laterne. Ja. Weiter."]]
	for i in 2:
		a._ziel("Bring Admiral zu Frau Petersen auf den Marktplatz",p,{});var weg:=0.0;var alt:=s().global_position
		while weg<75.0 and flach(s().global_position,p.global_position)>30.0:
			if not await a.warte(.1):return 0
			weg+=minf(alt.distance_to(s().global_position),1.6);alt=s().global_position;_nachziehen(d)
		if flach(s().global_position,p.global_position)<=30.0:break
		d.verhalten=Tier.V.RUHE;d._sitz=0.0;Spiel.hud.hinweis(text[i][0],3.5)
		if not await a.nimm("Admiral ist stehen geblieben",d,"Gut zureden",2.4,{"name":"Admiral"}):return 0
		s().fig.tu("greifen",1.0);d.laut(-2.0,1.1);d.verhalten=Tier.V.FOLGT;a.rede([[ICH,text[i][1]]])
	if not await a.gehe("Bring Admiral zu Frau Petersen auf den Marktplatz",p,4.0,{"zu_fuss":true,"je":func()->bool:_nachziehen(d);return true}):return 0
	d.an_leine(p);d.laut(0.0);p.ruhe="stehen1"
	if not await a.gespraech(p,[["Frau Petersen","Admiral! Du alter Seebär! Du riechst nach Hafen!"],[ICH,"Und nach Zwiebeln."],["Frau Petersen","Er schaut dich an. Das macht er sonst nur bei Braten. Hier, das ist für dich. Und wenn du ihn auf der Straße triffst: Grüßen! Er merkt sich das."]]):return 0
	return 1
func _nachziehen(d:Tier)->void:
	if is_instance_valid(d) and flach(d.global_position,s().global_position)>26.0:var q:=s().global_position-Spiel.kamera.flach()*7.0;d.setze(b(q.x,q.z),s().rotation.y)
# ==== Rund um den Wall ============================================================
func strecke(p:Array)->PackedVector3Array:
	var N:=Spiel.netz;var o:PackedVector3Array=[];var l:Array[int]=[]
	for i in p.size()-1:l.append_array(N.route(N.naechster_knoten(b(p[i][0],p[i][1])),N.naechster_knoten(b(p[i+1][0],p[i+1][1]))))
	for i in l.size():
		for q in N.spuren[l[i]].p:if o.is_empty() or o[-1].distance_to(q)>.05:o.append(q)
		if i+1<l.size():for q in N.bogen(l[i],l[i+1]):if o[-1].distance_to(q)>.05:o.append(q)
	return o
func q_rennen(p:Passant)->int:
	var w:=await a.wahl("Wiebke: „Einmal um den Wall. Zehn Taler Startgeld, der Sieg bringt vierzig.“",["Ich bin dabei (10 Taler)","Ein andermal"]);if w!=0:return 0
	if s().geld<10:a.rede([["Wiebke","Zehn Taler, kein Kredit. Ich habe schon einmal einem Zahnarzt vertraut."]]);await a.warte(3.0);return 0
	s().geld-=10
	if not await a.gespraech(p,[["Wiebke","Kirchgasse, Westwall, Wallstraße, Ostwall und zurück. Wer abkürzt, putzt eine Woche Ketten."],[ICH,"Wer fährt noch mit?"],["Wiebke","Der Zahnarzt Keno, unser Tjorven vom Sportverein und Oma Friedel. Unterschätz Oma Friedel nicht."]]):return 0
	var weg:=strecke([[0,-74],[-238,-74],[-238,-172],[238,-172],[238,-74],[0,-74]]);var L:=Netz.l3(weg);if L<300.0:return 0
	var s0:=16.0;var namen:=["Zahnarzt Keno","Tjorven","Oma Friedel"];var mo:=["Business_Male_05","Sports_Male_04","Female_Adult_11"];var v0:=[8.3,8.7,9.0];var g:Array=[]
	var ri:=(Verkehr.punkt(weg,s0+1.0)-Verkehr.punkt(weg,s0)).normalized();var re:=ri.cross(Vector3.UP);var o0:=Verkehr.punkt(weg,s0);var blick:=atan2(-ri.x,-ri.z)
	for i in 3:
		var r:=Radler.neu_rad(mo[i],[0,1,4][i]);Spiel.leute.add_child(r);Spiel.leute.leute.append(r);a.dinge.append(r);r.rolle="rolle";r.unverletzlich=true;r.name_anzeige=namen[i];r.weg=weg;r.L=L;r.s=s0-1.5*i;r.naechste=-1;r._off=[-1.0,.2,1.35][i];r.t=Passant.T.WEG;r.v=0.0;r.tempo_rad=0.0;r._lage(0.0);r.set_physics_process(false);r.fig.spiele("rad_steh",0.0);r.reset_physics_interpolation();g.append(r)
	var rp:=o0-ri*3.6+re*2.6;var f:=Fahrrad.neu(5,b(rp.x,rp.z),blick,false);a.dinge.append(f)
	a._ziel("Steig auf das orange Rad an der Startlinie",f,{"farbe":Hud.GOLD})
	while s().z!=Spieler.Z.RAD:if not await a.warte(.05):return 0
	Spiel.hud.ziele=[];var start:=o0-ri*2.4+re*2.4;s().versetze(b(start.x,start.z)+Vector3.UP*.05,blick)
	if s().z!=Spieler.Z.RAD:s().aufsitzen(f)
	Spiel.kamera.setze(s(),blick);Ton.musik("jagd")
	for i in 3:
		Spiel.hud.titel(str(3-i),"",.8);Ton.spiele("m_wahl",0.0,.8);var t:=0.0
		while t<.95:
			t+=a._dt;s().rad_v=0.0;s().velocity=Vector3.ZERO
			if not await a.warte(.0001):return 0
	Spiel.hud.titel("Los!","",.9);Ton.spiele("m_ok",0.0,1.4);for r in g:r.set_physics_process(true)
	var ps:=s0-2.4;var cp:=0;var tore:Array=[];var x:=s0+90.0
	while x<L-60.0:tore.append(x);x+=95.0
	tore.append(L-3.0);var fertig:Array=[];var ruf_:=4.0;var ab_t:=0.0
	while true:
		if not await a.warte(.05):return 0
		var q:=s().global_position;var bd:=1e9;var bs:=ps;var u:=ps-8.0
		while u<minf(ps+34.0,L):
			var e:=flach(Verkehr.punkt(weg,u),q);if e<bd:bd=e;bs=u
			u+=2.0
		if bd<11.0:ps=maxf(ps,bs)
		var tor:=Verkehr.punkt(weg,tore[cp]);if flach(tor,q)<10.0:
			cp+=1;Ton.spiele("ziel",-8.0,1.0+.03*cp)
			if cp>=tore.size():break
		var platz:=1
		for i in 3:
			var r:Radler=g[i];if not is_instance_valid(r):continue
			if r.s>=L-3.0 and not i in fertig:fertig.append(i);r.set_physics_process(false);r.fig.spiele("rad_steh",.3)
			if r.s>ps:platz+=1
			var ab:float=r.s-ps;r.tempo_rad=float(v0[i])*(clampf(1.0-(ab-18.0)*.006,.80,1.0) if ab>18.0 else clampf(1.0-(ab+12.0)*.007,1.0,1.14))
		ruf_-=.05
		if ruf_<0.0:
			ruf_=randf_range(9,14);for i in 3:if is_instance_valid(g[i]) and flach(g[i].global_position,q)<14.0:Spiel.ruf(g[i],[["Sitzt der Helm? Und der Zahnersatz?","Ich bohre sonst langsamer!"],["Windschatten kostet extra!","Meine Waden sind beim Finanzamt angemeldet!"],["Platz da, ich habe Kuchen im Ofen!","Zu meiner Zeit fuhren wir ohne Sattel!"]][i][randi()%2],3.0);break
		if s().z!=Spieler.Z.RAD:
			ab_t+=.05;a._ziel("Steig wieder auf!",s().rad if s().rad and is_instance_valid(s().rad) else f,{"farbe":Hud.SIGNAL})
			if ab_t>45.0:a.scheitere("Das Rad steht, das Rennen nicht.");return 0
		else:a._ziel("Platz %d von 4"%platz+("   Zielgerade!" if cp==tore.size()-1 else ""),tor,{"r":7.0,"hoch":1.5})
		if fertig.size()==3 and ps<L-120.0:a.scheitere("Alle anderen trinken schon Limonade.");return 0
	Spiel.hud.ziele=[];Ton.musik("");var pl:=fertig.size()+1
	if pl>1:a.scheitere("Platz %d von 4. Oma Friedel lässt grüßen."%pl);return 0
	Spiel.hud.titel("Sieg!","Einmal um den Wall",3.0);for r in g:if is_instance_valid(r):r.tempo_rad=4.0
	if not Spiel.stand.get("rad_eigen",false):Spiel.stand["rad_eigen"]=true;Fahrrad.eigenes();a.rede([["Wiebke","Nicht zu fassen! Das rote Rad gehört dir. Ich stelle es ans Bootshaus. Es ist schneller als du!"]])
	else:a.rede([["Wiebke","Schon wieder! Fahr doch mal gegen Autos!"]])
	await a.warte(3.0);return 1
# ==== Taxi Edda ==================================================================
const FAHRTEN:=[
	["Frau Doktor Ahlers",[-116,-74],[206,187],[["Frau Doktor Ahlers","Zum Hafen! Mein Schiff legt um zwölf ab."],[ICH,"Es ist nach zwölf."],["Frau Doktor Ahlers","Dann fahren Sie eben rückwärts! Nein, vorwärts! Aber schnell!"],["Frau Doktor Ahlers","Ich bin Ärztin. Wenn Sie uns umbringen, sage ich Ihnen genau, woran."]],"Da ist es! Es wartet! Männer warten sonst nie auf mich!",1.0,999.0],
	["Opa Tönnies",[238,130],[-18,-74],[["Opa Tönnies","Zur Kirche. Aber gemächlich. Ich habe Eier in der Manteltasche."],[ICH,"Warum in der Manteltasche?"],["Opa Tönnies","Weil im Hut schon das Brot ist."],["Opa Tönnies","Über vierzig Sachen wird mir blümerant. Bei fünfzig den Eiern."]],"Alle heil! Bis auf eins. Das war vorher schon beleidigt.",1.3,46.0],
	["Kapitän Wobbe",[60,80],[-262,180],[["Kapitän Wobbe","Zum Strand, Steuermann. Ich will nachsehen, ob das Meer noch da ist."],[ICH,"Und wenn nicht?"],["Kapitän Wobbe","Dann müssen wir es jemandem sagen."],["Kapitän Wobbe","Schöner Seegang hier hinten. Vierzig Jahre Fischdampfer, und nie wurde mir schlecht. Bis Edda fuhr."]],"Es ist noch da. Gut. Dann kann ich ja wieder nach Hause. Zu Fuß.",.8,999.0]]
func _strassenrand(x:float,z:float)->Array:
	var l:=Spiel.netz.naechste_spur(b(x,z));var p:PackedVector3Array=Spiel.netz.spuren[l[0]].p;var o:=Verkehr.punkt(p,l[1]);var ri:=(Verkehr.punkt(p,float(l[1])+1.2)-Verkehr.punkt(p,float(l[1])-1.2)).normalized();var re:=ri.cross(Vector3.UP);var q:=o+re*1.5
	for i in 16:
		var y:=o+re*(1.2+i*.25);if Spiel.welt.bodenart(y.x,y.z)!=1:q=y+re*.55;break
	return [o,b(q.x,q.z),atan2(re.x,re.z)]
func q_taxi(p:Passant)->int:
	if not await a.gespraech(p,[["Taxi-Edda","Kannst du fahren?"],[ICH,"Ja."],["Taxi-Edda","Hast du einen Führerschein?"],[ICH,"…"],["Taxi-Edda","Die erste Antwort hat mir gereicht. Drei Fahrgäste, dann hast du Feierabend. Je besser die Laune, desto mehr Trinkgeld."]]):return 0
	var r0:=_strassenrand(60,175);var bl:=(r0[2] as float)-PI*.5;var v:=a.auto("taxi",(r0[0] as Vector3),bl);var geld:=0
	for i in FAHRTEN.size():
		var F:Array=FAHRTEN[i];var von:=_strassenrand(F[1][0],F[1][1]);var nach:=_strassenrand(F[2][0],F[2][1]);var g:=leute(F[0],von[1],von[2],"winken")
		if not await fahre(v,"Fahrt %d von 3: Hol %s ab"%[i+1,F[0]],von[0]):return 0
		Ton.spiele("autotuer",-3.0);Spiel.ruf(g,"Na endlich!" if i==0 else "Da bist du ja!",1.6);g.verschwinde_kurz()
		if not await a.warte(.9):return 0
		var m:=[1.0,v.linear_velocity,1.5];Spiel.hud.fortschritt_name="Laune von "+F[0];Spiel.hud.fortschritt_=1.0;a.rede(F[3]);var je:=func()->bool:
			_laune(v,m,F[5],F[6]);if float(m[0])<=0.0:a.scheitere("%s ist an der Ampel ausgestiegen. Es gibt keine Ampel."%F[0]);return false
			return true
		if not await fahre(v,"Bring %s ans Ziel"%F[0],nach[0],9.0,je):return 0
		Spiel.hud.fortschritt_=-1.0;Ton.spiele("autotuer",-3.0);g.setze(nach[1],nach[2]);g.zeige_wieder();g.ruhe="winken";g.steh("winken");g.t=Passant.T.ROLLE;Spiel.ruf(g,F[4],4.2);var tr:=int(round(float(m[0])*10.0));geld+=tr;s().geld+=tr;Ton.spiele("kasse",-5.0);Spiel.hud.hinweis("Trinkgeld: +%d Taler"%tr,3.0)
		if not await a.warte(2.6):return 0
	Spiel.auftraege._ziel("Feierabend. Lass das Taxi einfach stehen",Vector3.INF,{});a.rede([["Taxi-Edda","Hier Zentrale, also ich. Drei Fahrten und keine Beschwerde? Wer bist du und was hast du mit dem Taxi gemacht?"]]);await a.warte(4.5);return 1
# ==== Vorsicht, Klavier ============================================================
func q_klavier(p:Passant)->int:
	if not await a.gespraech(p,[["Herr Notenboom","Du musst mir helfen. Meine Schwester hat ein Klavier gekauft."],[ICH,"Schön für sie."],["Herr Notenboom","Sie wohnt im dritten Stock. Ich wohne darunter."],["Herr Notenboom","Es steht schon im Lieferwagen. Fahr bitte, als säße deine Großmutter hinten drin. Und spielte Klavier."]]):return 0
	var r0:=_strassenrand(-40,175);var v:=a.auto("lieferwagen",r0[0],(r0[2] as float)-PI*.5);var z:=_strassenrand(-196,-74);var m:=[1.0,Vector3.ZERO,1.0];Spiel.hud.fortschritt_name="Stimmung des Klaviers";Spiel.hud.fortschritt_=1.0;var akk:=[0.0]
	var je:=func()->bool:
		var alt:float=m[0];_laune(v,m,1.15,58.0);if alt-float(m[0])>.04:Ton.spiele3d("klavier",v.global_position+Vector3.UP,0.0,randf_range(.8,1.15));Spiel.hud.hinweis(["Das war ein Fis.","Das war einmal ein Fis.","Moll. Eindeutig Moll.","Zwei Tasten weniger. Merkt keiner."][randi()%4],2.2)
		if float(m[0])<=0.0:a.scheitere("Das Klavier ist jetzt ein Bausatz.");return false
		return true
	if not await fahre(v,"Bring das Klavier in die westliche Kirchgasse. Vorsichtig!",z[0],9.0,je):return 0
	Spiel.hud.fortschritt_=-1.0;if s().auto:s().aussteigen()
	v.set_meta("zu",true);var fr:=leute("Frau Notenboom",z[1],z[2],"stehen1")
	if not await a.sprich("Sprich mit Frau Notenboom",fr,[["Frau Notenboom","Mein Klavier! Klingt es noch?"],[ICH,"Es klingt … nach etwas."],["Frau Notenboom","Wunderbar. Dritter Stock. Der Aufzug ist noch nicht erfunden worden, jedenfalls nicht für dieses Haus."]]):return 0
	if not await a.zeitsprung(fposmod(Zeit.stunde+1.5,24.0),"Eineinhalb Stunden und ein Treppenhaus später",b((z[1] as Vector3).x+1.6,(z[1] as Vector3).z),(z[2] as float)+PI):return 0
	var gut:=float(m[0])>.7
	if not await a.gespraech(fr,[["Frau Notenboom","Es steht! Und das Geländer stand auch lange genug."],[ICH,"Ich spüre meine Arme nicht mehr."],["Frau Notenboom","Es ist kaum verstimmt! Mein Bruder wird jede Nacht etwas davon haben." if gut else "Es klingt wie ein Schrank voller Löffel. Mein Bruder wird jede Nacht etwas davon haben."]]):return 0
	if gut:s().geld+=15;Spiel.hud.hinweis("Kaum verstimmt: +15 Taler extra",3.0)
	return 1
# ==== Seite drei ===================================================================
const MOTIVE:=[["Fotografiere den Leuchtturm vom Anfang der Mole aus",[-146,200],[-26,20,392],14.0,"Schief. Aber der Turm ist auch schief."],["Fotografiere die Seebrücke vom Strand aus",[-300,244],[-331,3.5,300],16.0,"Eine Brücke, die nirgendwo hinführt. Wie mein Volontariat."],["Fotografiere die Schafe auf der Weide",[-117,-196],[-117,6.2,-234],16.0,"Eins schaut in die Kamera. Das wird das Titelblatt."],["Fotografiere die Rathausuhr",[30,-46],[30.5,19,-80],16.0,"Zehn nach zwei. Die steht seit 1987. Perfekt, dann ist das Bild immer aktuell."]]
func q_fotos(p:Passant)->int:
	if not await a.gespraech(p,[["Volontär Bosse","Vier Bilder! Leuchtturm, Seebrücke, Schafe, Rathausuhr. Frau Sörgel sagt, sonst druckt sie mein Gesicht."],[ICH,"Und warum gehst du nicht selbst?"],["Volontär Bosse","Schafe. Ich rede nicht darüber."],["Volontär Bosse","Hier, meine Kamera. Der grüne Fahrradständer ist gleich an der Ecke. Nur damit du es weißt."]]):return 0
	for m in MOTIVE:
		var z:=Vector3(m[2][0],m[2][1],m[2][2]);var o:=b(m[1][0],m[1][1]);var r:=float(m[3]);var foto:=[false]
		var p2:=Spiel.punkt(s().global_position,"Foto machen",func():foto[0]=true,3.0,func():return flach(s().global_position,o)<r and Spiel.kamera.vorn().dot((z-Spiel.kamera.c.global_position).normalized())>.90,3.0);a.punkte.append(p2);var war:=-1
		while not foto[0]:
			p2.ort=s().global_position+s().vorn()*.4;var da:=1 if flach(s().global_position,o)<r else 0
			if da!=war:
				war=da;a._ziel(m[0],z if da==1 else o,{"nah":0.0} if da==1 else {"r":r-2.0});if da==1:Spiel.hud.hinweis("Schau zum Motiv und drück {aktion}.",4.0)
			if not await a.warte(.05):return 0
		Spiel.punkt_weg(p2);a.punkte.erase(p2);Spiel.hud.foto();Ton.spiele("foto",-3.0);Spiel.hud.ziele=[];if not await a.warte(1.4):return 0
	var t:Array=[["Volontär Bosse","Zeig her! …"]];for m in MOTIVE:t.append(["Volontär Bosse",m[4]])
	t.append([ICH,"Bitte."]);t.append(["Volontär Bosse","Nimm das. Und falls Frau Sörgel fragt: Ich habe die Schafe selbst fotografiert. Aus nächster Nähe. Mutig."])
	return 1 if await a.sprich("Bring die Bilder zu Bosse",p,t) else 0
# ==== Die Kairunde ==================================================================
func q_kairunde(p:Passant)->int:
	var w:=await a.wahl("Ringrichter Knut: „Drei Runden, drei Gegner. Wer liegt, hat verloren. Wer steht, zahlt keine Getränke.“",["Ich steige in den Ring","Lieber nicht"]);if w!=0:return 0
	Spiel.fahndung_aus=true;var m:=b(180,236);for i in 4:var u:=TAU*i/4.0+PI/4;var o:=m+Vector3(cos(u),0,sin(u))*5.9;var fl_:=Szenen.flamme(.72);Spiel.welt.add_child(fl_);fl_.global_position=o+Vector3.UP*.82;a.dinge.append(fl_);var li:=OmniLight3D.new();li.light_color=Color(1.0,.56,.24);li.omni_range=11.0;li.omni_attenuation=1.1;li.light_energy=.17;li.shadow_enabled=false;Spiel.welt.add_child(li);li.global_position=o+Vector3.UP*1.7;a.dinge.append(li)
	for i in 9:var u:=TAU*i/9.0+.25;var o:=m+Vector3(cos(u),0,sin(u))*randf_range(6.6,7.6);statist(b(o.x,o.z),atan2(cos(u),sin(u)),["klatschen","jubeln","stehen1","trinken_steh","filmen"][i%5])
	for i in 4:var u:=TAU*i/4.0+PI/4;var o:=m+Vector3(cos(u),0,sin(u))*5.9;a.ding(["stahlfass0","stahlfass1"][i%2],b(o.x,o.z),0.0,Vector3(.6,.9,.6))
	if not await a.gehe("Geh in die Mitte des Rings",m,3.0,{"zu_fuss":true}):return 0
	s().waffe_nehmen("faust");Ton.musik("kampf");var G:=[["Smutje Harro","Construction_Male_02",55.0,7.0,"Harro kocht auf der Fähre. Seine Suppe ist gefährlicher als er."],["Die Lerche","Security_Female_01",70.0,8.0,"Die Lerche! Singt im Chor. Haut im Sopran."],["Der Amboss","Security_Male_01",95.0,10.0,"Und jetzt: der Amboss! Er heißt wirklich so. Vorname Detlef."]]
	for i in 3:
		var g:Array=G[i];Spiel.hud.titel("Runde %d"%(i+1),g[0],2.4);Spiel.ruf(p,g[4],4.0);var u:=s().global_position-m;u.y=0;u=-u.normalized() if u.length()>.3 else Vector3(0,0,-1);var o:=m+u*4.2;var e:=a.gegner(g[1],o.x,o.z,atan2(u.x,u.z),"schlaeger",g[2]);e.name_anzeige=g[0];e.schad_nah=g[3];e.weite_sicht=60.0
		if not await a.warte(1.6):return 0
		e.alarm(false)
		if not await a.besiege("Runde %d: Besiege %s"%[i+1,g[0]],[e],{"je":func()->bool:
			if flach(s().global_position,m)>16.0:a.scheitere("Du hast den Ring verlassen. Das zählt als Spaziergang.");return false
			return true}):return 0
		for x in a.dinge:if x is Passant and is_instance_valid(x) and x!=p:x.fig.spiele(["jubeln","klatschen"][randi()%2],.3)
		s().leben=minf(s().leben_max,s().leben+38.0)
		if i<2:
			Spiel.hud.hinweis("Kurze Pause. Jemand reicht dir ein nasses Handtuch.",3.0);if not await a.warte(4.0):return 0
	Ton.musik("");p.ruhe="klatschen"
	if not await a.sprich("Hol dir das Preisgeld bei Knut",p,[["Ringrichter Knut","Drei Runden! Und du stehst noch! Ich habe gegen dich gewettet. Nichts Persönliches."],[ICH,"Geht es Detlef gut?"],["Ringrichter Knut","Der Amboss will wissen, ob du dienstags Zeit hast. Der Chor sucht noch einen Tenor."]]):return 0
	return 1
# ==== Gruenes Leuchten ===============================================================
func q_licht(p:Passant)->int:
	if not await a.gespraech(p,[["Dr. Alke Wieck","Jede Nacht. Draußen vor der Mole. Ein grünes Licht, das wandert."],[ICH,"Ein Boot?"],["Dr. Alke Wieck","Ohne Motor, ohne Funk, ohne Namen? Ich tippe auf leuchtende Quallen. Oder den Klabautermann. Fördergelder gäbe es für beides."],["Dr. Alke Wieck","Geh heute Nacht bis ans Ende der Mole und schau es dir an. Ich würde ja selbst, aber ich habe Schuhe an."]]):return 0
	if Zeit.stunde<22.0 and Zeit.stunde>3.0:
		if not await a.zeitsprung(22.3,"22:18 Uhr, an der Mole",b(-146,204),PI):return 0
	var boot:=a.ding("ruder0",Vector3(20,0,428),0.0);boot.visibility_range_end=500.0;var q:=Vector3(-33.6,0,377.4);var lv:=Passant.neu(MODELL["Levke"]);Spiel.leute.add_child(lv);Spiel.leute.leute.append(lv);a.dinge.append(lv);lv.rolle="rolle";lv.name_anzeige="Levke";lv.fig.ergraue("Levke");lv.unverletzlich=true;lv.ansprechbar=false;lv.fest_y=.10;lv.t=Passant.T.ROLLE;lv.ruhe="rudern";a.rollen["Levke"]=lv
	var la:=OmniLight3D.new();la.light_color=Color(.35,1.0,.55);la.omni_range=9.0;la.shadow_enabled=false;boot.add_child(la);la.position=Vector3(1.25,1.0,0);var ku:=MeshInstance3D.new();var km:=SphereMesh.new();km.radius=.11;km.height=.22;ku.mesh=km;var mt:=StandardMaterial3D.new();mt.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED;mt.disable_fog=true;ku.material_override=mt;ku.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;ku.position=Vector3(1.25,.92,0);boot.add_child(ku)
	var bahn:=[Vector3(20,0,428),Vector3(-66,0,430),Vector3(-88,0,388),Vector3(-66,0,366),q];var zu:=[0.0];var L:=0.0;for i in 4:L+=(bahn[i] as Vector3).distance_to(bahn[i+1])
	var takt:=func(dt:float)->void:
		var nah:=clampf((flach(s().global_position,q)-14.0)/150.0,0.0,1.0);var soll:=L*(1.0-nah);zu[0]=move_toward(zu[0],maxf(zu[0],soll),dt*(2.6 if nah>.02 else 4.0));var r:float=zu[0];var i:=0
		while i<3 and r>(bahn[i] as Vector3).distance_to(bahn[i+1]):r-=(bahn[i] as Vector3).distance_to(bahn[i+1]);i+=1
		var l:=(bahn[i] as Vector3).distance_to(bahn[i+1]);var o:Vector3=(bahn[i] as Vector3).lerp(bahn[i+1],clampf(r/l,0,1));var ri:=((bahn[i+1] as Vector3)-(bahn[i] as Vector3)).normalized();boot.global_position=o+Vector3.UP*(.05*sin(Time.get_ticks_msec()*.0011)-.02);boot.rotation.y=lerp_angle(boot.rotation.y,atan2(-ri.z,ri.x),1.0-exp(-dt*1.5))
		lv.global_position=boot.global_transform*Vector3(-.15,.10,0);lv.fest_y=lv.global_position.y;lv.rotation.y=boot.rotation.y+PI*.5;lv.ziel_blick=lv.rotation.y;var hell:=Zeit.vor/maxf(Zeit.belichtung*Zeit.anpassung,1.0);la.light_energy=hell*2.2*(1.0+.08*sin(Time.get_ticks_msec()*.007));mt.albedo_color=Color(.30,1.0,.52)*(hell*7.0)
		var an:="rudern" if zu[0]<L-.3 else "sitzen1";if lv.ruhe!=an:lv.ruhe=an;lv.fig.spiele(an,.6)
	lv.fig.spiele("rudern",0.0);a.spaeter(3.0,func():Spiel.hud.hinweis("Da draußen! Ein grünes Licht!",4.0))
	var ende:=b(-38.6,382.6);if not await a.gehe("Geh bis ans Ende der Mole",ende,5.0,{"zu_fuss":true,"je":func()->bool:takt.call(a._dt);return true}):return 0
	var w8:=0.0
	while zu[0]<L-.2 and w8<60.0:
		if w8<.01:Spiel.hud.hinweis("Das Licht kommt näher …",4.0)
		w8+=a._dt;takt.call(a._dt)
		if not await a.warte(.0001):return 0
	zu[0]=L;takt.call(1.0);var brennt:=int(Spiel.stand.auftrag)>=7
	if not await a.gespraech(lv,[["Levke","Na? Kein Schlaf oder keine Freunde?"],[ICH,"Die Stadt hält Sie für eine Qualle."],["Levke","Mit achtundsiebzig nimmt man, was man kriegt."],[ICH,"Warum rudern Sie nachts mit einer grünen Laterne?"],["Levke","Mein Vater war der Leuchtturmwärter. 212 Stufen. Als sie den Turm dunkel ließen, habe ich seine Laterne geputzt. Irgendwer muss den Kuttern ja zeigen, wo die Steine liegen."] if not brennt else ["Levke","Als der Turm dunkel war, habe ich den Kuttern gezeigt, wo die Steine liegen. Mit der Laterne meines Vaters. Jetzt brennt er wieder."],[ICH,"Jede Nacht?"] if not brennt else [ICH,"Dann könnten Sie doch zu Hause bleiben."],["Levke","Dienstags nicht. Da ist Chor."] if not brennt else ["Levke","Könnte ich. Aber das Meer und ich, wir unterhalten uns gerade so gut."],["Levke","Wirst du mich verraten?"]]):return 0
	Spiel.auftraege._ziel("Das Boot verschwindet in der Dunkelheit",Vector3.INF,{})
	if not await a.zeitsprung(9.3,"Am nächsten Morgen, vor dem Heimatmuseum",b(-41.6,-12.0),1.57):return 0
	p.setze(b(-43.6,-12.0),-1.57);p.t=Passant.T.ROLLE;p.fig.spiele(p.ruhe,0.0);var w:=await a.wahl("Dr. Alke Wieck: „Und? Was war es? Quallen? Sag, dass es Quallen waren!“",["Die Wahrheit: Levke und ihre Laterne","Das Geheimnis behalten: „Ja. Quallen.“"]);if w<0:return 0
	if w==0:
		if not await a.gespraech(p,[[ICH,"Eine alte Dame mit einer Laterne. Sie passt auf die Kutter auf."],["Dr. Alke Wieck","Oh. … Das ist besser als Quallen. Viel besser. Ich schreibe nichts darüber. Aber ich stelle ihr eine Thermoskanne auf die Mole."]]):return 0
		Spiel.stand["levke"]="wahr";Spiel.meldung("UNBEKANNTE STELLT TEE AUF DIE MOLE")
	else:
		if not await a.gespraech(p,[[ICH,"Quallen. Große. Sehr grüne."],["Dr. Alke Wieck","Ich wusste es! Die Haversunder Laternenqualle! Ich benenne sie nach dir!"],[ICH,"Lieber nicht."]]):return 0
		Spiel.stand["levke"]="geheim";Spiel.meldung("SENSATION: LEUCHTENDE QUALLE VOR DER MOLE");s().kaffee+=1;Spiel.hud.hinweis("Am Bootshaus lag heute früh ein Kaffee mit einem Zettel: „Danke. L.“",5.0)
	return 1
# ==== Einundzwanzig (Maexchen) ========================================================
const WURF:=[31,32,41,42,43,51,52,53,54,61,62,63,64,65,11,22,33,44,55,66,21]
static func wurfname(w:int)->String:return "Einundzwanzig" if w==21 else ("%der-Pasch"%(w/10) if w/10==w%10 else str(w))
static func wuerfle()->int:var x:=randi()%6+1;var y:=randi()%6+1;return maxi(x,y)*10+mini(x,y)
func q_maexchen(p:Passant)->int:
	var w:=await a.wahl("Würfel-Onno: „Einundzwanzig! Fünf Taler Einsatz. Du verdeckst, du sagst an, ich glaube dir. Oder nicht.“",["Ich setze fünf Taler","Wie geht das?","Nein danke"])
	if w==1:
		if not await a.zettel("Einundzwanzig","Zwei Würfel, verdeckt. Die höhere Zahl zählt die Zehner: 5 und 3 sind 53.\nJede Ansage muss höher sein als die davor. Pasch schlägt alles Einfache, 21 schlägt alles.\nMan darf lügen. Wer beim Lügen erwischt wird, verliert ein Leben. Wer zu Unrecht zweifelt, auch.\nJeder hat drei Leben."):return 0
		w=await a.wahl("Würfel-Onno: „Und? Fünf Taler?“",["Ich setze fünf Taler","Nein danke"]);if w==1:w=2
	if w!=0:return 0
	if s().geld<5:a.rede([["Würfel-Onno","Ohne Taler kein Spiel. Ich habe Prinzipien. Zwei."]]);await a.warte(3.0);return 0
	s().geld-=5;var ich:=3;var er:=3;var dran:=true;var an:=-1
	while ich>0 and er>0:
		Spiel.auftraege._ziel("Leben: du %d, Onno %d"%[ich,er],Vector3.INF,{})
		Ton.spiele("wuerfel",-4.0);p.fig.spiele("greifen",.2);if not await a.warte(.9):return 0
		p.fig.spiele(p.ruhe,.4);var wurf:=wuerfle();var r:=WURF.find(wurf)
		if dran:
			var l:=[];var wert:=[];if r>an:l.append("%s ansagen (stimmt)"%wurfname(wurf));wert.append(r)
			var k:=an+1
			while k<WURF.size() and wert.size()<4:
				if k!=r:l.append("%s ansagen (gelogen)"%wurfname(WURF[k]));wert.append(k)
				k+=[2,3,4][randi()%3]
			if wert.is_empty():l.append("Einundzwanzig ansagen (gelogen)");wert.append(20)
			var i:=await a.wahl("Unter deinem Becher: %s.%s"%[wurfname(wurf),"  Zu überbieten: %s"%wurfname(WURF[an]) if an>=0 else ""],l);if i<0:return 0
			var sag:int=wert[i];var zweifel:=clampf(.06+pow(sag/20.0,2.2)*.85,.05,.9) if sag<20 else .8
			if randf()<zweifel:
				if sag==r:er-=1;a.rede([["Würfel-Onno",["Das glaube ich dir nicht! … Oh. Doch.","Lüge! Zeig her! … Hm. Schöne Würfel.","Niemals! … Na so was."][randi()%3]]]);Ton.spiele("fund",-6.0)
				else:ich-=1;a.rede([["Würfel-Onno",["Ha! Deine Nase! Die Nase verrät dich!","Zeig mal. … Dachte ich mir. Du blinzelst.","Gelogen! Und nicht einmal schön."][randi()%3]]]);Ton.spiele("leer",-4.0)
				an=-1;if not await a.warte(3.2):return 0
			elif sag==20:
				er-=1;an=-1;a.rede([["Würfel-Onno","Einundzwanzig? Ich glaube es. Mist."]]);if not await a.warte(3.0):return 0
			else:an=sag;a.rede([["Würfel-Onno","%s? Glaube ich."%wurfname(WURF[sag])]]);if not await a.warte(1.6):return 0
		else:
			var sag:=r if r>an else mini(20,an+1+randi()%3)
			if r>an and randf()<.15:sag=mini(20,r+randi()%3)
			var i:=await a.wahl("Onno schaut unter den Becher: „%s!“"%wurfname(WURF[sag]),["Glaube ich","Du lügst!"]);if i<0:return 0
			if i==1:
				if sag==r:ich-=1;a.rede([["Würfel-Onno","Die reine Wahrheit! %s! Tut sie weh?"%wurfname(wurf)]]);Ton.spiele("leer",-4.0)
				else:er-=1;a.rede([["Würfel-Onno","Erwischt. Da liegt nur eine %s. Woher wusstest du das?"%wurfname(wurf)]]);Ton.spiele("fund",-6.0)
				an=-1;if not await a.warte(3.2):return 0
			elif sag==20:
				ich-=1;an=-1;a.rede([["Würfel-Onno","Einundzwanzig überbietet keiner. Ein Leben, bitte."]]);if not await a.warte(3.0):return 0
			else:an=sag
		dran=not dran
	if ich>0:s().geld+=12;Ton.spiele("kasse",-4.0);Spiel.hud.hinweis("Gewonnen: +12 Taler",3.0);a.rede([["Würfel-Onno","Du lügst wie ein Seemann. Das ist das Netteste, was ich zu dir sagen kann."]]);await a.warte(3.0);return 1
	a.scheitere("Onno streicht deine fünf Taler ein.");return 0
# ==== Der rechte Stiefel (Angeln) =======================================================
func q_angeln(p:Passant)->int:
	var erst:=n.stand("angeln")<2
	if not await a.gespraech(p,[["Angel-Hinni","Halt mal die Rute. Ich muss nur kurz … nein, ich setze mich einfach hin."],[ICH,"Was muss ich tun?"],["Angel-Hinni","Warten. Wenn es zuckt: nichts. Wenn es zieht: ziehen. Das ist das ganze Geheimnis, und ich habe vierzig Jahre dafür gebraucht."]] if erst else [["Angel-Hinni","Du schon wieder! Die Fische haben nach dir gefragt."]]):return 0
	var o:=Vector3(-326.0,3.1,341.8);if not await a.gehe("Stell dich an die Kante der Seebrücke",o,1.6,{"zu_fuss":true}):return 0
	var sp:=s();sp.fest(true);sp.versetze(o,-PI*.5);sp.fest(true);sp.fig.zustand("angeln",.3);Requisit.gib(sp.fig,"angel");Spiel.kamera.setze(sp,-PI*.5+.5);var F:=[["Hering",.55,"Ein Hering. Er schaut enttäuscht."],["Makrele",.8,"Eine Makrele! Sie glitzert wie ein Konfirmand."],["Scholle",.7,"Eine Scholle. Platt, aber freundlich."],["Dorsch",1.0,"Ein Dorsch! Der hat gekämpft!"],["Aal",.9,"Ein Aal. Oder ein sehr feuchter Schnürsenkel."]];var fang:=0;var fehl:=0;var takt_t:=0.0
	Spiel.auftraege._ziel("Fang drei Fische. Warte, bis es richtig zieht",Vector3.INF,{})
	while fang<3:
		var wart:=randf_range(3.0,7.5);var zuck:=randf_range(.8,wart-.8);var gez:=false;var t:=0.0;var frueh:=false
		while t<wart:
			t+=a._dt;if not gez and t>zuck:gez=true;Ton.spiele("plaetschern",-10.0,1.3);Eingabe.ruettle(.12,0.0,.08);Spiel.hud.hinweis("Es zuckt …",1.0)
			if t>.4 and Eingabe.eben("aktion"):frueh=true;break
			if not await a.warte(.0001):_angel_weg();return 0
		if frueh:Spiel.hud.hinweis(["Zu früh! Der Wurm ist weg, der Fisch ist satt.","Zu früh. Hinni seufzt."][randi()%2],2.2);fehl+=1;if not await a.warte(1.6):_angel_weg();return 0
		if frueh:continue
		Ton.spiele("platsch",-6.0,1.2);Eingabe.ruettle(.6,.4,.5);Spiel.hud.hinweis("Es zieht! {aktion}!",1.1);t=0.0;var hat:=false
		while t<1.15:
			t+=a._dt;if Eingabe.eben("aktion"):hat=true;break
			if not await a.warte(.0001):_angel_weg();return 0
		if not hat:
			Spiel.hud.hinweis("Weg ist er. Mit dem Wurm.",2.2);if not await a.warte(1.6):_angel_weg();return 0
			continue
		var f:Array=F[randi()%F.size()];if erst and fang==1:f=["Stiefel",.9,"Ein Stiefel. Ein rechter."]
		var zug:=.35;Spiel.hud.fortschritt_name="Einholen: {aktion} immer wieder drücken".replace("{aktion}",Eingabe.text("{aktion}"));t=0.0
		while zug>0.0 and zug<1.0:
			t+=a._dt;zug-=a._dt*.26*float(f[1])*(1.0+.6*sin(t*2.2));if Eingabe.eben("aktion"):zug+=.105;Eingabe.ruettle(.25,.1,.06);if randf()<.4:Ton.spiele("plaetschern",-10.0,randf_range(.9,1.2))
			Spiel.hud.fortschritt_=clampf(zug,0,1);if not await a.warte(.0001):_angel_weg();return 0
		Spiel.hud.fortschritt_=-1.0
		if zug<=0.0:
			Spiel.hud.hinweis("Abgerissen! Der war mindestens so groß. Mindestens!",2.6);if not await a.warte(2.0):_angel_weg();return 0
			continue
		fang+=1;Ton.spiele("fund",-5.0);Spiel.hud.hinweis("%s   (%d von 3)"%[f[2],fang],3.6);Spiel.auftraege._ziel("Fang drei Fische   (%d von 3)"%fang,Vector3.INF,{});if not await a.warte(2.6):_angel_weg();return 0
	_angel_weg()
	if not erst:a.rede([["Angel-Hinni","Drei Stück. Ich sage allen, das war ich."]]);await a.warte(3.0);return 1
	if not await a.sprich("Zeig Hinni den Fang",p,[["Angel-Hinni","Zwei Fische und ein Stiefel. Ein rechter! … Moment."],["Angel-Hinni","Auf dem Brett an der Promenade hängt seit Wochen ein Zettel: „Gefunden: ein linker Stiefel.“"],[ICH,"Das kann kein Zufall sein."],["Angel-Hinni","In Haversund ist nichts Zufall. Außer meinen Fängen."]]):return 0
	if not await a.nimm("Stell den Stiefel zum Schwarzen Brett an der Promenade",b(-272,213.2),"Rechten Stiefel danebenstellen",2.4):return 0
	Ton.spiele("nehmen",-4.0,.8);s().fig.tu("aufheben",1.0)
	if not await a.zettel("Antwort am Schwarzen Brett","Lieber Finder des rechten Stiefels,\nich habe den linken im März verloren, als ich ein Boot anschob. Den rechten habe ich ihm aus Mitleid hinterhergeworfen.\nDanke. Ich kann jetzt wieder geradeaus gehen.\nF., Fährmann"):return 0
	return 1
func _angel_weg()->void:var sp:=s();Requisit.weg(sp.fig);sp.fig.zustand("");sp.fest(false);Spiel.hud.fortschritt_=-1.0
# ==== Nervensache (Elfmeter) ==============================================================
func q_elfmeter(p:Passant)->int:
	if not await a.gespraech(p,[["Trainer Kalli","Sonntag spielen wir gegen TuS Schlick 09. Wir haben zehn Leute und keinen, der trifft."],[ICH,"Wo steht das Tor?"],["Trainer Kalli","Siehst du? Die Frage hat mir von den anderen zehn noch keiner gestellt! Fünf Schüsse, drei müssen rein."]] if n.stand("elfmeter")<2 else [["Trainer Kalli","Fünf Schüsse, drei Treffer. Der Hinnerk hat geübt. Mit einem Kissen."]]):return 0
	var m:=b(-431,262);var ball0:=b(-431,251);a.ding("fussballtor",Vector3(m.x,ball0.y-.05,m.z))
	var ball:=a.ding("ball",ball0);var tw_:=leute("Torwart Hinnerk",m-Vector3(0,0,.4),0.0,"nervoes");tw_.t=Passant.T.STEHT;var tor:=0;var sp:=s()
	if not await a.gehe("Stell dich hinter den Ball",ball0-Vector3(0,0,2.4),1.8,{"zu_fuss":true}):return 0
	for i in 5:
		ball.global_position=ball0;tw_.fig.position=Vector3.ZERO;tw_.fig.rotation.z=0.0;tw_.steh("nervoes",.2);var stand_:=b(ball0.x+.35,ball0.z-1.9);sp.fest(false);sp.versetze(stand_,PI);sp.fest(true);Spiel.kamera.setze(sp,PI);Spiel.auftraege._ziel("Schuss %d von 5, Treffer: %d"%[i+1,tor],Vector3.INF,{});Spiel.hud.hinweis("Ziel wandert. {aktion}: Ecke festhalten",3.0);var t:=randf()*3.0;var zx:=0.0
		if not await a.warte(.35):_schuss_weg();return 0
		while true:
			t+=a._dt;zx=sin(t*(1.75+.25*i))*3.15;Spiel.hud.ziele=[{"ort":Vector3(m.x+zx,ball0.y+1.0,m.z),"farbe":Hud.GOLD,"text":"","nah":0.0}]
			if not await a.warte(.0001):_schuss_weg();return 0
			if Eingabe.eben("aktion"):break
		var u:=0.0;var kr:=0.0;Spiel.hud.fortschritt_name="Schusskraft: im oberen Drittel, aber nicht ganz voll"
		if not await a.warte(.15):_schuss_weg();return 0
		while true:
			u+=a._dt;kr=.5-.5*cos(u*3.4);Spiel.hud.fortschritt_=maxf(kr,.01);if not await a.warte(.0001):_schuss_weg();return 0
			if (Eingabe.eben("aktion") and u>.3) or u>9.0:break   # ein Doppeldruck beim Zielen darf nicht gleich schiessen
		Spiel.hud.ziele=[];Spiel.hud.fortschritt_=-1.0;sp.fig.tu("kick",1.15);if not await a.warte(.42):_schuss_weg();return 0
		Ton.spiele("schlag",-2.0,1.3);var hoch:=.25+kr*kr*1.75+(1.1 if kr>.93 else 0.0);var dauer:=lerpf(1.25,.52,kr);var ecke:=(signf(zx) if randf()<.15+(.45 if kr<.5 else 0.0) else [-1.0,0.0,1.0][randi()%3]) as float;var tx:=ecke*2.05;var zi:=Vector3(m.x+zx,ball0.y+hoch,m.z+.2)
		if ecke!=0.0:var k:=tw_.create_tween().set_parallel();k.tween_property(tw_.fig,"position",Vector3(-tx,.24,0),.45).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD);k.tween_property(tw_.fig,"rotation:z",ecke*1.25,.45);tw_.fig.spiele("jubeln",.15)
		t=0.0
		while t<dauer:
			t+=a._dt;var q:=clampf(t/dauer,0,1);ball.global_position=ball0.lerp(zi,q)+Vector3.UP*sin(q*PI)*.55*(1.0-kr*.6);ball.rotation.x+=a._dt*14.0;if not await a.warte(.0001):_schuss_weg();return 0
		var vorbei:=absf(zx)>2.9 or hoch>2.15;var gehalten:=not vorbei and absf(zx-tx)<(.75 if kr>.7 else (1.0 if kr>.55 else 1.5)) and hoch<1.9;var nach:=zi+Vector3(0,0,2.4)
		if vorbei:Spiel.hud.titel("Daneben","Der Ball ist jetzt Treibgut",1.7);Spiel.ruf(p,["Das Tor ist DAZWISCHEN!","Hoch gewinnt nicht!"][randi()%2],2.2);nach=zi+Vector3(0,-hoch+.12,7.0)
		elif gehalten:Spiel.hud.titel("Gehalten","",1.6);Spiel.ruf(tw_,["Hab ihn! Ich hab ihn wirklich!","Aua. Aber: hab ihn!"][randi()%2],2.2);nach=ball0+Vector3(zx*.8,.1,7.5);Ton.spiele("schlag",-6.0,.8)
		else:tor+=1;Spiel.hud.titel("Tor!","%d von 3"%mini(tor,3),1.7);Ton.spiele("fund",-3.0);Spiel.ruf(p,["DRIN! Er ist DRIN!","So! Genau so! Merkt euch das Bein!"][randi()%2],2.2);nach=zi+Vector3(0,-hoch+.12,1.6);p.fig.spiele("jubeln",.2)
		nach.y=b(nach.x,nach.z).y+.12;var k2:=ball.create_tween();k2.tween_property(ball,"global_position",nach,.6).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
		if not await a.warte(2.1):_schuss_weg();return 0
		p.fig.spiele(p.ruhe,.4);if tor>=3 or tor+4-i<3:break
	_schuss_weg();tw_.fig.rotation.z=0.0;tw_.fig.position=Vector3.ZERO;tw_.steh("stehen1")
	if tor<3:a.scheitere("%d Treffer reichen nicht. TuS Schlick schickt Blumen."%tor);return 0
	return 1 if await a.sprich("Sprich mit Trainer Kalli",p,[["Trainer Kalli","Drei Stück! Ich weine nicht, das ist der Sand."],[ICH,"Bin ich jetzt im Verein?"],["Trainer Kalli","Du bist jetzt der Verein."]]) else 0
func _schuss_weg()->void:s().fest(false);Spiel.hud.fortschritt_=-1.0;Spiel.hud.ziele=[]
# ==== Nur vier Pakete =====================================================================
const EMPFANG:=["Endlich! Mein neuer Hut! … Das ist eine Lampe. Ich nehme sie trotzdem.","Von meiner Schwester. Bestimmt wieder Marmelade. Hilfe.","Ein Paket! Ich habe gar nichts bestellt. Dann ist es ja geschenkt!","Steht da „zerbrechlich“? Hat sich das bewegt?","Pünktlich? Von der Post? Ist etwas passiert?","Oh! Meine Angelhaken. Fass das unten nicht an. Zu spät?"]
func q_post(p:Passant)->int:
	if not await a.gespraech(p,[["Postbote Enno","Mein Knie sagt Regen, und die Tasche sagt: noch vier Pakete."],[ICH,"Alle hier in der Nähe?"],["Postbote Enno","In Haversund ist alles in der Nähe. Sechs Minuten, dann ist Dienstschluss. Der gilt auch für dich."]]):return 0
	var l:Array=[];for t in Spiel.leute.tuerliste:
		if t[2]:continue
		var o:Vector3=t[0];var d:=flach(o,p.global_position);if d>30.0 and d<190.0 and o.z<176.0 and o.x>-150.0 and o.x<150.0:l.append(t)
	l.shuffle();var w:Array=[]
	for t in l:
		if w.size()>=4:break
		if w.all(func(x):return flach(x[0],t[0])>28.0):w.append(t)
	if w.size()<4:return 0
	var von:=p.global_position;var folge:Array=[]
	while not w.is_empty():w.sort_custom(func(x,y):return flach(x[0],von)<flach(y[0],von));von=w[0][0];folge.append(w.pop_front())
	var zeit:=[360.0];var je:=func()->bool:
		zeit[0]-=a._dt;Spiel.hud.zeit_bis=zeit[0];if zeit[0]<=0.0:a.scheitere("Dienstschluss. Die Pakete schlafen heute im Lager.");return false
		return true
	Requisit.gib(s().fig,"tasche");var texte:=EMPFANG.duplicate();texte.shuffle()
	for i in 4:
		var t:Array=folge[i];var o:Vector3=t[0];var vor:=o+Vector3(-sin(t[1]),0,-cos(t[1]))*.9
		if not await a.nimm("Bring Paket %d von 4 zur Tür"%(i+1),vor,"Klopfen",2.0,{"je":je,"zu_fuss":true}):Requisit.weg(s().fig);return 0
		Ton.spiele3d("klopfen",o+Vector3.UP*1.2,0.0);s().fig.tu("greifen",1.0);var g:Passant
		if i<3:g=statist(o,t[1],"stehen1")
		else:g=leute("Herr Albers",o,t[1])
		g.erscheine(.5);Ton.spiele3d("tuer_auf",o,-6.0)
		if i<3:Spiel.ruf(g,texte[i],3.8);if not await a.warte(2.2):Requisit.weg(s().fig);return 0
		if i<3:g.verschwinde(.7);a.dinge.erase(g)
	Spiel.hud.zeit_bis=-1.0;Requisit.weg(s().fig);var ga:Passant=a.rollen["Herr Albers"]
	if not await a.gespraech(ga,[["Herr Albers","Ein Paket? Für mich? Von wem?"],[ICH,"Absender: Herr Albers."],["Herr Albers","Von mir! Ach, das ist aber nett von mir. Ich habe mich schon gefragt, wann ich mich mal melde."],[ICH,"Was ist denn drin?"],["Herr Albers","Eine Einladung zum Kaffee. Ich glaube, ich sage zu. … Hättest du auch Zeit?"]]):return 0
	s().kaffee+=1;Spiel.hud.hinweis("Kaffee erhalten",2.5);return 1
# ==== Fuenf fehlen ==========================================================================
func q_schafe(p:Passant)->int:
	if not await a.gespraech(p,[["Schäferin Gesche","Das Gatter war zu. Ich schwöre es. Eine von denen kann Riegel."],[ICH,"Wie treibt man Schafe?"],["Schäferin Gesche","Man geht dahin, wo sie nicht sein sollen. Dann gehen sie dahin, wo du nicht bist. Bring sie zu mir. Und nicht rennen, sonst sind sie in Lissabon."]]):return 0
	var g:=p.global_position;var l:Array=[];for q in [[-88,-190],[-76,-193],[-64,-188],[-140,-190],[-152,-193]]:
		var t:=Tier.neu("Sheep_White_01");Spiel.fauna.add_child(t);a.dinge.append(t);t.setze(b(q[0],q[1]),randf()*TAU);t.scheu=0.0;t.verhalten=Tier.V.PFAD;t.scale=Vector3.ONE*randf_range(.94,1.06);l.append(t)
	var da:={};var ruf_:=2.0
	while da.size()<5:
		var z:=[]
		for t in l:if not da.has(t):z.append({"node":t,"farbe":Hud.GOLD,"nah":5.0})
		z.append({"ort":g,"farbe":Neben.FARBE,"text":"Gatter","nah":0.0,"r":6.0});Spiel.hud.auftrag(a.titel_akt,"Treib die Schafe zu Gesche   (%d von 5)"%da.size());Spiel.hud.ziele=z
		if not await a.warte(.2):return 0
		ruf_-=.2;var sp:=s().global_position
		for t in l:
			if da.has(t):continue
			var o:Vector3=t.global_position
			if flach(o,g)<6.5:
				da[t]=true;var q:=g+Vector3(randf_range(-3.5,3.5),0,randf_range(1.2,3.0));t.tempo=.9;t.pfad=PackedVector3Array([b(q.x,q.z)]);t.laut(-3.0);Ton.spiele("fund",-8.0,1.0+.08*da.size());continue
			var ab:=o-sp;ab.y=0;var e:=ab.length();var ri:=Vector3.ZERO
			if e<9.0:
				ri=ab.normalized();var hin:=(g-o);hin.y=0;ri=(ri+hin.normalized()*.45).normalized();t.tempo=lerpf(3.6,1.3,clampf(e/9.0,0,1))*(1.35 if s().rennt else 1.0)
				if e<3.0 and randf()<.12:t.laut(-4.0)
			elif randf()<.03:ri=Vector3(randf()-.5,0,randf()-.5).normalized();t.tempo=.7
			if ri!=Vector3.ZERO:var q:=o+ri*3.5;q.x=clampf(q.x,-172.0,-46.0);q.z=clampf(q.z,-206.0,-180.5);t.pfad=PackedVector3Array([b(q.x,q.z)])
		if ruf_<0.0:ruf_=randf_range(10,16);Spiel.ruf(p,["Von hinten! Nein, das ANDERE Hinten!","Langsam! Die sind empfindlich!","Das ist Berta. Berta kennt den Riegel.","Du machst das besser als mein Hund. Der hat gekündigt."][randi()%4],3.2)
	Spiel.hud.ziele=[]
	return 1 if await a.sprich("Sprich mit Gesche",p,[["Schäferin Gesche","Eins, zwei, drei … ich schlafe dabei immer ein. Fünf! Alle da."],[ICH,"Und Berta?"],["Schäferin Gesche","Berta bekommt ein Vorhängeschloss. Und du ein paar Taler. In umgekehrter Reihenfolge wäre es auch gegangen."]]) else 0
# ==== Unter Wasser ===========================================================================
func q_verehrer(p:Passant)->int:
	if not await a.gespraech(p,[["Fischer Focke","Es geht um Telse. Vom Blumenladen in der Kirchgasse."],["Fischer Focke","Ich kaufe seit zwei Jahren jeden Montag Tulpen. Ich habe gar keine Vase."],[ICH,"Und was sagst du zu ihr?"],["Fischer Focke","„Tulpen.“ … Könntest du mal mit ihr reden? Unauffällig?"]]):return 0
	var t:=leute("Telse",b(80.6,-70.0),0.0,"stehen2")
	if not await a.nimm("Sprich mit Telse vor dem Blumenladen in der Kirchgasse",t,"Ansprechen: Telse",2.3,{"blick":true}):return 0
	var gut:=0;var w:=await a.wahl("Telse: „Blumen? Oder nur gucken?“",["Es gibt da einen Fischer. Er hat keine Vase.","Focke findet, du riechst besser als Fisch.","Ein Freund von mir ist krank vor Liebe und Hering."]);if w<0:return 0
	var an:=[["Telse","Der Montags-Mann? Keine VASE? … Was macht er denn dann mit hundertvier Tulpen?"],["Telse","Das ist … hier in Haversund ist das vermutlich ein Kompliment."],["Telse","Hering vergeht. Das andere meistens auch. Aber sag: Ist es der, der immer nur ein Wort sagt?"]];gut+=1 if w!=1 else 0
	if not await a.gespraech(t,[an[w],[ICH,"Er redet wenig. Aber er meint es."],["Telse","Dann soll er es selbst sagen. Um sechs, am Denkmal. Und bitte einen ganzen Satz. Mit Verb."]]):return 0
	if not await a.sprich("Geh zurück zu Focke an die Kaikante",p,[["Fischer Focke","Und? Was hat sie gesagt?"],[ICH,"Um sechs am Denkmal. Sie möchte einen ganzen Satz."],["Fischer Focke","EINEN GANZEN? … Du musst mitkommen. Du stellst dich hinter mich. Wenn ich huste, flüsterst du."]]):return 0
	if not await a.zeitsprung(18.0,"18 Uhr, am Denkmal",b(6.4,-26.4),1.57):return 0
	p.setze(b(4.6,-26.0),1.57);p.ruhe="nervoes";p.fig.spiele("nervoes",0.0);p.t=Passant.T.ROLLE;t=leute("Telse",b(2.9,-26.0),-1.57,"stehen2");t.setze(b(2.9,-26.0),-1.57);p.halte("beutel")
	if not await a.warte(.6):return 0
	if not await a.gespraech(p,[["Telse","Guten Abend, Montags-Mann.","Fischer Focke"],["Fischer Focke","Tul… *hust*","Telse"]]):return 0
	w=await a.wahl("Focke hustet. Was flüsterst du?",["„Ich habe keine Vase, weil ich nur deinetwegen komme.“","„Du bist schöner als ein voller Kühlraum.“","„Das Wetter. Sag was über das Wetter!“"]);if w<0:return 0
	var sag:=["Ich habe keine Vase, weil ich nur deinetwegen komme.","Du bist schöner als ein voller … Kühlraum.","Das Wetter ist … da."];var re:=["Oh. … Das war ein ganzer Satz. Mit Nebensatz!","Wie voll?","Ja. Das Wetter ist da. Du auch. Das ist doch ein Anfang."];gut+=[2,1,0][w]
	if not await a.gespraech(p,[["Fischer Focke",sag[w],"Telse"],["Telse",re[w],"Fischer Focke"],["Fischer Focke","*hust* *hust*","Telse"]]):return 0
	w=await a.wahl("Er hustet schon wieder!",["„Frag sie, ob sie mit dir rausfährt.“","„Schenk ihr einen Fisch.“","„Atmen, Focke. Einfach atmen.“"]);if w<0:return 0
	sag=["Willst du … mal mit rausfahren? Morgen? Es gibt Kaffee. Und Wasser. Viel Wasser.","Ich habe dir einen Dorsch mitgebracht. Er heißt … Dorsch.","*atmet*"];re=["Kaffee und Wasser. Klingt nach einem Plan. Ich bringe die Vase mit.","Für mich? Den stelle ich ins Schaufenster!","Du atmest sehr schön, Focke."];gut+=[2,1,1][w]
	if not await a.gespraech(p,[["Fischer Focke",sag[w],"Telse"],["Telse",re[w],"Fischer Focke"],["Telse","Und du dahinten kannst jetzt aufhören zu flüstern. Ich habe Ohren.",ICH]]):return 0
	t.ruhe="lachen";t.fig.spiele("lachen",.3);if gut>=4:s().geld+=15;Spiel.hud.hinweis("Telse steckt dir einen Strauß und 15 Taler zu.",4.0)
	await a.warte(1.5);return 1
# ==== Acht Namen ===============================================================================
const JA:=["Für den Leuchtturm? Sofort. Wo ist der Stift?","Ich unterschreibe alles. Ich bin Beamter.","Na gut. Aber nur mit Bleistift.","Mein Mann ist Fischer. Her damit!","Licht an! Schreib mich zweimal auf!","Ich kann nicht schreiben. Ich male eine Möwe, ja?","Wenn Rolvering dagegen ist, bin ich dafür.","Endlich fragt mal einer!","Gern. Darf ich den Stift behalten?","Jonte hätte auch unterschrieben. Zwei Löffel Zucker, sag ich nur."]
const NEIN_:=["Ich unterschreibe nur bei Vollmond.","Kein Interesse. Ich schlafe besser im Dunkeln.","Nachher ist es wieder ein Zeitungsabo.","Fragen Sie meine Frau. Die ist auch dagegen.","Ich habe meinen Namen gerade nicht dabei."]
func q_unterschriften(p:Passant)->int:
	if not await a.gespraech(p,[["Swantje","Seit der Turm dunkel ist, sind drei Kutter auf die Steine gelaufen. Das Rathaus sagt: erst ab zweihundert Unterschriften."],[ICH,"Und wie viele fehlen?"],["Swantje","Acht. Ich stehe seit elf Tagen hier, die Leute wechseln schon die Straßenseite. Sprich du sie an. Dich kennt noch keiner."]]):return 0
	var z:=[0];var jl:=JA.duplicate();jl.shuffle();var gef:={}
	n.faenger=func(l:Passant)->bool:
		if l==p or l.rolle in ["personal","rolle","ereignis"]:return false
		var id:=l.get_instance_id();l.schau(s().global_position);l._warte=maxf(l._warte,3.5)
		if gef.has(id):Spiel.ruf(l,"Habe ich schon. Links oben, der große Schnörkel." if gef[id] else "Immer noch nein.",2.6);return true
		var ja:=randf()<.74;gef[id]=ja;s().fig.tu("greifen",1.2)
		if ja:z[0]+=1;Spiel.ruf(l,jl[z[0]%jl.size()],3.2);Ton.spiele("papier",-4.0);Ton.spiele("fund",-9.0,1.0+.05*z[0])
		else:Spiel.ruf(l,NEIN_[randi()%NEIN_.size()],3.0)
		return true
	var war:=-1
	while z[0]<8:
		if war!=z[0]:war=z[0];a._ziel("Sprich Leute auf der Straße an   (%d von 8 Unterschriften)"%war,Vector3.INF,{})
		if not await a.warte(.1):n.faenger=Callable();return 0
	n.faenger=Callable()
	return 1 if await a.sprich("Bring Swantje die Liste",p,[["Swantje","Acht! Und eine Möwe. Die zählt."],[ICH,"Was passiert jetzt?"],["Swantje","Jetzt geht die Liste ins Rathaus, und dort in eine Schublade. Aber in eine VOLLE. Das ist ein Unterschied."]]) else 0
