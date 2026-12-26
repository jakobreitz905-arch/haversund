class_name Passanten extends Node3D
## Belebt die Stadt rund um den Spieler: Fussgaenger je nach Uhrzeit und Viertel, Personal in Laeden, Bewohner mit festem Tagesablauf
const STADT:=["Female_Adult_05","Female_Adult_08","Female_Adult_11","Female_Adult_15","Male_Adult_02","Male_Adult_06","Male_Adult_07","Male_Adult_08","Male_Adult_13","Male_Adult_14","Business_Female_01","Business_Female_02","Business_Male_02","Business_Male_07"]
const HAFEN:=["Construction_Male_02","Construction_Male_03","Construction_Male_07","Construction_Female_01","Wood_Male_01","Delivery_Male_01"]
const SPORT:=["Sports_Female_02","Sports_Male_04"]
var netz:Netz;var welt:Welt;var leute:Array[Passant]=[];var _t:=0.0;var personal:={};var _da:Array=[];var bewohner:Array=[];var aus:=false
var modelle:Array[String]=[];var hafen:Array[String]=[];var sport:Array[String]=[];var _pt:=0.0
func _init(w:Welt,n:Netz)->void:welt=w;netz=n
func _ready()->void:
	for x in [[STADT,modelle],[HAFEN,hafen],[SPORT,sport]]:
		for m in x[0]:if ResourceLoader.exists("res://figuren/%s.scn"%m):x[1].append(m)
	_bewohner_anlegen();_plaetze_anlegen()
var _fuell:=0.0;var _letzt:=Vector3.INF
## Wie viele Leute sind um diese Zeit an diesem Ort unterwegs (0..1)
func dichte(p:Vector3)->float:
	var h:=Zeit.stunde;var tag:=smoothstep(5.0,8.5,h)*(1.0-smoothstep(18.5,23.0,h));var stadt:=clampf(1.25-Vector2(p.x,p.z).length()/290.0,.0,1.0);var o:=.18+.82*stadt
	if p.x>150 and p.z>180:o=.55*smoothstep(5,6,h)*(1.0-smoothstep(16,18,h))+.06
	elif p.z>195 and p.x<-150:o=.55*smoothstep(8,11,h)*(1.0-smoothstep(18,21,h))+.05
	elif p.z<-215:o=.06
	return clampf((o*tag+.10*stadt)*(1.0-.55*Zeit.regen),0.0,1.0)
func _modell(p:Vector3)->String:
	if p.x>150 and p.z>185 and hafen.size()>0 and randf()<.85:return hafen[randi()%hafen.size()]
	if p.z>195 and p.x<-150 and sport.size()>0 and randf()<.35:return sport[randi()%sport.size()]
	# moeglichst niemanden doppelt zeigen
	for i in 6:
		var m:=modelle[randi()%modelle.size()];var da:=false
		for l in leute:if l.fig.modell==m:da=true
		if not da:return m
	return modelle[randi()%modelle.size()]
func _sichtbar(p:Vector3)->bool:
	var c:=get_viewport().get_camera_3d();return c!=null and c.is_position_in_frustum(p+Vector3.UP) and c.global_position.distance_to(p)<75.0
func _physics_process(dt:float)->void:
	if aus or Spiel.spieler==null:return
	_t-=dt;_pt-=dt;var p:=Spiel.spieler.global_position
	# nach einem Ortswechsel (Bild ist dann schwarz) die Strassen sofort beleben
	if _letzt.distance_to(p)>45.0:_fuell=.5;_pt=0.0;_t=0.0
	_letzt=p;_fuell-=dt
	if _pt<=0.0:_pt=.8 if _fuell<=0.0 else .1;_personal();_bewohner_takt();_plaetze_takt(p,_fuell>0.0)
	if _t>0.0:return
	_t=.18 if _fuell<=0.0 else 0.0;var n:=0
	for i in range(leute.size()-1,-1,-1):
		var l:=leute[i];if not is_instance_valid(l):leute.remove_at(i);continue
		if l.rolle!="passant":continue
		var d:=l.global_position.distance_to(p);if d>105.0 or (d>62.0 and not _sichtbar(l.global_position) and (l.ko or d>80.0)):l.queue_free();leute.remove_at(i)
		else:n+=1
	var soll:=int(float(Einstellungen.wert("leute"))*dichte(p))
	if n<soll:
		_erzeuge(p,_fuell>0.0)
		if _fuell>0.0:for k in 2:if n+k+1<soll:_erzeuge(p,true)
	elif n>soll+3:
		for l in leute:
			if l.rolle=="passant" and not l.ko and not _sichtbar(l.global_position) and l.global_position.distance_to(p)>35.0:leute.erase(l);l.queue_free();break
var _nah:PackedInt32Array=[];var _nah_ort:=Vector3.INF
func _erzeuge(p:Vector3,sofort:=false)->void:
	if _nah_ort.distance_to(p)>12.0:
		_nah_ort=p;_nah.clear()
		for i in netz.gehn.size():if netz.gehn[i].distance_to(p)<88.0 and not netz.gehk[i].is_empty():_nah.append(i)
	if _nah.is_empty():return
	for versuch in 10:
		var i:=_nah[randi()%_nah.size()];var k:=netz.gehn[i];var d:=k.distance_to(p);if d<(9.0 if sofort else 24.0):continue
		if sofort and d>62.0 and randf()<.6:continue
		if not sofort and d<70.0 and _sichtbar(k):continue
		if sofort and netz.gehk[i].size()>0:
			# mitten auf dem Weg beginnen, nicht nur an den Ecken
			var w:PackedVector3Array=netz.gehk[i][randi()%netz.gehk[i].size()][1];if w.size()>1:var u:=randi()%(w.size()-1);k=w[u].lerp(w[u+1],randf())
		var zu:=false
		for l in leute:if l.global_position.distance_to(k)<4.0:zu=true
		if zu:continue
		var a:=Passant.neu(_modell(k));add_child(a);a.setze(k+Vector3(randf_range(-.6,.6),0,randf_range(-.6,.6)));a.knoten=i;leute.append(a);a.t=Passant.T.WEG
		if a.fig.modell in SPORT:a.tempo=randf_range(2.3,2.9);a.geh_art="joggen"
		neuer_weg(a);return
func neuer_weg(a:Passant)->void:
	if a.rolle=="bewohner":return
	if a.knoten<0 or a.global_position.distance_to(netz.gehn[a.knoten])>6.0:a.knoten=netz.gehknoten(a.global_position)
	var k:Array=netz.gehk[a.knoten];if k.is_empty():a.steh(a.ruhe);return
	var w:=[];var s:=0.0
	for e in k:
		var g:=1.0 if e[0]!=a.letzter else .06
		if e[3]=="quer":g*=.42
		elif e[3] in ["markt","promenade","kai","pier"]:g*=1.6
		elif e[3]=="hafen" and not a.fig.modell in HAFEN:g*=.05
		w.append(g);s+=g
	var r:=randf()*s;var i:=0
	while i<w.size()-1 and r>w[i]:r-=w[i];i+=1
	var e:Array=k[i];a.letzter=a.knoten;a.knoten=e[0];a.kante_quer=e[3]=="quer";a.t=Passant.T.WEG;a.geh(e[1])
func am_ziel(a:Passant)->void:
	if a.rolle=="bewohner":return
	# ab und zu stehen bleiben: Telefon, Umsehen, Schaufenster
	if randf()<.13 and not a.kante_quer and not a.fig.modell in SPORT:
		a.steh(["telefon","tippen","umsehen","warten"][randi()%4]);var z:=randf_range(6.0,16.0);get_tree().create_timer(z,false).timeout.connect(a.weitergehen)
		return
	neuer_weg(a)
func fluchtweg(a:Passant,vor:Vector3)->void:
	var best:Array=[];var b:=-1e9;if a.knoten<0:a.knoten=netz.gehknoten(a.global_position)
	var von:=netz.gehknoten(a.global_position)
	for e in netz.gehk[von]:var d:=netz.gehn[e[0]].distance_to(vor);if d>b:b=d;best=e
	if best.is_empty():return
	var p:PackedVector3Array=[netz.gehn[von]] if netz.gehn[von].distance_to(vor)>a.global_position.distance_to(vor)-1.0 else PackedVector3Array();p.append_array(best[1]);a.knoten=best[0];a.letzter=von;a.geh(p)
func liegt(a:Passant)->void:
	if a.rolle=="passant":get_tree().create_timer(28.0,false).timeout.connect(a.aufwachen)
func schreck(ort:Vector3,r:float)->void:
	for l in leute:if is_instance_valid(l) and l.global_position.distance_to(ort)<r:l.fliehe(ort)
func zeuge(ort:Vector3,r:float)->Passant:
	var best:Passant=null;var b:=r
	for l in leute:
		if not is_instance_valid(l) or l.ko:continue
		var d:=l.global_position.distance_to(ort);if d<b and d>.5:
			var q:=PhysicsRayQueryParameters3D.create(l.kopf(),ort+Vector3.UP*1.3,1);if get_world_3d().direct_space_state.intersect_ray(q).is_empty():b=d;best=l
	return best
func alle_weg()->void:
	for l in leute:if is_instance_valid(l) and l.rolle in ["passant","platz"]:l.queue_free()
	leute=leute.filter(func(x):return is_instance_valid(x) and not x.rolle in ["passant","platz"]);_letzt=Vector3.INF
	for i in _besetzt:plaetze[i].wer.clear()
	_besetzt.clear()
# ---- Personal und Gaeste in Raeumen --------------------------------------
## Raum: [Modell am Tresen, Anzeigename, offen von, bis, Gaeste max, Zeilen]
const RAEUME:={"cafe":["Female_Adult_09","Birte Lönn",6.5,20.0,3],"anker":["Male_Adult_12","Wirt Ubbo",15.0,25.5,9],"fisch":["Chef_Female_01","Fischhändlerin Jorid",7.0,18.0,0],"schiff":["Male_Adult_13","Herr Quast",8.0,18.5,0],"bote":["Business_Female_01","Redaktion",8.0,19.0,0],"museum":["Business_Male_07","Museumswart",10.0,17.0,0],"wache":["Police_Female_01","Wachtmeisterin Tietje",0.0,24.0,0],"kontor":["Business_Male_02","Buchhalter",8.0,17.0,0],"fischhalle":["Wood_Male_01","Auktionator",5.0,11.0,0]}
var immer:Array[String]=[] # Raeume, die fuer einen Auftrag offen bleiben
func _offen(r:Array)->bool:var h:=Zeit.stunde;return (h>=r[2] and h<r[3]) or (r[3]>24.0 and h<r[3]-24.0)
func _personal()->void:
	var p:=Spiel.spieler.global_position
	for n in RAEUME:
		var r:Array=RAEUME[n];var ort:Dictionary={}
		for o in welt.daten.orte:if o.n==n and o.a=="theke":ort=o;break
		if ort.is_empty():continue
		var q:=Vector3(ort.p[0],ort.p[1],ort.p[2]);var nah:bool=q.distance_to(p)<48.0 and (_offen(r) or n in immer) and not n in gesperrt
		if nah and not personal.has(n):
			var l:=[];var a:=_stell(r[0],q,ort.d,"stehen1");a.name_anzeige=r[1];a.rolle="personal";a.set_meta("raum",n);l.append(a)
			var pl:=[]
			for o in welt.daten.orte:if o.n==n and o.a in ["sitz","hocker"]:pl.append(o)
			pl.shuffle();var h:=Zeit.stunde;var voll:=int(r[4]*(clampf(.35+.65*smoothstep(18,21,h),0,1) if n=="anker" else .8))
			for i in mini(voll,pl.size()):
				var g:=_stell(modelle[randi()%modelle.size()],Vector3(pl[i].p[0],pl[i].p[1],pl[i].p[2]),pl[i].d,"tisch1" if pl[i].a=="sitz" else "sitzen1");g.rolle="gast";l.append(g)
			personal[n]=l
		elif not nah and personal.has(n) and (q.distance_to(p)>58.0 or not (_offen(r) or n in immer or not welt.raum_bei(p).is_empty())):
			for a in personal[n]:if is_instance_valid(a):leute.erase(a);a.queue_free()
			personal.erase(n)
var gesperrt:Array[String]=[]
func raum_leeren(n:String)->void:
	if personal.has(n):
		for a in personal[n]:if is_instance_valid(a):leute.erase(a);a.queue_free()
		personal.erase(n)
func _stell(m:String,p:Vector3,d:float,anim:String)->Passant:
	var a:=Passant.neu(m);add_child(a);a.fest_y=p.y;a.setze(p,d);a.ruhe=anim;a.steh(anim,0.0,randf());leute.append(a);return a
# ---- Bewohner mit Tagesablauf --------------------------------------------
## [Name, Modell, Zeilen, Plan [[Stunde, x, z, Bewegung, Blick]]]; Stunde aufsteigend, letzter Eintrag gilt bis zum naechsten Morgen; x=999 heisst "zu Hause" (nicht zu sehen)
const PLAENE:=[
	["Hauke Tamms","Gardener_Male_01",["Der Nebel kommt heute früh. Dein Onkel hätte gesagt: Erst den Kompass, dann den Kaffee.","Auf der Mole beißt es am besten, wenn die Laternen angehen.","Die Rolvering-Schiffe laufen neuerdings nachts aus. Ohne Licht. Das macht man nicht."],[[5.0,-104,188.6,"stehen1",PI],[11.0,-3,188.6,"umsehen",PI],[14.0,-146,240,"stehen2",-1.57],[19.0,14.5,176.5,"warten",0.0],[23.0,999,0,"",0]]],
	["Frau Petersen","Female_Adult_11",["Früher hat der Leuchtturm die ganze Bucht erhellt. Früher.","Auf dem Markt gibt es die besten Äpfel. Sag, ich hätte dich geschickt.","Ich füttere die Möwen nicht. Die Möwen füttern sich selbst, und zwar bei mir."],[[7.5,-15,-18.9,"stehen2",2.2],[11.0,-31,-79,"warten",PI],[14.0,-178,-133,"umsehen",0.0],[17.0,3,-30,"stehen1",1.57],[19.5,999,0,"",0]]],
	["Postbote Enno","Delivery_Male_01",["Post für dich? Nein. Aber schöne Grüße.","Die Hausnummern in der Böttchergasse hat jemand im Sturm gezählt.","Im Birkenweg wohnt einer, der bekommt jede Woche Post von sich selbst."],[[7.0,-8,95,"stehen1",0.0],[9.0,-124,20,"tippen",1.57],[11.5,-243,-60,"stehen2",0.0],[14.0,120,-40,"stehen1",0.0],[16.5,8,146,"warten",1.57],[19.0,999,0,"",0]]],
	["Joggerin Svea","Sports_Female_02",["Kann nicht. Reden. Letzte Runde!","Einmal zum Leuchtturm und zurück, dann schmeckt der Kaffee."],[[6.0,-331,211,"strecken",PI],[7.5,-146,236,"strecken",0.0],[9.0,5,190,"strecken",PI],[10.0,999,0,"",0],[18.0,-262,207,"strecken",PI],[19.5,999,0,"",0]]],
	["Küster Broder","Male_Adult_06",["Die Glocke geht seit dem Winter vier Minuten nach. Niemand hat es bemerkt, also bitte.","Wer Flaschen ins Meer wirft, hat etwas zu sagen. Wer sie sucht, hat Zeit."],[[6.5,-30,-82,"stehen1",PI],[10.0,-37,-150,"arbeiten",0.0],[13.0,-6,-29,"warten",0.0],[16.0,-30,-82,"stehen2",PI],[21.0,999,0,"",0]]],
	["Malerin Ylva","Female_Adult_15",["Dieses Licht! Halt mal still. Nein, doch nicht. Jetzt ist es weg.","Vom Wasserturm aus sieht die Stadt aus wie ein Setzkasten."],[[8.0,-60,188.6,"arbeiten",PI],[12.5,9,113,"stehen1",1.57],[14.5,-146,276,"arbeiten",1.57],[18.0,-331,300,"foto",PI],[20.5,999,0,"",0]]],
	["Zimmermann Thies","Construction_Male_02",["Am Hafen wird gebaut, aber keiner sagt, was.","Halle 7 hat neue Schlösser. Für ein paar Kisten Fisch? Wer es glaubt."],[[6.0,214,236,"arbeiten",0.0],[12.0,130,186,"stehen1",PI],[13.0,250,238,"arbeiten",0.0],[17.5,19,173.6,"stehen2",0.0],[18.5,999,0,"",0]]],
	["Studentin Runa","Female_Adult_05",["Ich lerne. Man sieht es mir nur nicht an.","Im Museum hängt eine Seekarte, auf der die Mole fehlt."],[[9.0,-24,-29,"tippen",1.57],[12.0,3.2,112,"telefon",0.0],[15.0,-186,-150,"tippen",0.0],[19.0,-331,250,"umsehen",PI],[22.0,999,0,"",0]]],
	["Nachtwächter Jens","Security_Male_01",["Nachts ist die Stadt ehrlich. Da knarrt sie, wo sie knarren will.","Um drei fährt ein Lieferwagen zur Halle 7. Jede Nacht. Ohne Licht."],[[0.0,60,150,"umsehen",0.0],[3.0,120,60,"stehen1",0.0],[5.5,999,0,"",0],[20.0,-4,60,"stehen1",0.0],[22.0,4,-60,"umsehen",0.0]]],
	["Frauke","Female_Adult_13",["Dreißig Jahre auf See, und dann zieht man in den Möwenweg. Wegen der Ruhe. Ha!","Der Knurrhahn steuert nach Backbord, wenn man ihn nicht lobt. Dein Onkel wusste das."],[[7.0,-331,336,"stehen1",PI],[10.5,-300,209,"warten",PI],[13.0,-2,188,"stehen2",PI],[17.0,22,173.8,"stehen1",0.0],[21.5,999,0,"",0]]]]
func _bewohner_anlegen()->void:
	for b in PLAENE:
		var m:String=b[1];if not ResourceLoader.exists("res://figuren/%s.scn"%m):m=modelle[bewohner.size()%modelle.size()]
		bewohner.append({"name":b[0],"modell":m,"zeilen":b[2],"plan":b[3],"node":null,"schritt":-1})
func _plan(b:Dictionary)->int:
	var h:=Zeit.stunde;var i:int=(b.plan as Array).size()-1
	for k in b.plan.size():if h>=float(b.plan[k][0]):i=k
	if h<float(b.plan[0][0]):i=b.plan.size()-1
	return i
## Bewohner, die gerade in der Geschichte vorkommen, laufen nicht zusaetzlich herum
func sperre(n:String)->void:
	for b in bewohner:
		if b.name==n:
			b["gesperrt"]=true
			if b.node!=null and is_instance_valid(b.node):leute.erase(b.node);b.node.queue_free();b.node=null
func sperren_auf()->void:
	for b in bewohner:b["gesperrt"]=false
func _bewohner_takt()->void:
	var p:=Spiel.spieler.global_position
	for b in bewohner:
		var i:=_plan(b);var s:Array=b.plan[i];var weg:=float(s[1])>900.0;var z:=Vector3(s[1],0,s[2]);if not weg:z.y=welt.boden_y(z.x,z.z)
		var a:Passant=b.node if b.node!=null and is_instance_valid(b.node) else null
		if a==null:
			if not weg and z.distance_to(p)<95.0 and (z.distance_to(p)>40.0 or not _sichtbar(z) or b.schritt==-1) and not b.get("gesperrt",false):
				a=Passant.neu(b.modell);add_child(a);a.rolle="bewohner";a.bewohner=b;a.name_anzeige=b.name;a.zeilen=b.zeilen;a.setze(z,s[4]);a.ruhe=s[3];a.steh(s[3],0.0,randf());leute.append(a);b.node=a;b.schritt=i
			continue
		if a.ko:continue
		if a.global_position.distance_to(p)>115.0:leute.erase(a);a.queue_free();b.node=null;b.schritt=i;continue
		if b.schritt!=i and a.t!=Passant.T.FLIEHT:
			b.schritt=i
			if weg:_gehe_weit(a,Vector3(-60,0,130));a.set_meta("heim",true)
			else:_gehe_weit(a,z);a.set_meta("heim",false)
			a.set_meta("soll",s)
		elif a.t==Passant.T.WEG and a.pfad.is_empty() or (a.t==Passant.T.FLIEHT and a._flucht<=0.0):
			var so:Array=a.get_meta("soll",s)
			if a.get_meta("heim",false):if not _sichtbar(a.global_position):leute.erase(a);a.queue_free();b.node=null
			else:a.ruhe=so[3];a.steh(so[3]);a.ziel_blick=so[4];a.dreht=true
func _gehe_weit(a:Passant,z:Vector3)->void:
	var w:=netz.fussweg(netz.gehknoten(a.global_position),netz.gehknoten(z));var p:PackedVector3Array=[]
	for i in range(1,w.size()):
		for e in netz.gehk[w[i-1]]:if e[0]==w[i]:p.append_array(e[1]);break
	if z.x<900.0:p.append(z)
	a.t=Passant.T.WEG;a.quer=.25;a.geh(p,randf_range(1.2,1.5),"gehen2")

# ---- Plaetze: Marktstaende, Baenke, Cafes, Strandkoerbe, Gespraeche -------
## je Art: Stunde von, bis, Wahrscheinlichkeit
const PLATZ:={"bank":[7.0,22.0,.36],"stuhl":[8.0,21.0,.5],"korb":[10.0,19.5,.34],"halt":[6.0,22.5,.55],"gruppe":[7.5,22.5,.6],"markt_stand":[7.0,18.5,1.0],"markt_kunde":[8.0,18.0,.65],"bude_theke":[10.0,20.0,1.0],"bude_kunde":[10.5,19.5,.5]}
const HAENDLER:=["Female_Adult_07","Chef_Female_01","Male_Adult_08","Wood_Male_01","Female_Adult_11","Male_Adult_02","Female_Adult_15","Male_Adult_14"]
const HAENDLER_TEXT:=["Äpfel, süß wie Sonntag! Und wie der auch schon halb vorbei.","Frisch vom Kutter! Der Kutter ist auch frisch. Frisch gestrichen.","Zwei zum Preis von zweien. Ich bin ja nicht verrückt.","Der Käse ist jung, die Verkäuferin auch. Eins davon ist gelogen.","Wer feilscht, trägt die Kiste selbst.","Rolvering will den Platz pachten. Den ganzen! Soll er doch das Meer pachten.","Nimm ruhig eine Birne in die Hand. Aber dann heiratest du sie.","Um vier wird es billiger. Um fünf wird es ehrlich."]
var plaetze:Array=[];var _pgitter:={};var _besetzt:PackedInt32Array=[]
func _plaetze_anlegen()->void:
	for o in welt.daten.orte:
		var art:="";if o.n=="platz":art=o.a
		elif o.n in ["markt","bude"]:art=str(o.n)+"_"+str(o.a)
		if not PLATZ.has(art):continue
		var p:=Vector3(o.p[0],o.p[1],o.p[2]);var z:=Vector2i(floori(p.x/48.0),floori(p.z/48.0));if not _pgitter.has(z):_pgitter[z]=PackedInt32Array()
		_pgitter[z].append(plaetze.size());plaetze.append({"art":art,"p":p,"d":float(o.d),"wer":[],"nr":plaetze.size()})
func _platz_will(q:Dictionary)->bool:
	var r:Array=PLATZ[q.art];var h:=Zeit.stunde;if h<r[0] or h>r[1]:return false
	var w:float=r[2];if w<1.0:w*=(1.0-.9*Zeit.regen)*minf(float(Einstellungen.wert("leute"))/30.0,1.25)
	elif Zeit.sturm>.5:return false
	return float(hash([q.nr,Zeit.tag,int(h/2.5)])%1000)<w*1000.0
func _plaetze_takt(p:Vector3,sofort:bool)->void:
	for j in range(_besetzt.size()-1,-1,-1):
		var q:Dictionary=plaetze[_besetzt[j]];q.wer=q.wer.filter(func(a):return is_instance_valid(a) and a.rolle=="platz")
		var d:float=q.p.distance_to(p)
		if q.wer.is_empty() or d>76.0 or (not _platz_will(q) and d>24.0 and not _sichtbar(q.p)):
			for a in q.wer:leute.erase(a);a.queue_free()
			q.wer=[];_besetzt.remove_at(j)
		elif q.art=="gruppe" and randf()<.07:
			var k:int=randi()%int(q.wer.size());for i in int(q.wer.size()):q.wer[i].fig.spiele(["reden1","reden2","reden3","reden4"][randi()%4] if i==k else ["hoeren1","hoeren2"][randi()%2],.6)
	var frei:=int(float(Einstellungen.wert("leute"))*.8)-_besetzt.size();var neu:=14 if sofort else 2;var zx:=floori(p.x/48.0);var zz:=floori(p.z/48.0);var l:=[]
	if frei<=0:return
	for gx in range(zx-2,zx+3):
		for gz in range(zz-2,zz+3):
			var z:=Vector2i(gx,gz);if not _pgitter.has(z):continue
			for i in _pgitter[z]:
				var q:Dictionary=plaetze[i];if not q.wer.is_empty() or i in _besetzt:continue
				var d:float=q.p.distance_to(p);if d>66.0 or (not sofort and (d<8.0 or (d<56.0 and _sichtbar(q.p)))) or not _platz_will(q):continue
				l.append([d,i])
	l.sort_custom(func(a,b):return a[0]<b[0])
	for e in l:
		if neu<=0 or frei<=0:return
		neu-=1;frei-=1;_platz_besetzen(plaetze[e[1]]);_besetzt.append(e[1])
func _platz_besetzen(q:Dictionary)->void:
	var p:Vector3=q.p;var sitz:=["sitzen1","sitzen2","sitzen_um"]
	match q.art:
		"gruppe":
			var n:=2+int(hash([q.nr,int(Zeit.stunde/2.5)])%10>6)
			for k in n:
				var a:float=q.d+TAU*k/n;var o:=p+Vector3(sin(a),0,cos(a))*(.52+.08*n);o.y=welt.boden_y(o.x,o.z);_platz_neu(q,_modell(p),o,a+randf_range(-.12,.12),["reden1","reden2","reden3","reden4"][randi()%4] if k==0 else ["hoeren1","hoeren2"][randi()%2])
		"bank":_platz_neu(q,_modell(p),p,q.d,sitz[randi()%3])
		"stuhl":_platz_neu(q,_modell(p),p,q.d,["tisch1","tisch2"][randi()%2])
		"korb":_platz_neu(q,_modell(p),p,q.d,sitz[randi()%2])
		"halt":_platz_neu(q,_modell(p),p,q.d+randf_range(-.4,.4),["warten","umsehen","telefon","tippen","stehen2"][randi()%5])
		"markt_stand","bude_theke":
			var i:=int(q.nr);var a:=_platz_neu(q,HAENDLER[i%HAENDLER.size()],p,q.d,["arbeiten","stehen1","warten"][i%3]);a.name_anzeige="Marktstand" if q.art=="markt_stand" else "Strandbude";a.zeilen=[HAENDLER_TEXT[i%HAENDLER_TEXT.size()],HAENDLER_TEXT[(i+3)%HAENDLER_TEXT.size()]]
		"markt_kunde","bude_kunde":_platz_neu(q,_modell(p),p+Vector3(randf_range(-.4,.4),0,randf_range(-.2,.2)),q.d,["hoeren1","hoeren2","stehen2","umsehen"][randi()%4])
func _platz_neu(q:Dictionary,m:String,p:Vector3,d:float,anim:String)->Passant:
	var a:=Passant.neu(m);add_child(a);a.rolle="platz";a.setze(p,wrapf(d,-PI,PI));a.ruhe=anim;a.steh(anim,0.0,randf());leute.append(a);q.wer.append(a);return a
