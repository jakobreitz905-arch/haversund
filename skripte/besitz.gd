class_name Besitz extends Node3D
## Geschaefte, die man kaufen, ausbauen und verteidigen kann. Sie bringen jeden Tag Taler. Ab und zu macht jemand Aerger: Wer nicht kommt, hat danach einen kaputten Laden.
## Stand: Spiel.stand.folgen.haus = {id:{"stufe":1..3,"kaputt":false}}
const FARBE:=Color(.98,.80,.42)
const LISTE:=[
	{"id":"fisch","name":"Fischladen in der Ankergasse","ort":[3.75,131.2,-1.57],"preis":220,"ertrag":18,"tafel":"tafel_t_fisch"},
	{"id":"bude","name":"Strandbude an der Promenade","ort":[-291.9,216.4,3.14],"preis":320,"ertrag":26,"tafel":"tafel_t_eis"},
	{"id":"anker","name":"Kneipe „Zum trockenen Anker“","ort":[21.4,173.3,3.14],"preis":650,"ertrag":55,"tafel":"tafel_t_anker"},
	{"id":"rad","name":"Radverleih am Markt","ort":[34.0,-70.0,0.0],"preis":420,"ertrag":36,"tafel":"tafel_t_rad"}]
var _t:=0.0;var _aerger_t:=420.0;var tafeln:Array[Node3D]=[];var trupp:Array[Gegner]=[];var alte:Array[Gegner]=[];var ueberfall:={};var _rest:=0.0
static func _d()->Dictionary:
	var f:=Folgen._d();if not f.get("haus") is Dictionary:f["haus"]={}
	return f.haus
static func meins(id:String)->bool:return _d().has(id)
static func ertrag(q:Dictionary)->int:
	if not meins(q.id):return 0
	var e:Dictionary=_d()[q.id];return 0 if bool(e.get("kaputt",false)) else roundi(int(q.ertrag)*(.5+.5*int(e.get("stufe",1))))
static func tageslohn()->int:
	var n:=0;for q in LISTE:n+=ertrag(q)
	return n
func ort(q:Dictionary)->Vector3:return Vector3(q.ort[0],Spiel.welt.boden_y(q.ort[0],q.ort[1]),q.ort[1])
func _ready()->void:
	for q in LISTE:
		var m:=Requisit.mesh(q.tafel,70.0);add_child(m);m.global_position=ort(q);m.rotation.y=float(q.ort[2]);tafeln.append(m)
		var p:=Spiel.punkt(m,"Zu verkaufen: "+String(q.name),_oeffnen.bind(q),2.0,func()->bool:return Spiel.fahndung==0 and not Spiel.auftraege.aktiv and int(Spiel.stand.auftrag)>=1 and ueberfall.is_empty(),.3);q_punkt[q.id]=p
var q_punkt:={}
func _oeffnen(q:Dictionary)->void:
	var s:=Spiel.spieler;var a:=Spiel.auftraege
	if not meins(q.id):
		var pr:=Folgen.preis(int(q.preis));var w:=await a.wahl("%s: %d Taler, bringt %d am Tag"%[q.name,pr,q.ertrag],["Kaufen (%d Taler)"%pr,"Lieber nicht"])
		if w!=0:return
		if s.geld<pr:Spiel.hud.hinweis("Dir fehlen %d Taler."%(pr-s.geld),3.0);Ton.spiele("scheitern",-8.0);return
		s.geld-=pr;_d()[q.id]={"stufe":1,"kaputt":false};Ton.spiele("kasse",-3.0);Spiel.hud.titel(q.name,"Gehört jetzt dir",4.0);Folgen.plus({"hafen":1});Spiel.meldung("NEUER NAME AN DER TÜR: %s VERKAUFT"%String(q.name).to_upper());Spiel.speichern(false);return
	var e:Dictionary=_d()[q.id];var st:=int(e.get("stufe",1))
	if e.get("kaputt",false):
		var r:=maxi(10,int(int(q.preis)*.15));var w:=await a.wahl("%s ist verwüstet"%q.name,["Herrichten (%d Taler)"%r,"Später"])
		if w!=0:return
		if s.geld<r:Spiel.hud.hinweis("Dir fehlen %d Taler."%(r-s.geld),3.0);return
		s.geld-=r;e["kaputt"]=false;Ton.spiele("kasse",-4.0);Spiel.hud.hinweis("Läuft wieder: %d Taler am Tag"%ertrag(q),3.5);return
	if st>=3:Spiel.hud.hinweis("%s läuft bestens: %d Taler am Tag"%[q.name,ertrag(q)],3.5);return
	var k:=int(int(q.preis)*.5*st);var w2:=await a.wahl("%s, Stufe %d: %d Taler am Tag"%[q.name,st,ertrag(q)],["Ausbauen (%d Taler)"%k,"So lassen"])
	if w2!=0:return
	if s.geld<k:Spiel.hud.hinweis("Dir fehlen %d Taler."%(k-s.geld),3.0);return
	s.geld-=k;e["stufe"]=st+1;Ton.spiele("kasse",-3.0);Spiel.hud.hinweis("Ausgebaut: jetzt %d Taler am Tag"%ertrag(q),4.0);Spiel.speichern(false)
func _physics_process(dt:float)->void:
	_t-=dt
	if _t<=0.0:
		_t=.5
		for q in LISTE:
			var p:Dictionary=q_punkt[q.id];p.text=("Zu verkaufen: " if not meins(q.id) else ("Herrichten: " if _d()[q.id].get("kaputt",false) else "Dein Laden: "))+String(q.name)
		_lage(.5)
func _lage(dt:float)->void:
	var s:=Spiel.spieler;if s==null or not Spiel.laeuft:return
	if ueberfall.is_empty():
		alte.append_array(trupp);trupp.clear()
		for i in range(alte.size()-1,-1,-1):
			var g:=alte[i];if not is_instance_valid(g):alte.remove_at(i)
			elif g.global_position.distance_to(s.global_position)>45.0:alte.remove_at(i);g.queue_free()
		if Spiel.auftraege.aktiv or Spiel.fahndung>0 or Spiel.in_gespraech or Einstellungen.has_meta("keine_ereignisse"):return
		_aerger_t-=dt
		if _aerger_t<=0.0:_aerger_t=randf_range(480.0,780.0);starte_aerger()
		return
	var q:Dictionary=ueberfall;var o:=ort(q);var da:=0;for g in trupp:if is_instance_valid(g) and not g.ko:da+=1
	if Spiel.auftraege.aktiv:ueberfall={};return
	if not trupp.is_empty() and da==0:
		ueberfall={};var n:=int(int(q.ertrag)*1.5);s.geld+=n;Ton.spiele("fund",-4.0);Spiel.hud.titel(q.name,"Verteidigt   +%d Taler"%n,3.5);Folgen.plus({"hafen":1});return
	var d:=o.distance_to(s.global_position)
	if trupp.is_empty() and d<75.0:
		for i in 2+mini(1,int(_d()[q.id].get("stufe",1))-1):
			var g:=Gegner.neu(["Male_Adult_09","Construction_Male_07","Delivery_Male_01"][i],"schlaeger",60.0);Spiel.welt.add_child(g);var w:=i*2.1+.6;var z:=o+Vector3(cos(w),0,sin(w))*1.9;z.y=Spiel.welt.boden_y(z.x,z.z)+.05;g.setze(z,atan2(-(o.x-z.x),-(o.z-z.z)));g.heim=Vector3.INF;trupp.append(g)
	_rest-=dt
	if _rest<=0.0 and d>14.0:
		_d()[q.id]["kaputt"]=true;ueberfall={};Spiel.hud.titel(q.name,"Verwüstet. Vor Ort kannst du ihn herrichten.",4.0);Ton.spiele("scheitern",-6.0);Spiel.speichern(false)
func starte_aerger()->bool:
	var l:=LISTE.filter(func(q:Dictionary)->bool:return ertrag(q)>0 and ort(q).distance_to(Spiel.spieler.global_position)<420.0)
	if l.is_empty() or Folgen.hat("ende_nord") and randf()<.6:return false
	alte.append_array(trupp);trupp.clear();ueberfall=l[randi()%l.size()];_rest=130.0;Ton.spiele("telefon" if Ton.hat("telefon") else "klingel",-9.0);Spiel.auftraege.rede([["Aushilfe",["Chef? Hier stehen Leute, die keine Kundschaft sind. Komm schnell!","Die wollen Schutzgeld! Ich habe gesagt, du kommst gleich. Du kommst doch gleich?","Einer hat die Kasse in der Hand und einer mich! Hilfe!"].pick_random()]]);return true
func marken()->Array:
	var o:=[];if Spiel.auftraege.aktiv or int(Spiel.stand.auftrag)<1:return o
	for q in LISTE:
		var z:=ort(q);var u:bool=not ueberfall.is_empty() and ueberfall.id==q.id
		if u:o.append({"ort":z,"farbe":Hud.ROT,"text":"Ärger: %s  %d s"%[q.name,maxi(0,int(_rest))],"hoch":2.3,"nah":4.0})
		elif meins(q.id) or z.distance_to(Spiel.spieler.global_position)<60.0:o.append({"ort":z,"farbe":FARBE,"text":q.name,"nur_karte":true,"klein":true,"hoch":2.0,"nah":4.0})
	return o
static func uebersicht()->String:
	var t:="";for q in LISTE:if meins(q.id):t+="%s: Stufe %d, %s\n"%[q.name,int(_d()[q.id].get("stufe",1)),"verwüstet" if _d()[q.id].get("kaputt",false) else "%d Taler am Tag"%ertrag(q)]
	return "BESITZ\n"+t+"\n" if t!="" else ""
func leeren()->void:
	ueberfall={};_aerger_t=420.0
	for g in trupp+alte:if is_instance_valid(g):g.queue_free()
	trupp.clear();alte.clear()
