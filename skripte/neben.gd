class_name Neben extends Node3D
## Nebenauftraege: Leute in der Stadt haben ein Anliegen. Hier stehen Liste, Auftraggeber, Karte und Fortschritt; die Ablaeufe stehen in nebenakte.gd
const FARBE:=Color(.45,.92,.62)
var figur:={};var alt:={};var punkte:={};var _t:=0.0;var akte:Nebenakte;var _ruf:={};var faenger:=Callable()
func _ready()->void:akte=Nebenakte.new();akte.n=self;akte.a=Spiel.auftraege
func stand(id:String)->int:return int((Spiel.stand.neben as Dictionary).get(id,0))   # 0 unbekannt, 1 bekannt, 2 erledigt
func setze_stand(id:String,w:int)->void:Spiel.stand.neben[id]=maxi(w,stand(id))
func offen(q:Dictionary)->bool:
	var st:=int(Spiel.stand.auftrag);if st<int(q.get("ab",1)) or st>int(q.get("bis_auftrag",99)):return false
	for x in q.get("nach",[]):if stand(x)<2:return false
	return stand(q.id)<2 or q.get("wieder",false)
func _zeit(q:Dictionary)->bool:var h:=Zeit.stunde;return (h>=float(q.von) and h<float(q.bis)) or h<float(q.bis)-24.0
func ort(q:Dictionary)->Vector3:return Vector3(q.ort[0],Spiel.fauna._hoehe(q.ort[0],q.ort[1]),q.ort[1])
func finde(id:String)->Dictionary:
	for q in Nebenakte.LISTE:if q.id==id:return q
	return {}
func _physics_process(dt:float)->void:
	if Spiel.spieler==null:return
	_t-=dt;if _t>0.0:return
	_t=.35;var p:=Spiel.spieler.global_position;var frei:=Spiel.laeuft and not Spiel.auftraege.aktiv and not Spiel.leute.aus and int(Spiel.stand.auftrag)>=1
	for q in Nebenakte.LISTE:
		var id:String=q.id;var o:=ort(q);var d:=o.distance_to(p);var a:Passant=figur.get(id) if figur.has(id) and is_instance_valid(figur[id]) else null
		var da:=frei and offen(q) and _zeit(q) and d<96.0
		if a==null:
			figur.erase(id)
			if not da:continue
			var v=alt.get(id)
			if v!=null and is_instance_valid(v):
				if v.global_position.distance_to(o)<9.0:Spiel.auftraege.rest.erase(v);Spiel.auftraege.dinge.erase(v);a=v
				elif v.global_position.distance_to(p)<55.0:continue
				else:Spiel.auftraege.rest.erase(v);Spiel.leute.leute.erase(v);Uebergang.entferne(v)
			elif d<70.0 and Spiel.leute._sichtbar(o) and Spiel.leute._fuell<=-1.5:continue
			if a==null:
				a=Passant.neu(q.modell);Spiel.leute.add_child(a);Spiel.leute.leute.append(a);if q.get("fest",false):a.fest_y=o.y
				a.setze(o,float(q.ort[2]));if q.has("halt"):a.halte(q.halt)
				if q.has("ding"):var m:=Requisit.mesh(q.ding[0],70.0);add_child(m);m.global_position=Vector3(o.x+q.ding[1],o.y,o.z+q.ding[2]);a.tree_exiting.connect(m.queue_free)
			a.rolle="rolle";a.name_anzeige=q.wer;a.unverletzlich=true;a.ansprechbar=false;a.t=Passant.T.STEHT;a.ruhe=q.get("anim","warten");a.steh(a.ruhe,.3,randf());alt[id]=a;figur[id]=a;punkte[id]=Spiel.punkt(a,"Ansprechen: "+q.wer,_ansprechen.bind(q),2.3,func():return Spiel.fahndung==0 and not Spiel.auftraege.aktiv,1.2);punkte[id]["blick"]=true
		elif not da and (d>112.0 or not frei or not Spiel.leute._sichtbar(a.global_position)):_ab(id,not Spiel.auftraege.aktiv);continue
		Spiel.leute.sperre(q.wer)
		if d<15.0 and stand(id)==0:setze_stand(id,1);Spiel.hud.hinweis("Neuer Nebenauftrag in der Nähe: %s"%q.wer,4.0)
		var z:float=_ruf.get(id,1.0)-.35;_ruf[id]=z
		if d<13.0 and d>2.6 and z<=0.0 and not Spiel.in_gespraech and Spiel.spieler.z!=Spieler.Z.AUTO:_ruf[id]=randf_range(9.0,14.0);var l:Array=q.ruf;a.schau(p);Spiel.ruf(a,l[randi()%l.size()],3.4)
func _ab(id:String,frei_:=true)->void:
	if punkte.has(id):Spiel.punkt_weg(punkte[id]);punkte.erase(id)
	var a=figur.get(id);figur.erase(id)
	if frei_ and a!=null and is_instance_valid(a):Spiel.leute.leute.erase(a);Uebergang.entferne(a);alt.erase(id)
func alle_weg()->void:for id in figur.keys():_ab(id)
func _ansprechen(q:Dictionary)->void:
	var a:Passant=figur.get(q.id);if a==null or Spiel.auftraege.aktiv:return
	setze_stand(q.id,1);if Spiel.ereignisse.akt!="":Spiel.ereignisse.ende(false)
	for id in figur.keys():_ab(id,false) if id==q.id else _ab(id)
	var f:=Spiel.auftraege;f.starte_neben(q,a)
## Zeichen fuer Minikarte, Karte und Bild
func marken()->Array:
	var o:=[];if Spiel.auftraege.aktiv or int(Spiel.stand.auftrag)<1:return o
	var p:=Spiel.spieler.global_position
	for q in Nebenakte.LISTE:
		if not offen(q) or (stand(q.id)==2 and not q.get("wieder",false)):continue
		var z:=ort(q);var d:=z.distance_to(p);var bekannt:=stand(q.id)>0
		if not bekannt and d>70.0:continue
		o.append({"ort":z,"farbe":FARBE if stand(q.id)<2 else Color(.62,.75,.68),"text":q.name if _zeit(q) else "%s (%s)"%[q.name,uhr(q)],"nur_karte":not (figur.has(q.id) and d<42.0 and stand(q.id)<2),"klein":true,"hoch":2.3,"nah":4.0})
	return o
static func uhr(q:Dictionary)->String:return "%d bis %d Uhr"%[int(q.von),int(q.bis)-(24 if q.bis>24 else 0)]
func zeitungstipp()->String:
	var l:=[];for q in Nebenakte.LISTE:if offen(q) and stand(q.id)==0:l.append(q)
	if l.is_empty():return ""
	var q:Dictionary=l[randi()%l.size()];setze_stand(q.id,1);return "%s sucht Hilfe. %s, %s."%[q.wer,q.wo,uhr(q)]
func uebersicht()->String:
	var t:="";var n:=0;var fertig:=0
	for q in Nebenakte.LISTE:if stand(q.id)==2:fertig+=1
	t="Erledigt: %d von %d      Ansehen: %d\n\n"%[fertig,Nebenakte.LISTE.size(),int(Spiel.stand.get("ansehen",0))]
	for q in Nebenakte.LISTE:
		if stand(q.id)==2:t+="%s: erledigt%s\n"%[q.name,", jederzeit wieder möglich" if q.get("wieder",false) else ""]
		elif stand(q.id)==1 and offen(q):t+="%s: %s, %s, %s\n"%[q.name,q.wer,q.wo,uhr(q)]
		else:n+=1
	if n>0:t+="\nNoch %d unbekannt. Grüne Punkte auf der Minikarte zeigen, wer etwas auf dem Herzen hat. Auch die Kleinanzeigen im Boten helfen."%n
	return t
