class_name Garage extends Node3D
## Werkstatt Möwe an Halle 5: Autos kaufen, abholen, umbauen, lackieren. Ein Anruf (Pausenmenue) bringt den Wagen an die naechste Strasse.
## Stand: Spiel.stand.garage=[{"art","farbe","motor","bremse","reifen","panzer","hin"}]; Kopfzahlen als Stufen 0..3
const ORT:=Vector3(206.5,0,231.5)       # Tafel
const HOF:=Vector3(199.0,0,237.0)       # hier steht der Wagen zum Ansehen und Abholen
const PREISE:={"klein":180,"kombi":320,"lieferwagen":420,"limousine":480,"oldtimer":900,"gelaende":1150,"flitzer":1700}
const NAMEN:={"klein":"Möwe 600","kombi":"Nordland Kombi","lieferwagen":"Schlepper","limousine":"Senator","oldtimer":"Admiral 58","gelaende":"Dünenfuchs","flitzer":"Sturmvogel GT"}
const INFO:={"klein":"Klein, wendig, trinkt wenig.","kombi":"Passt alles rein, auch der Hering.","lieferwagen":"Langsam, aber schwer aufzuhalten.","limousine":"Schnell und bequem. Wie Rolvering, nur bezahlt.","oldtimer":"Zwei Farben, viel Chrom, keine Eile.","gelaende":"Kommt überall hoch. Auch über Zäune.","flitzer":"Das Schnellste, was Haversund je gesehen hat."}
const UMBAU:={"motor":{"name":"Motor","preis":140,"info":"Je Stufe 14 Prozent mehr Kraft und 7 Prozent mehr Tempo."},"bremse":{"name":"Bremsen","preis":80,"info":"Je Stufe ein Viertel mehr Bremskraft."},"reifen":{"name":"Reifen","preis":90,"info":"Je Stufe 8 Prozent mehr Halt in Kurven."},"panzer":{"name":"Verstärkung","preis":160,"info":"Je Stufe halbiert sich der Abstand zur Unverwüstlichkeit: Der Wagen hält deutlich mehr aus."}}
const LACK:=[["Rot","a3201b"],["Marine","1f3a66"],["Tannengrün","1f5540"],["Creme","cfc3a4"],["Schwarz","15161a"],["Senf","c08a1e"],["Silber","9da3a8"],["Weiß","e4e2da"],["Bordeaux","551525"],["Petrol","1d5f6b"],["Orange","c9571a"],["Flieder","77619b"],["Mint","7fb8a0"],["Himmelblau","6ea6cf"]]
var wagen:Dictionary[int,Fahrzeug]={};var schau:Fahrzeug=null;var tafel:MeshInstance3D;var _p:Dictionary
static func liste()->Array:
	if not Spiel.stand.get("garage") is Array:Spiel.stand["garage"]=[]
	return Spiel.stand.garage
func _ready()->void:
	tafel=Requisit.mesh("tafel_t_rad",70.0);add_child(tafel);tafel.global_position=boden(ORT);tafel.rotation.y=0.0
	_p=Spiel.punkt(tafel,"Werkstatt Möwe",oeffnen,2.2,func()->bool:return Spiel.fahndung==0 and not Spiel.auftraege.aktiv and int(Spiel.stand.auftrag)>=1,.4)
func boden(p:Vector3)->Vector3:return Vector3(p.x,Spiel.welt.boden_y(p.x,p.z),p.z)
func oeffnen()->void:Spiel.menue.seite_auf("werkstatt")
static func farbe(e:Dictionary)->Color:return Color(String(e.get("farbe","9da3a8")))
static func kosten(e:Dictionary,teil:String)->int:return Folgen.preis(int(UMBAU[teil].preis)*(1+int(e.get(teil,0))))
## Umbauten auf einen Wagen anwenden: immer vom Grundwert aus
static func ruesten(f:Fahrzeug,e:Dictionary)->void:
	var g:Array=Fahrzeug.TYP.get(f.art,[5600.0,31.0,1.0]);var fest:=1.0+.55*int(e.get("panzer",0));if Spiel.spieler and Spiel.spieler.koennen.hat("schrauber"):fest*=1.6
	f.kraft=float(g[0])*(1.0+.14*int(e.get("motor",0)));f.v_max=float(g[1])*(1.0+.07*int(e.get("motor",0)));f.griff=float(g[2])*(1.0+.08*int(e.get("reifen",0)));f.bremse_f=1.0+.25*int(e.get("bremse",0));f.robust=fest
	f.karosse.set_instance_shader_parameter("lack",farbe(e));f.karosse.set_instance_shader_parameter("schmutz",.03)
func kaufe(art:String)->bool:
	var s:=Spiel.spieler;var p:=Folgen.preis(PREISE[art]);if s.geld<p:return false
	s.geld-=p;liste().append({"art":art,"farbe":LACK[randi()%LACK.size()][1],"motor":0,"bremse":0,"reifen":0,"panzer":0,"hin":false});Spiel.speichern(false);return true
func verkaufe(i:int)->int:
	var e:Dictionary=liste()[i];var p:=int(PREISE[e.art]*.5);for t in UMBAU:for k in int(e.get(t,0)):p+=int(int(UMBAU[t].preis)*(1+k)*.4)
	weg(i);liste().remove_at(i);var neu:Dictionary[int,Fahrzeug]={};for k in wagen:neu[k-1 if k>i else k]=wagen[k]
	wagen=neu;for k in wagen:wagen[k].set_meta("mein",k)
	Spiel.spieler.geld+=p;Spiel.speichern(false);return p
func umbauen(i:int,teil:String)->bool:
	var e:Dictionary=liste()[i];var p:=kosten(e,teil);if int(e.get(teil,0))>=3 or Spiel.spieler.geld<p:return false
	Spiel.spieler.geld-=p;e[teil]=int(e.get(teil,0))+1;_nach(i);return true
func lackiere(i:int,h:String)->void:liste()[i]["farbe"]=h;_nach(i)
func _nach(i:int)->void:
	if wagen.has(i) and is_instance_valid(wagen[i]):ruesten(wagen[i],liste()[i])
	if is_instance_valid(schau) and int(schau.get_meta("mein",-1))==i:ruesten(schau,liste()[i])
func weg(i:int)->void:
	if wagen.has(i) and is_instance_valid(wagen[i]):
		var f:=wagen[i];if f.fahrer is Spieler:(f.fahrer as Spieler).aussteigen(true)
		Spiel.verkehr.autos.erase(f);f.queue_free()
	wagen.erase(i)
func _stelle(i:int,o:Vector3,dreh:float)->Fahrzeug:
	weg(i);var e:Dictionary=liste()[i];var f:=Fahrzeug.neu(e.art,0);Spiel.verkehr.add_child(f);f.global_transform=Transform3D(Basis(Vector3.UP,dreh),boden(o)+Vector3.UP*.25);f.reset_physics_interpolation();f.set_meta("mein",i);f.set_meta("fest",true);ruesten(f,e);Spiel.verkehr.autos.append(f);wagen[i]=f;e["hin"]=false;return f
## Am Hof uebernehmen
func hole(i:int)->Fahrzeug:schau_weg();_platz_machen(HOF);return _stelle(i,HOF,PI*.5)
## Anruf: Der Wagen steht an der naechsten Strasse, moeglichst ausser Sicht
func rufe(i:int)->bool:
	var s:=Spiel.spieler;var n:=Spiel.netz;var best:=[];var bw:=1e9
	for k in n.spuren.size():
		var q:PackedVector3Array=n.spuren[k].p;var l:=Netz.l3(q);var t:=8.0
		while t<l-8.0:
			var o:=Verkehr.punkt(q,t);var d:=o.distance_to(s.global_position);if d>9.0 and d<75.0:
				var w:=absf(d-24.0)+(18.0 if Spiel.verkehr._sichtbar(o,60.0) and d<16.0 else 0.0);if w<bw:bw=w;best=[o,(Verkehr.punkt(q,t+1.0)-o).normalized()]
			t+=6.0
	if best.is_empty():return false
	var ri:Vector3=best[1];var re:=ri.cross(Vector3.UP);var o2:Vector3=best[0]+re*1.1;_platz_machen(o2);_stelle(i,o2,atan2(-ri.x,-ri.z));return true
func _platz_machen(o:Vector3)->void:
	for a in Spiel.verkehr.autos.duplicate():
		if is_instance_valid(a) and not a.has_meta("auftrag") and a.fahrer==null and a.global_position.distance_to(boden(o))<5.2:Spiel.verkehr.autos.erase(a);a.queue_free()
# ---- Vorschau in der Werkstatt ------------------------------------------------
func schau_auf(e:Dictionary,i:=-1)->void:
	schau_weg();if wagen.has(i) and is_instance_valid(wagen[i]) and wagen[i].global_position.distance_to(boden(HOF))<6.0:weg(i)
	_platz_machen(HOF);schau=Fahrzeug.neu(e.art,0);Spiel.verkehr.add_child(schau);schau.global_transform=Transform3D(Basis(Vector3.UP,PI*.5),boden(HOF)+Vector3.UP*.08);schau.starr();schau.reset_physics_interpolation();schau.set_meta("mein",i);ruesten(schau,e)
func schau_weg()->void:
	if is_instance_valid(schau):schau.queue_free()
	schau=null
func _process(_dt:float)->void:
	for i in wagen.keys():
		var f:=wagen[i];if not is_instance_valid(f):wagen.erase(i);continue
		if f.leben<=0.0 and i<liste().size() and not liste()[i].get("hin",false):liste()[i]["hin"]=true;Spiel.hud.hinweis("Dein %s ist Schrott. Die Werkstatt schleppt ihn ab."%NAMEN[f.art],4.0)
func marken()->Array:
	var o:=[];if Spiel.auftraege.aktiv or int(Spiel.stand.auftrag)<1:return o
	o.append({"ort":boden(ORT),"farbe":Color(.75,.85,.95),"text":"Werkstatt Möwe","nur_karte":true,"klein":true,"hoch":2.0})
	for i in wagen:if is_instance_valid(wagen[i]) and wagen[i].fahrer==null and wagen[i].leben>0.0:o.append({"node":wagen[i],"farbe":Color(.75,.85,.95),"text":"Dein %s"%NAMEN[wagen[i].art],"klein":true,"hoch":2.0,"nah":5.0,"nur_karte":wagen[i].global_position.distance_to(Spiel.spieler.global_position)>120.0})
	return o
func leeren()->void:
	schau_weg();for i in wagen.keys():weg(i)
	wagen.clear()
