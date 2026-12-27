class_name Rucksack extends RefCounted
## Was die Spielfigur zum Verbrauchen bei sich traegt. Reine Regeln ohne Szene, damit sie sich einzeln pruefen lassen.
## Waffen und Munition gehoeren zu Mensch, weil auch Gegner sie benutzen.
const DINGE:={
	"kaffee":{"name":"Kaffee","heilt":45.0,"hoechst":5,"ton":"trinken","satz":"Heißer Kaffee: Das tut gut.","info":"Heilt knapp die Hälfte. Gibt es in der Kaffeerösterei Lönn."},
	"broetchen":{"name":"Fischbrötchen","heilt":40.0,"hoechst":3,"ton":"essen","satz":"Fischbrötchen: Zwiebeln sind auch Medizin.","info":"Heilt etwas weniger als die Hälfte. Gibt es im Fischladen."},
	"verband":{"name":"Verbandszeug","heilt":100.0,"hoechst":2,"ton":"nehmen","satz":"Verbandszeug: So gut wie neu.","info":"Heilt vollständig. Gibt es im Schiffsbedarf bei Herrn Quast."}}
const MEHR:=9   # "hoechst" gilt fuer Einkaeufe; Belohnungen duerfen darueber hinausgehen
var mehr:=0     # Talent "Tiefe Taschen"
var _zahl:Dictionary[String,int]={}
func zahl(id:String)->int:return _zahl.get(id,0)
func voll(id:String)->bool:return zahl(id)>=int(DINGE[id].hoechst)+mehr
## Falsch, wenn kein Platz mehr ist oder es das Ding nicht gibt
func nimm(id:String)->bool:
	if not DINGE.has(id) or voll(id):return false
	_zahl[id]=zahl(id)+1;return true
func verbrauche(id:String)->bool:
	if zahl(id)<=0:return false
	setze(id,zahl(id)-1);return true
func setze(id:String,n:int)->void:
	if not DINGE.has(id):return
	n=clampi(n,0,MEHR)
	if n>0:_zahl[id]=n
	else:_zahl.erase(id)
## Was der Schnellknopf nimmt: das Einfachste zuerst, Verbandszeug bleibt fuer den Notfall
func schnell()->String:
	for id:String in DINGE:if zahl(id)>0:return id
	return ""
func daten()->Dictionary:return _zahl.duplicate()
## Nach einem Fehlschlag: Verbrauchtes kommt zurueck, Gekauftes bleibt
func ergaenze(d:Dictionary)->void:
	for id:String in DINGE:setze(id,maxi(zahl(id),int(d.get(id,0))))
func lies(d:Variant)->void:
	_zahl.clear();if not d is Dictionary:return
	for id:String in DINGE:
		var n:Variant=d.get(id,0);if n is int or n is float:setze(id,int(n))
