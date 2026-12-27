class_name Faehigkeiten extends RefCounted
## Was Mika kann. Fuenf Faehigkeiten wachsen durch Tun, Talente kauft man mit Punkten. Reine Regeln ohne Szene; die Werte werden nie auf Grundwerte addiert,
## sondern immer aus Stufe und Talenten berechnet, damit nichts doppelt zaehlt.
const HOECHST:=10
const ART:={
	"ausdauer":{"name":"Ausdauer","info":"Wächst beim Rennen, Schwimmen und Radfahren. Du wirst schneller und erholst dich früher."},
	"kraft":{"name":"Kraft","info":"Wächst mit jedem Treffer im Nahkampf. Schläge und Tritte richten mehr aus."},
	"schuetze":{"name":"Schießen","info":"Wächst mit jedem Treffer. Du zielst ruhiger und lädst schneller nach."},
	"fahren":{"name":"Fahren","info":"Wächst bei schneller Fahrt. Jedes Auto liegt besser und zieht kräftiger."},
	"leise":{"name":"Schleichen","info":"Wächst, wenn du dich an Wachen vorbeischleichst. Sie bemerken dich später."}}
const TALENTE:={
	"zaeh":{"name":"Dickes Fell","info":"25 Leben mehr."},
	"baer":{"name":"Seebär","info":"Noch einmal 25 Leben mehr.","nach":"zaeh"},
	"koffein":{"name":"Koffein","info":"Kaffee und Fischbrötchen heilen die Hälfte mehr."},
	"taschen":{"name":"Tiefe Taschen","info":"Von allem im Rucksack passen drei Stück mehr hinein."},
	"haendler":{"name":"Feilschen","info":"Alles kostet 15 Prozent weniger."},
	"flink":{"name":"Schnelle Hände","info":"Nachladen dauert ein Drittel weniger."},
	"konter":{"name":"Konterboxer","info":"Konter treffen härter, und die Zeitlupe hält länger."},
	"netz":{"name":"Gute Freunde","info":"Die Stadtwache verliert deine Spur ein Viertel schneller."},
	"schrauber":{"name":"Schrauber","info":"Deine eigenen Autos halten deutlich mehr aus."}}
var xp:Dictionary[String,float]={};var talente:Array[String]=[]
## Erfahrung, die fuer Stufe n insgesamt noetig ist
static func schwelle(n:int)->float:return 36.0*n+13.0*n*n
func stufe(id:String)->int:
	var x:float=xp.get(id,0.0);var n:=0
	while n<HOECHST and x>=schwelle(n+1):n+=1
	return n
## 0..1 auf dem Weg zur naechsten Stufe
func anteil(id:String)->float:
	var n:=stufe(id);if n>=HOECHST:return 1.0
	return clampf((float(xp.get(id,0.0))-schwelle(n))/(schwelle(n+1)-schwelle(n)),0.0,1.0)
## Wahr, wenn dadurch eine neue Stufe erreicht ist
func gib(id:String,menge:float)->bool:
	if not ART.has(id) or menge<=0.0:return false
	var alt:=stufe(id);xp[id]=minf(float(xp.get(id,0.0))+menge,schwelle(HOECHST));return stufe(id)>alt
func summe()->int:
	var n:=0;for id in ART:n+=stufe(id)
	return n
## Ein Punkt je drei Stufen und einer je geschafftem Auftrag oder Kapitel
func punkte(geschafft:int)->int:return maxi(0,int(summe()/3.0)+geschafft-talente.size())
func hat(id:String)->bool:return id in talente
func kann_lernen(id:String,geschafft:int)->bool:
	if hat(id) or not TALENTE.has(id) or punkte(geschafft)<=0:return false
	return not TALENTE[id].has("nach") or hat(TALENTE[id].nach)
func lerne(id:String,geschafft:int)->bool:
	if not kann_lernen(id,geschafft):return false
	talente.append(id);return true
# ---- Wirkung -----------------------------------------------------------------
func leben_max()->float:return 100.0+(25.0 if hat("zaeh") else 0.0)+(25.0 if hat("baer") else 0.0)
func tempo()->float:return 1.0+.012*stufe("ausdauer")
func erholung()->float:return 1.0+.10*stufe("ausdauer")
func schlag()->float:return 1.0+.04*stufe("kraft")
func konter()->float:return 1.35 if hat("konter") else 1.0
func streuung()->float:return 1.0-.045*stufe("schuetze")
func ladezeit()->float:return (1.0-.025*stufe("schuetze"))*(.67 if hat("flink") else 1.0)
func griff()->float:return 1.0+.012*stufe("fahren")
func zug()->float:return 1.0+.012*stufe("fahren")
func auffaellig()->float:return 1.0-.045*stufe("leise")
func heilung()->float:return 1.5 if hat("koffein") else 1.0
func taschen()->int:return 3 if hat("taschen") else 0
func preis()->float:return .85 if hat("haendler") else 1.0
func frist()->float:return .75 if hat("netz") else 1.0
func daten()->Dictionary:return {"xp":xp.duplicate(),"talente":talente.duplicate()}
func lies(d:Variant)->void:
	xp.clear();talente.clear();if not d is Dictionary:return
	var x:Variant=(d as Dictionary).get("xp",{});if x is Dictionary:for id:String in ART:if x.get(id) is float or x.get(id) is int:xp[id]=clampf(float(x[id]),0.0,schwelle(HOECHST))
	var t:Variant=(d as Dictionary).get("talente",[]);if t is Array:for id in t:if TALENTE.has(String(id)) and not String(id) in talente:talente.append(String(id))
