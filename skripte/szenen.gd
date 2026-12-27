class_name Szenen extends Node3D
## Feste kleine Szenen im Stadtleben: Musiker mit Publikum, Angler, Hafenarbeiter, Schachspieler, Fussball am Strand, Strandfeuer, Chor, Boote
## [Name, x, z, von, bis, Wahrscheinlichkeit je Tag, Umkreis]
const LISTE:=[["akkordeon",10.0,185.3,15.5,22.5,1.0,72.0],["gitarre",9.5,-41.0,10.5,18.5,1.0,68.0],["angler",-146.0,232.0,5.5,20.5,1.0,78.0],["angler",-128.0,312.0,6.0,20.0,.8,78.0],["angler",-331.0,346.0,6.0,21.0,1.0,70.0],
	["ladung",212.0,236.0,6.5,17.0,1.0,85.0],["fischfang",92.0,186.5,6.0,12.5,1.0,72.0],["fischfang",-84.0,186.5,13.0,18.0,.7,72.0],["malerin",-306.0,214.0,9.0,18.5,1.0,66.0],["malerin",40.0,187.0,8.0,13.0,.7,66.0],
	["schach",0.0,0.0,9.0,20.0,1.0,60.0],["schach",1.0,0.0,10.0,19.0,.8,60.0],["schach",2.0,0.0,9.5,18.0,.8,60.0],["fussball",-352.0,272.0,10.0,19.5,1.0,85.0],["fussball",-430.0,270.0,14.0,19.0,.7,85.0],
	["kehrer",-19.0,5.4,5.5,11.0,1.0,60.0],["kehrer",44.0,184.0,6.0,10.0,1.0,60.0],["kehrer",-38.0,-66.5,14.0,18.0,1.0,60.0],["anstrich",-160.0,88.0,8.0,17.5,1.0,62.0],["anstrich",70.0,-70.0,8.0,17.0,1.0,62.0],["anstrich",-6.0,62.0,8.0,16.0,.7,62.0],
	["kneipe",19.0,172.1,17.0,25.6,1.0,66.0],["touristen",0.0,-22.0,10.0,17.5,1.0,72.0],["netze",-34.0,189.4,6.0,17.0,1.0,60.0],["paar",-331.0,343.0,17.0,24.0,1.0,60.0],["paar",-60.0,190.2,18.5,23.5,.8,60.0],["zeitung",-6.4,9.6,7.0,18.0,1.0,60.0],
	["unterschriften",-13.0,-58.0,9.0,18.0,1.0,60.0],["feuer",0.0,0.0,19.3,26.0,1.0,85.0],["feuer",1.0,0.0,19.6,25.5,.9,85.0],["feuer",2.0,0.0,19.8,25.0,.7,85.0],["chor",-24.0,-83.6,16.8,19.2,.75,72.0],["dehnen",-256.0,207.6,6.0,10.5,1.0,55.0],["dehnen",-140.0,-168.0,7.0,10.0,.7,55.0]]
var alle:Array=[];var _t:=0.0;var boote:Array=[]
func _ready()->void:
	for x in LISTE:alle.append({"n":x[0],"p":_ort(x),"von":x[3],"bis":x[4],"w":x[5],"r":x[6],"da":false,"leute":[],"dinge":[],"punkte":[],"d":0.0,"t":0.0,"takt":Callable(),"nr":alle.size(),"schluss":false})
	_boote();_wrack()
## Das Wrack der „Swantje Marie“ liegt seit drei Jahren vor der Mole, sechs Meter tief
const WRACK:=Vector3(-72.0,-6.0,338.0)
func _wrack()->void:
	var k:=Node3D.new();k.name="Wrack";add_child(k);k.global_position=WRACK
	var d:=func(n:String,p:Vector3,r:Vector3,s:=1.0)->void:var m:=Requisit.mesh(n,60.0);k.add_child(m);m.position=p;m.rotation=r;m.scale=Vector3.ONE*s
	d.call("kutter2",Vector3(0,.75,0),Vector3(.62,.35,.10),1.0)
	for x in [["kiste2",3.2,.1,3.4,.4],["fischkiste1",-2.6,.0,4.2,1.1],["fischkiste0",-4.4,.05,3.1,2.2],["reuse",5.6,.0,2.2,.7],["tau",1.0,.0,5.1,.0],["stahlfass1",-6.3,.2,2.0,1.4]]:d.call(x[0],Vector3(x[1],x[2],x[3]),Vector3(.18,x[4],.12))
	var z_:=RandomNumberGenerator.new();z_.seed=7
	for i in 26:var w:=z_.randf()*TAU;var e:=z_.randf_range(5.0,17.0);d.call("felsen" if i%5==0 else "schilf",Vector3(cos(w)*e,-.15,sin(w)*e),Vector3(z_.randf_range(-.1,.1),z_.randf()*TAU,z_.randf_range(-.1,.1)),z_.randf_range(.5,1.1) if i%5==0 else z_.randf_range(1.0,1.9))
	var sb:=StaticBody3D.new();sb.collision_layer=1;sb.collision_mask=0;var c:=CollisionShape3D.new();var bx:=BoxShape3D.new();bx.size=Vector3(9.0,2.4,3.0);c.shape=bx;c.rotation=Vector3(.62,.35,.10);c.position=Vector3(0,1.0,0);sb.add_child(c);k.add_child(sb)
func _ort(x:Array)->Vector3:
	if x[0] in ["schach","feuer"]:var p:=Spiel.ort("szene",x[0],int(x[1]));return p
	return Vector3(x[1],Spiel.fauna._hoehe(x[1],x[2]),x[2])
func _zeit(s:Dictionary)->bool:
	var h:=Zeit.stunde;var da:bool=(h>=s.von and h<s.bis) or h<float(s.bis)-24.0
	return da and (Zeit.regen<.35 or s.n in ["ladung"]) and float(hash([s.nr,Zeit.tag])%100)<float(s.w)*100.0
func _physics_process(dt:float)->void:
	if Spiel.spieler==null:return
	_boote_takt(dt);_t-=dt
	if _t<=0.0:
		_t=.6;var p:=Spiel.spieler.global_position
		for s in alle:
			var d:float=s.p.distance_to(p)
			if s.da:
				if d>maxf(s.r,92.0)+22.0 or (not _zeit(s) and d>22.0 and not Spiel.leute._sichtbar(s.p)):_weg(s)
			elif Spiel.laeuft and d<maxf(s.r,92.0) and _zeit(s) and not Spiel.leute.aus and (d>70.0 or not Spiel.leute._sichtbar(s.p) or Spiel.leute._fuell>-1.5) and not s.get("sperre",false):s.da=true;s.schluss=false;s.t=0.0;call("_"+s.n,s)
	for s in alle:
		if not s.da:continue
		s.t+=dt
		if not s.schluss:
			for a in s.leute:
				if not is_instance_valid(a) or a.ko or a.rolle!="szene":s.schluss=true;_stumm(s);break
			if not s.schluss and s.takt.is_valid():s.takt.call(s,dt)
func _stumm(s:Dictionary)->void:
	for k in s.dinge:if is_instance_valid(k) and k is AudioStreamPlayer3D:k.stop()
	for a in s.leute:if is_instance_valid(a) and a.rolle=="szene" and not a.ko and a.t==Passant.T.STEHT:a.fig.spiele("umsehen",.4)
	for q in s.punkte:Spiel.punkt_weg(q)
	s.punkte.clear()
func _weg(s:Dictionary)->void:
	for a in s.leute:if is_instance_valid(a) and a.rolle=="szene":Spiel.leute.leute.erase(a);Uebergang.entferne(a)
	for k in s.dinge:if is_instance_valid(k):Uebergang.entferne(k)
	for q in s.punkte:Spiel.punkt_weg(q)
	s.leute=[];s.dinge=[];s.punkte=[];s.da=false;s.takt=Callable()
func alle_weg()->void:
	for s in alle:if s.da:_weg(s)
# ---- Bausteine ---------------------------------------------------------------
static func blick(von:Vector3,nach:Vector3)->float:return atan2(-(nach.x-von.x),-(nach.z-von.z))
func _f(s:Dictionary,modell:String,p:Vector3,d:float,anim:String,fest:=-999.0)->Passant:
	var a:=Passant.neu(modell if modell!="" else Spiel.leute._modell(Vector3.ZERO));Spiel.leute.add_child(a);a.rolle="szene";if fest>-900.0:p.y=fest;a.fest_y=fest
	else:p.y=Spiel.fauna._hoehe(p.x,p.z)
	a.setze(p,wrapf(d,-PI,PI));a.ruhe=anim;a.steh(anim,0.0,randf());Spiel.leute.leute.append(a);s.leute.append(a);if modell=="":a.fig.toenen(Passanten.TOENE[randi()%Passanten.TOENE.size()])
	return a
func _d(s:Dictionary,n:String,p:Vector3,d:=0.0,y:=-999.0)->MeshInstance3D:
	var m:=Requisit.mesh(n,75.0);add_child(m);if y<-900.0:p.y=Spiel.fauna._hoehe(p.x,p.z)
	else:p.y=y
	m.global_position=p;m.rotation.y=d;s.dinge.append(m);Uebergang.neu.call_deferred(m);return m
func _punkt(s:Dictionary,o:Variant,text:String,tu:Callable,r:=1.8,wenn:=Callable())->void:s.punkte.append(Spiel.punkt(o,text,tu,r,func():return Spiel.fahndung==0 and not s.schluss and (not wenn.is_valid() or wenn.call()),.3))
func _musik(s:Dictionary,n:String,db:=-3.0,weit:=58.0)->AudioStreamPlayer3D:
	var a:=Ton.schleife(n,self,db,weit);a.bus="Umgebung";a.global_position=s.p+Vector3.UP*1.2;a.unit_size=7.0;a.play();s.dinge.append(a);return a
func _kreis(s:Dictionary,n:int,r:float,von:float,bis:float,anim:Array,mitte:=Vector3.INF)->void:
	var m:Vector3=s.p if mitte==Vector3.INF else mitte
	for i in n:var w:=lerpf(von,bis,(i+.5)/n)+randf_range(-.08,.08);var q:=m+Vector3(-sin(w),0,-cos(w))*(r+randf_range(-.3,.4));_f(s,"",q,blick(q,m)+randf_range(-.15,.15),anim[randi()%anim.size()])
## Vom Ort in eine Richtung gehen, bis Wasser kommt; gibt den Platz kurz vor der Kante zurueck
func _kante(p:Vector3,ri:Vector3,ab:=.55)->Vector3:
	for i in 80:var q:=p+ri*(i*.25);if Spiel.welt.bodenart(q.x,q.z)==7:return q-ri*ab
	return p
## Reihum spricht jemand einen Satz
func _spruch(s:Dictionary,dt:float,alle_s:float,l:Array)->void:
	s["sp"]=float(s.get("sp",randf_range(1,alle_s)))-dt
	if s.sp<=0.0:
		s.sp=alle_s*randf_range(.8,1.4);var x:Array=l[randi()%l.size()];if x[0]<s.leute.size() and s.leute[x[0]].fern<16.0:Spiel.ruf(s.leute[x[0]],x[1],maxf(2.6,String(x[1]).length()*.065))
func _applaus(s:Dictionary,ab:int)->void:
	for i in range(ab,s.leute.size()):if randf()<.8:var a:Passant=s.leute[i];a.fig.spiele(["klatschen","klatschen","jubeln"][randi()%3],.3);get_tree().create_timer(randf_range(2.5,4.0),false).timeout.connect(a.ausgeredet)
func _spende(s:Dictionary,nr:int,dank:Array)->void:
	var sp:=Spiel.spieler
	if sp.geld<2:Spiel.hud.hinweis("Dafür reicht dein Geld nicht.",2.5);return
	sp.geld-=2;Ton.spiele("kasse",-8.0,1.3);sp.fig.tu("greifen",1.0);Spiel.ruf(s.leute[nr],dank[randi()%dank.size()],3.4);_applaus(s,nr+1);if not s.has("gespendet"):s["gespendet"]=true;Spiel.ansehen(1)
# ---- Die Szenen ---------------------------------------------------------------
func _akkordeon(s:Dictionary)->void:
	var a:=_f(s,"Male_Adult_16",s.p,0.0,"akkordeon");a.name_anzeige="Ole mit dem Akkordeon";a.zeilen=["Ich spiele nur, was ich kann. Es sind zwei Lieder.","Hafenmusik muss ein bisschen falsch sein, sonst merken die Schiffe nicht, dass sie zu Hause sind.","Das Akkordeon hat meinem Großvater gehört. Er hat es gehasst."];Requisit.gib(a.fig,"akkordeon");_d(s,"instrumentenkasten",s.p+Vector3(.2,0,-1.0),.1);_kreis(s,4,2.9,-1.1,1.1,["hoeren1","hoeren2","stehen2","warten"]);_musik(s,"sz_akkordeon")
	_punkt(s,s.p+Vector3(.2,0,-1.2),"Zwei Taler in den Kasten werfen",_spende.bind(s,0,["Zu gütig! Dafür spiele ich beim nächsten Mal den richtigen Ton.","Danke! Das nächste Lied ist für dich. Es ist dasselbe.","Du hast Ohren. Und Taler. Seltene Mischung!"]),1.6);s.takt=func(q:Dictionary,dt:float):
		if fmod(q.t,33.0)<dt and q.t>5.0:_applaus(q,1)
func _gitarre(s:Dictionary)->void:
	var a:=_f(s,"Female_Adult_06",s.p,2.4,"gitarre");a.name_anzeige="Straßenmusikerin Elin";a.zeilen=["Ein Lied über den Leuchtturm? Hab ich. Ist aber ziemlich dunkel.","Wenn die Bahn klingelt, spiele ich einfach lauter.","Morgen spiele ich am Hafen. Oder ich schlafe aus."];Requisit.gib(a.fig,"gitarre");_d(s,"instrumentenkasten",s.p+Vector3(-.75,0,.9),2.3);_kreis(s,3,2.8,1.6,3.3,["hoeren1","hoeren2","stehen1"]);_musik(s,"sz_gitarre",-2.0,46.0)
	_punkt(s,s.p+Vector3(-.75,0,.9),"Zwei Taler in den Kasten werfen",_spende.bind(s,0,["Oh, danke! Davon kaufe ich eine neue Saite. Die alte singt schon Bass.","Du bist lieb. Sag das nicht weiter, sonst kommen alle.","Das ist mehr, als der Bürgermeister gibt!"]),1.6);s.takt=func(q:Dictionary,dt:float):
		if fmod(q.t,41.0)<dt and q.t>5.0:_applaus(q,1)
func _angler(s:Dictionary)->void:
	var pier:=float(s.p.x)<-300.0;var l:=[Vector3(-1,0,0),Vector3(1,0,0),Vector3(-1,0,0)];var m:=["Male_Adult_10","Gardener_Male_01","Male_Adult_18"]
	for i in (2 if pier else 3):
		var o:Vector3=s.p+Vector3(0,0,(i-1)*(4.2 if not pier else 6.0)+(1.0 if i==1 else 0.0));var ri:Vector3=l[i];if not pier and s.nr%2==1:ri=ri.rotated(Vector3.UP,-.6)
		var q:=Vector3(o.x+ri.x*5.3,3.1,o.z) if pier else _kante(o,ri,1.15);var sitzt:bool=i==1;var a:=_f(s,m[i],q,blick(q,q+ri),"sitz_angeln" if sitzt else "angeln",3.1 if pier else -999.0);var y:=a.global_position.y;if sitzt:_d(s,"stuhl",q-ri*.02,blick(q,q+ri)+PI,y)
		a.zeilen=["Pst. Die Fische hören jedes Wort.","Seit sechs Uhr früh sitze ich hier. Gefangen: einen Schnupfen.","Drei Dorsche und ein Stiefel. Der Stiefel hat am meisten gekämpft.","Früher bissen sie besser. Da war das Leuchtfeuer noch an."];a.set_meta("zeile",randi()%4)
		Requisit.gib(a.fig,"angel");Requisit.seil(a.fig,"R","schnur",null,Vector3(q.x,.02,q.z)+ri*(5.5+i*.7)+Vector3(0,0,.5),Vector3.ZERO,Vector3(0,2.72,-.17));var se:=ri.cross(Vector3.UP);_d(s,"eimer",q+se*.75-ri*.1,0.0,y)
		if i==0:_d(s,"fischkiste1",q-se*.95-ri*.35,.3,y)
func _pendel(a:Passant,s:Dictionary,A:Vector3,B:Vector3,zeit:float)->void:
	if a.rolle!="szene" or s.schluss:return
	var bei_b:=a.global_position.distance_to(B)<a.global_position.distance_to(A);a.fig.spiele("greifen" if randf()<.5 else "aufheben",.25);await get_tree().create_timer(zeit,false).timeout
	if not is_instance_valid(a) or a.rolle!="szene" or a.ko:return
	if bei_b:a.lass()
	else:a.halte("kiste",randi()%4)
	a.t=Passant.T.WEG;a.quer=0.0;a.tempo=1.25 if not bei_b else 1.45;a.geh(PackedVector3Array([A if bei_b else B]))
func _traeger(s:Dictionary,m:String,A:Vector3,B:Vector3)->Passant:
	A.y=Spiel.welt.boden_y(A.x,A.z);B.y=Spiel.welt.boden_y(B.x,B.z);var a:=_f(s,m,A.lerp(B,randf_range(.2,.7)),blick(A,B),"stehen1");a.angekommen.connect(_pendel.bind(a,s,A,B,1.3));a.halte("kiste",randi()%4);a.t=Passant.T.WEG;a.quer=0.0;a.tempo=1.25;a.geh(PackedVector3Array([B]));return a
func _ladung(s:Dictionary)->void:
	var A:Vector3=s.p+Vector3(-7,0,-3);var B:Vector3=s.p+Vector3(8,0,2);_d(s,"palettenstapel",A+Vector3(-1.6,0,0));_d(s,"kistenstapel",A+Vector3(-1.4,0,1.7),.3);_d(s,"palette",B+Vector3(1.5,0,0));_d(s,"tragekiste0",B+Vector3(1.3,0,0),.2,2.32);_d(s,"tragekiste2",B+Vector3(1.75,0,.1),0.0,2.32)
	_traeger(s,"Construction_Male_04",A,B);_traeger(s,"Construction_Male_08",A+Vector3(0,0,1.2),B+Vector3(0,0,1.1));var c:=_f(s,"Construction_Male_01",s.p+Vector3(1,0,-5.5),PI,"akten");c.name_anzeige="Vorarbeiter Gerrit";c.zeilen=["Vorsicht, hier wird gearbeitet. Also, von den anderen.","Kiste ist Kiste. Was drin ist, steht im Papier. Das Papier hat der Chef.","Nach fünf ist hier keiner mehr. Offiziell."]
	var st:=_d(s,"stapler",s.p+Vector3(-12,0,6),PI*.5);_d(s,"staplergabel",s.p+Vector3(-12,0,6),PI*.5);var f:=Figur.neu("Construction_Male_06");st.add_child(f);f.position=Vector3(0,.36,-.18);f.rotation.y=PI;f.spiele("fahren",0.0);s["stapler"]={"s":0.0,"halt":0.0,"ri":1.0,"fig":f};s.takt=_stapler_takt
func _stapler_takt(s:Dictionary,dt:float)->void:
	var z:Dictionary=s.stapler;var st:Node3D=s.dinge[5];var ga:Node3D=s.dinge[6];if not is_instance_valid(st):return
	var L:=26.0;z.halt-=dt;var o:=st.global_position;var sp:=Spiel.spieler.global_position;var vor:=st.global_basis.z*float(z.ri);z.fig.fern=(Spiel.kamera.c.global_position-o).length()
	var d:=sp-o;var frei:=not (d.length()<4.2 and d.dot(vor)>.5 and absf(d.dot(vor.cross(Vector3.UP)))<1.5)
	if not frei and not s.has("hupte"):s["hupte"]=true;Ton.spiele3d("hupe",o,-8.0,1.5,40.0)
	if z.halt<=0.0 and frei:
		z.s+=dt*1.9*z.ri
		if z.s>L:z.s=L;z.ri=-1.0;z.halt=3.0
		elif z.s<0.0:z.s=0.0;z.ri=1.0;z.halt=3.0;s.erase("hupte")
	var u:float=z.s;var p:Vector3=s.p+Vector3(-12.0+u,0,6.0+sin(u/L*PI)*1.2);p.y=Spiel.welt.boden_y(p.x,p.z);st.global_position=p;st.rotation.y=PI*.5-cos(u/L*PI)*.14;ga.transform=st.transform;ga.position.y+=lerpf(.05,.55,smoothstep(0.0,4.0,u)*(1.0-smoothstep(L-4.0,L,u)))
func _fischfang(s:Dictionary)->void:
	var B:Vector3=s.p+Vector3(3.2,0,.2);var A:=_kante(s.p+Vector3(-3.0,0,0),Vector3(0,0,1),.8);_d(s,"fischkiste0",A+Vector3(-1.1,0,-.1),.2);_d(s,"fischkiste1",A+Vector3(-1.1,0,-1.0),-.1);_d(s,"sackkarre",B+Vector3(1.2,0,-.9),2.2);_d(s,"kistenstapel",B+Vector3(1.5,0,.3),.1);_d(s,"tau",A+Vector3(1.2,0,-.2))
	_traeger(s,"Wood_Male_01",A,B);_traeger(s,"Construction_Female_01",A+Vector3(.9,0,-.3),B+Vector3(0,0,1.0));var c:=_f(s,"Male_Adult_18",B+Vector3(-.2,0,-1.6),blick(B+Vector3(-.2,0,-1.6),A),"notiz");c.name_anzeige="Fischer Harm";c.zeilen=["Zwölf Kisten Dorsch. Und eine Kiste, die nicht zählt.","Wer um vier aufsteht, darf um zwölf schlafen. Darf. Kann aber nicht.","Kein Licht am Turm heißt: Zwei Stunden früher rein. Das kostet."]
func _malerin(s:Dictionary)->void:
	var d:=PI;var a:=_f(s,"Female_Adult_17",s.p,d,"malen");a.name_anzeige="Hobbymalerin Gesa";a.zeilen=["Das Meer ist blau. Sagen alle. Schau doch mal hin!","Die Möwe hält nie still. Ich male sie aus dem Gedächtnis und mit Wut.","Willst du es kaufen? Nein? Gut, ich hätte auch nein gesagt."];Requisit.gib(a.fig,"pinsel");var vo:=Vector3(0,0,1);_d(s,["staffelei_hafen","staffelei_leuchtturm","staffelei_moewe"][int(s.nr)%3],s.p+vo*.86,d);_d(s,"farbeimer1",s.p+Vector3(.75,0,.3));_d(s,"stuhl",s.p+Vector3(-1.0,0,-.1),.6)
	if s.nr%2==0:_f(s,"",s.p+Vector3(-.9,0,-1.5),blick(s.p+Vector3(-.9,0,-1.5),s.p+vo),"hoeren1")
	_punkt(s,s.p+vo*.86,"Bild ansehen",func():Spiel.ruf(a,["Na? Ehrlich. Nein, doch nicht ehrlich.","Das Dunkle da ist der Leuchtturm. Früher hatte ich Gelb dafür.","Drei Taler, weil du so lange hingesehen hast. Zwei. Einen? Schade."][randi()%3],3.5),1.5)
func _schach(s:Dictionary)->void:
	var o:Dictionary={};var k:=0
	for q in Spiel.welt.daten.orte:if q.n=="szene" and q.a=="schach":
		if k==[10,11,12].find(int(s.nr)):o=q
		k+=1
	if o.is_empty():return
	var d:=float(o.d);var ri:=Vector3(sin(d),0,cos(d));var a:=_f(s,"Male_Adult_13",s.p+ri*.72,d,"tisch1");var b:=_f(s,"Male_Adult_01",s.p-ri*.72,d+PI,"tisch2");a.zeilen=["Schach. Glaube ich.","Er denkt seit Dienstag über diesen Zug nach.","Der Springer geht zwei vor und eins zur Seite. Wie ich nach dem Anker."];b.zeilen=["Nicht drängeln. Ich habe einen Plan. Er ist nur schlecht.","Remis? Niemals! Na gut. Remis.","Wer hier gewinnt, zahlt den Kaffee. Deshalb dauert es so lange."]
	if s.nr%2==0:_f(s,"",s.p+ri.cross(Vector3.UP)*1.5,blick(s.p+ri.cross(Vector3.UP)*1.5,s.p),"denken")
func _fussball(s:Dictionary)->void:
	var m:=["Sports_Male_02","Sports_Male_03","Sports_Male_02","Female_Adult_12","Sports_Male_04"]
	for i in 5:var w:=TAU*i/5.0+.3;var q:Vector3=s.p+Vector3(sin(w),0,cos(w))*5.6;_f(s,m[i],q,blick(q,s.p),"stehen3")
	var b:=_d(s,"ball",s.p);s["ball"]={"von":0,"nach":2,"u":0.0,"warte":1.0,"p0":Vector3.ZERO,"p1":Vector3.ZERO,"h":1.0,"tritt":false,"dreh":0.0};_ball_an(s,0);b.position.y+=.0;s.takt=_ball_takt
func _ball_an(s:Dictionary,i:int)->Vector3:
	var a:Passant=s.leute[i];var q:=a.global_position+Vector3(-sin(a.rotation.y),0,-cos(a.rotation.y))*.42;q.y=Spiel.welt.boden_y(q.x,q.z)+.11;return q
func _ball_takt(s:Dictionary,dt:float)->void:
	var z:Dictionary=s.ball;var b:Node3D=s.dinge[0]
	if z.warte>0.0:
		z.warte-=dt;b.global_position=_ball_an(s,z.von)
		if z.warte<.38 and not z.tritt:
			z.tritt=true;z.nach=(int(z.von)+1+randi()%4)%5;var a:Passant=s.leute[z.von];a.ziel_blick=blick(a.global_position,s.leute[z.nach].global_position);a.dreht=true;a.fig.spiele("kick",.12)
		if z.warte<=0.0:z.p0=b.global_position;var e:Passant=s.leute[z.nach];e.ziel_blick=blick(e.global_position,z.p0);e.dreht=true;z.p1=e.global_position+(z.p0-e.global_position).normalized()*.42;z.p1.y=Spiel.welt.boden_y(z.p1.x,z.p1.z)+.11;z.u=0.0;z.h=randf_range(.3,2.6);if b.global_position.distance_to(Spiel.kamera.c.global_position)<45.0:Ton.spiele3d("schlag",b.global_position,-16.0,1.5,40.0)
		return
	var l:float=(z.p0 as Vector3).distance_to(z.p1);z.u+=dt*8.5/maxf(l,1.0);var u:float=minf(z.u,1.0);var q:Vector3=(z.p0 as Vector3).lerp(z.p1,u);q.y+=4.0*u*(1.0-u)*z.h;b.global_position=q;z.dreh+=dt*9.0;var qu:Vector3=(z.p1-z.p0).normalized().cross(Vector3.UP);if qu.length()>.5:b.global_basis=Basis(qu.normalized(),-z.dreh)
	if z.u>=1.0:(s.leute[z.von] as Passant).fig.spiele("stehen3",.3);z.von=z.nach;z.warte=randf_range(.7,1.5);z.tritt=false
func _kehrer(s:Dictionary)->void:
	var a:=_f(s,["Construction_Male_07","Gardener_Male_01"][s.nr%2],s.p,PI*.5,"fegen");a.name_anzeige="Straßenkehrer Piet";a.zeilen=["Gestern gefegt, heute wieder. Das ist kein Beruf, das ist Philosophie.","Konfetti vom Hafenfest. Vom letzten.","Wer Brötchen fallen lässt, füttert Möwen. Wer Möwen füttert, macht mir Arbeit."];Requisit.gib(a.fig,"besen");_d(s,"schubkarre1",s.p+Vector3(-1.5,0,.5),1.4);s["x"]=0.0;s.takt=func(q:Dictionary,_dt:float):
		var u:=fmod(q.t,26.0)
		if u>12.0 and not q.has("zog"):q["zog"]=true;var b:Passant=q.leute[0];q.x=1.0-float(q.x);var z:Vector3=q.p+Vector3(2.4*float(q.x),0,0);z.y=Spiel.welt.boden_y(z.x,z.z);b.ruhe="fegen";b.t=Passant.T.WEG;b.quer=0.0;b.geh(PackedVector3Array([z]),.9,"langsam")
		elif u<2.0:q.erase("zog")
func _anstrich(s:Dictionary)->void:
	var best:=-1;var bd:=40.0
	for i in Spiel.leute.tuerliste.size():var t:Array=Spiel.leute.tuerliste[i];if t[2]==0 and t[0].distance_to(s.p)<bd:bd=t[0].distance_to(s.p);best=i
	if best<0:return
	var t:Array=Spiel.leute.tuerliste[best];var d:float=t[1];var f:=Vector3(sin(d),0,cos(d));var r:=f.cross(Vector3.UP);var p:Vector3=t[0]-r*2.3-f*.22;s.p=t[0];var a:=_f(s,"Construction_Male_03",p,d,"malen");a.name_anzeige="Maler Tjark";a.zeilen=["Friesenblau. Der Kunde sagt: Grau. Wir einigen uns auf Wolke.","Salz in der Luft, Farbe ab. Farbe drauf, Salz in der Luft. So habe ich Arbeit bis zur Rente.","Nicht anlehnen. Ist frisch. Zu spät? Steht dir."];Requisit.gib(a.fig,"pinsel");_d(s,"leiter",p-r*1.05+f*.30,d);_d(s,"farbeimer0",p+r*.55+f*.15);_d(s,"farbeimer2",p+r*.9-f*.05);_d(s,"farbeimer1",p-r*.45+f*.1)
func _kneipe(s:Dictionary)->void:
	var m:Vector3=s.p+Vector3(-3.6,0,.0);_d(s,"fass",m);_d(s,"krug",m+Vector3(.08,0,.06),0.0,Spiel.welt.boden_y(m.x,m.z)+.88)
	var l:=["Male_Adult_10","Female_Adult_02","Male_Adult_17","Construction_Male_08"];for i in 4:var w:=TAU*i/4.0+.5;var q:=m+Vector3(sin(w)*.82,0,cos(w)*.72);var a:=_f(s,l[i],q,blick(q,m),"trinken_steh" if i%2==0 else ["reden_eifrig","hoeren1"][i/2]);if i%2==0:Requisit.gib(a.fig,"krug")
	var n:Vector3=s.p+Vector3(3.4,0,.1);for i in 2:var q:=n+Vector3(-.45+.9*i,0,.05);_f(s,["Female_Adult_03","Male_Adult_01"][i],q,blick(q,n),["reden2","hoeren2"][i])
	s.takt=func(q:Dictionary,dt:float):_spruch(q,dt,11.0,[[1,"Und dann sagt der Kapitän: Das ist gar nicht mein Schiff!"],[3,"Noch eine Runde, und ich erzähle die Geschichte mit dem Wal."],[0,"Prost! Auf den Leuchtturm. Möge er sich bessern."],[4,"Ich sage nur so viel: Es war kein Nebel."],[1,"Rolvering zahlt pünktlich. Das macht mir ja gerade Angst."],[2,"Labskaus ist ein Gefühl, kein Gericht."],[5,"Wenn Ubbo die Glocke läutet, bin ich weg. Vorher nicht."]])
func _touristen(s:Dictionary)->void:
	var p:Vector3=s.p+Vector3(-4.2,0,3.6);var a:=_f(s,"Business_Female_04",p,blick(p,p+Vector3(-1,0,1)),"schirm_steh");a.name_anzeige="Stadtführerin Imke";Requisit.gib(a.fig,"schirm",3);a.zeilen=["Die Führung kostet nichts. Das Zuhören kostet Nerven.","Bitte dicht zusammenbleiben. Letzte Woche haben wir jemanden an ein Fischbrötchen verloren."]
	var m:=["Male_Adult_02","Female_Adult_01","Business_Male_05","Female_Adult_12","Male_Adult_07"];for i in 5:var w:=lerpf(-1.0,1.0,i/4.0);var q:=p+Vector3(-1,0,1).normalized().rotated(Vector3.UP,w)*randf_range(2.1,2.9);var b:=_f(s,m[i],q,blick(q,p),["hoeren1","hoeren2","stehen2"][i%3]);if i==1:b.halte("foto");b.steh("foto",0.0)
	s.takt=func(q:Dictionary,dt:float):_spruch(q,dt,8.0,[[0,"Zur Linken das Rathaus. Zur Rechten nicht das Rathaus."],[0,"Der Turm von St. Nikolai neigt sich. Aber nur, wenn man lange im Anker war."],[0,"Das Leuchtfeuer brannte 155 Jahre. Dann kam eine Rechnung."],[0,"Dieser Brunnen hat drei Namen. Zwei davon darf ich nicht sagen."],[2,"Entschuldigung, wo ist hier das Klo?"],[3,"Ist das echt?"],[5,"Bei uns zu Hause ist das Meer größer."],[0,"Hier trafen sich früher die Kapitäne. Heute treffen sich hier die Möwen."]])
func _netze(s:Dictionary)->void:
	_d(s,"reusenstapel",s.p+Vector3(1.4,0,.2),.4);_d(s,"tau",s.p+Vector3(-1.2,0,.4));_d(s,"reuse",s.p+Vector3(.1,0,-.75),1.2);var a:=_f(s,"Wood_Male_01",s.p,0.0,"hocke_arbeit");a.name_anzeige="Netzflicker Boje";a.zeilen=["Ein Netz ist nur eine Sammlung Löcher mit gutem Benehmen.","Jeder Knoten hält. Fragt sich nur, was.","Im Netzgang haben sie früher alle geflickt. Heute flicken sie Dächer."]
func _paar(s:Dictionary)->void:
	var pier:=float(s.p.x)<-300.0;for i in 2:var q:Vector3=s.p+Vector3(-.3+.6*i,0,0);var a:=_f(s,["Female_Adult_08","Male_Adult_14"][i],q,PI+(.12 if i==0 else -.12),["stehen1","stehen2"][i],3.1 if pier else -999.0);a.zeilen=[["Wir zählen Schiffe. Bis jetzt: keins. Es ist wunderbar."],["Pst. Ich wollte gerade etwas Wichtiges sagen. Jetzt ist es weg."]][i]
func _zeitung(s:Dictionary)->void:
	_d(s,"zeitungsstaender",s.p+Vector3(.9,0,.1),PI+.2);var a:=_f(s,"Male_Adult_02",s.p,PI+.4,"stehen1");a.name_anzeige="Zeitungsverkäufer Fiete";a.halte("zeitung");a.steh("reden_eifrig",0.0);_punkt(s,s.p+Vector3(.9,0,.6),"Haversunder Bote kaufen (1 Taler)",Gerede.zeitung_kaufen.bind(a),1.7);s.takt=func(q:Dictionary,dt:float):
		q["sp"]=float(q.get("sp",2.0))-dt
		if q.sp<=0.0:q.sp=randf_range(8.0,13.0);var b:Passant=q.leute[0];if b.fern<22.0:Spiel.ruf(b,"Haversunder Bote! „"+Gerede.schlagzeilen()[randi()%3]+"“",4.2)
func _unterschriften(s:Dictionary)->void:
	var a:=_f(s,"Female_Adult_03",s.p,PI-.3,"akten");a.name_anzeige="Initiative Leuchtturm";a.zeilen=["Unterschreibst du für den Leuchtturm? Es kostet nichts, nur Tinte.","Rolvering sagt, das Feuer sei zu teuer. Ich sage: Dunkelheit ist teurer."];_d(s,"tafel_t_musik",s.p+Vector3(-1.1,0,.2),PI);_f(s,"",s.p+Vector3(.35,0,1.35),blick(s.p+Vector3(.35,0,1.35),s.p),"hoeren1")
	_punkt(s,a,"Für den Leuchtturm unterschreiben",func():
		if Spiel.stand.get("unterschrift",false):Spiel.ruf(a,"Du hast schon unterschrieben. Zweimal wäre Betrug. Dreimal wäre Rathaus.",3.6);return
		Spiel.stand["unterschrift"]=true;Spiel.spieler.fig.tu("notiz");Spiel.ansehen(2);Spiel.ruf(a,"Danke! Das ist Nummer 214. Ab 500 müssen sie zuhören. Ab 1000 müssen sie nicken.",4.2),2.0)
func _dehnen(s:Dictionary)->void:for i in 2:var q:Vector3=s.p+Vector3(i*1.7,0,.3*i);_f(s,["Sports_Female_02","Sports_Male_04"][i],q,.4-.8*i,"strecken" if i==0 else "stehen3")
func _chor(s:Dictionary)->void:
	var m:=["Female_Adult_01","Female_Adult_11","Business_Female_03","Female_Adult_12","Male_Adult_18","Male_Adult_16","Business_Male_03"];for i in 7:var h:=i>=4;var q:Vector3=s.p+Vector3((i-1.5)*.85 if not h else (i-5)*.9,0,0.0 if not h else -.85);var a:=_f(s,m[i],q,PI,["stehen1","stehen2"][i%2]);a.fig.koerper.spricht=true;a.zeilen=["Dienstags ist Probe. Wer den Ton nicht trifft, kommt trotzdem.","Pst, wir singen!"]
	var d:Vector3=s.p+Vector3(0,0,2.4);var c:=_f(s,"Business_Male_07",d,0.0,"reden_eifrig");c.name_anzeige="Kantor Willem";c.zeilen=["Von vorn! Und diesmal zusammen!","Der Sopran ist im Himmel, der Bass im Keller. Bitte alle ins Erdgeschoss."];_kreis(s,3,4.6,PI-.6,PI+.6,["hoeren1","stehen2","hoeren2"],s.p+Vector3(0,0,.4));_musik(s,"sz_chor",-1.0,64.0);s.takt=func(q:Dictionary,dt:float):
		if fmod(q.t,50.5)<dt and q.t>5.0:_applaus(q,8)
static var _flammennetz:ArrayMesh
static func flamme(gr:=1.0)->MeshInstance3D:
	if _flammennetz==null:
		var st:=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in 3:
			var r:=Vector3(cos(PI*i/3.0),0,sin(PI*i/3.0))*.42;for e in [[-1,0],[1,0],[-1,1],[1,0],[1,1],[-1,1]]:st.set_uv(Vector2(e[0]*.5+.5,1.0-e[1]));st.add_vertex(r*e[0]+Vector3.UP*(1.05*e[1]))
		_flammennetz=st.commit()
	var m:=MeshInstance3D.new();m.mesh=_flammennetz;var sm:=ShaderMaterial.new();sm.shader=load("res://shader/flamme.gdshader");m.material_override=sm;m.scale=Vector3.ONE*gr;m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;m.visibility_range_end=170.0;return m
func _feuer(s:Dictionary)->void:
	var f:=flamme(1.0);add_child(f);f.global_position=s.p+Vector3.UP*.30;s.dinge.append(f);var li:=OmniLight3D.new();li.light_color=Color(1.0,.52,.20);li.omni_range=9.0;li.omni_attenuation=1.3;li.light_energy=.5;li.shadow_enabled=false;add_child(li);li.global_position=s.p+Vector3.UP*.95;s.dinge.append(li)
	var n:=5;for i in n:var w:=TAU*i/(n+1)+.5;var q:Vector3=s.p+Vector3(sin(w),0,cos(w))*1.95;q.y=Spiel.welt.boden_y(q.x,q.z);_f(s,"",q,blick(q,s.p),["sitz_boden","sitz_strand"][i%2])
	var w:=TAU*n/(n+1.0)+.5;var g:Vector3=s.p+Vector3(sin(w),0,cos(w))*2.0;var a:=_f(s,"Male_Adult_07",g,blick(g,s.p),"gitarre");a.name_anzeige="Lagerfeuer-Lasse";a.zeilen=["Setz dich! Der Sand ist noch warm.","Den Text habe ich vergessen. Summen geht immer."];Requisit.gib(a.fig,"gitarre");_musik(s,"sz_feuer",-2.0,62.0);var kn:=AudioStreamPlayer3D.new();s.dinge.append(kn);add_child(kn);s.takt=func(q:Dictionary,_dt:float):
		var x:float=.75+.25*sin(q.t*9.1)*sin(q.t*5.3+1.0)+.12*sin(q.t*23.0);(q.dinge[1] as OmniLight3D).light_energy=.42*x*maxf(1.0,1.0/maxf(Zeit.belichtung,.2)*.0+1.0)
# ---- Boote --------------------------------------------------------------------
## [Netz, Tempo, Wegpunkte, Rudernder]
const BOOTE:=[["ruder1",1.25,[[-96,214],[-30,226],[34,216],[70,238],[20,266],[-64,252]],"Female_Adult_15"],["ruder0",1.05,[[-228,322],[-270,338],[-262,372],[-212,366]],"Male_Adult_06"],["kutter1",3.4,[[40,470],[190,410],[330,372],[430,420],[300,500],[120,520]],""],["segel1",2.4,[[-420,400],[-300,430],[-190,470],[-300,520],[-440,480]],""],["segel0",2.0,[[-60,300],[60,330],[90,420],[-10,440],[-60,350]],""]]
func _boote()->void:
	for b in BOOTE:
		var k:=Node3D.new();add_child(k);var m:=Requisit.mesh(b[0],420.0);k.add_child(m);var w:PackedVector3Array=[];for q in b[2]:w.append(Vector3(q[0],0,q[1]))
		var c:=Curve3D.new();var n:=w.size()
		for i in n+1:var v:=w[i%n];var t:=(w[(i+1)%n]-w[(i-1+n)%n])*.17;c.add_point(v,-t,t)
		var f:Figur=null;if b[3]!="":f=Figur.neu(b[3]);k.add_child(f);f.position=Vector3(-.15,.10,0);f.rotation.y=PI*.5;f.spiele("rudern",0.0)
		boote.append({"k":k,"v":b[1],"c":c,"s":randf()*c.get_baked_length(),"f":f,"L":c.get_baked_length(),"gr":randf()*6.0,"an":true})
func _boote_takt(dt:float)->void:
	var p:=Spiel.kamera.c.global_position if Spiel.kamera else Spiel.spieler.global_position
	for b in boote:
		b.s=fmod(b.s+b.v*dt,b.L);var q:Vector3=b.c.sample_baked(b.s,true);var d:=q.distance_to(p);var k:Node3D=b.k;if d>430.0:k.visible=false;continue
		k.visible=true;var z:Vector3=b.c.sample_baked(fmod(b.s+1.5,b.L),true)-q;b.gr+=dt;var st:=.35+Zeit.sturm;k.global_position=q+Vector3.UP*(.05*sin(b.gr*1.1)*st-.02);k.rotation=Vector3(.035*sin(b.gr*.9)*st,atan2(-z.z,z.x),.03*sin(b.gr*1.3+1.0)*st)
		if b.f:b.f.fern=d;b.f.visible=d<150.0
