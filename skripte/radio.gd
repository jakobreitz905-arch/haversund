class_name Radio extends Node
## Autoradio mit vier Sendern, eigenen Stuecken und Ansagen als Untertitel. Umschalten im Auto mit dem Knopf fuer die Waffe.
const SENDER:=[
	["Kutterfunk","rad_folk",["Steife Brise in G","Der alte Lotse","Drei Knoten"],"Wiebke Harms",["Hier ist Kutterfunk. Der Fisch ist frisch, der Kaffee ist es nicht. Weiter mit Musik.","Wer ein graues Ruderboot vermisst: Es vermisst euch nicht. Es treibt Richtung Dänemark.","Das Wetter: Wind aus West, Regen aus Prinzip.","Gruß an Käpt'n Bohlen. Er hört immer noch schlecht, also lauter: GRUSS!","Heute Abend Labskaus im Anker. Morgen Reue im Anker."]],
	["Welle Haversund","rad_beat",["Kaimauer Twist","Nordsee, Baby","Rote Laternen"],"Jonny Brise",["Welle Haversund, die Welle, die auch bei Ebbe kommt! Ich bin Jonny Brise.","Stau auf der Salzstraße: Eine Kuh. Ja, eine einzige.","Euer Jonny hat gestern surfen gelernt. Und heute, wie man Neopren wieder auszieht.","Die nächste Platte widme ich der Hafenbahn. Auch sie kommt zu spät und macht trotzdem Lärm.","Hörerfrage des Tages: Darf man Möwen verklagen? Die Leitungen sind offen. Die Möwen auch."]],
	["Nachtstudio","rad_jazz",["Nebel um drei","Bernstein Blues","Unter der Laterne"],"Dr. Vera Sund",["Sie hören Nachtstudio. Auch tagsüber. Die Nacht ist eine Haltung.","Das eben war ein Bass. Er hat gelitten, und wir durften dabei sein.","Atmen Sie ein. Riechen Sie den Tang? Atmen Sie lieber wieder aus.","Jazz ist, wenn der Falsche den richtigen Ton zur falschen Zeit trifft. Also wie die Stadtverwaltung.","Ich lege jetzt etwas Langes auf. Ich möchte essen gehen."]],
	["Deck 7","rad_disko",["Leuchtfeuer Lady","Hafenlichter 2000","Containerherz"],"DJ Kalmar",["Deck 7! Hier dreht sich alles! Außer dem Leuchtturm! Noch!","DJ Kalmar an den Reglern. Alle acht Arme in der Luft.","Der nächste Titel hat hundertvierundzwanzig Schläge pro Minute. Mein Arzt sagt, ich auch.","Wer jetzt nicht wippt, sitzt in einem Kleinwagen von Rolvering.","Freitag Tanz in der Fischhalle! Bitte alte Schuhe anziehen."]]]
var sender:=1;var nr:=0;var _p:AudioStreamPlayer;var _r:=0.0;var _an:=false;var _ansage:=0.0
func _ready()->void:
	name="Radio";_p=AudioStreamPlayer.new();_p.bus="Musik";_p.volume_db=-60.0;_p.process_mode=Node.PROCESS_MODE_PAUSABLE;add_child(_p);sender=int(Spiel.stand.get("radio",1+randi()%4))
func an()->bool:return _an and sender>0
func weiter()->void:
	sender=(sender+1)%5;Spiel.stand["radio"]=sender;Ton.spiele("radiosuche",-10.0);_p.stop();nr=randi()%3;_ansage=2.5
	if sender==0:Spiel.hud.hinweis("Radio aus",1.6)
	else:_los(true)
func _los(mitten:bool)->void:
	var s:Array=SENDER[sender-1];if Ton.zahl(s[1])==0:return
	nr=nr%Ton.zahl(s[1]);var st:=Ton.strom_nr(s[1],nr);_p.stream=st;_p.play(randf()*st.get_length()*.7 if mitten else 0.0);Spiel.hud.hinweis("♪ %s: „%s“"%[s[0],s[2][nr%3]],3.2)
func _process(dt:float)->void:
	var s:=Spiel.spieler;var vor:=_an;_an=Spiel.laeuft and s!=null and s.z==Spieler.Z.AUTO and s.auto!=null and is_instance_valid(s.auto) and s.auto.leben>0.0
	if _an and not vor:sender=int(Spiel.stand.get("radio",sender));nr=randi()%3;_ansage=9.0 if randf()<.5 else 0.0
	var ruhe:bool=Ton.musik_jetzt!="" and not Ton.frei_an();var z:=-3.0 if an() and not ruhe else -60.0;_r=move_toward(_r,1.0 if z>-50.0 else 0.0,dt*(1.6 if z>-50.0 else 2.5));_p.volume_db=lerpf(-50.0,-3.0,sqrt(_r))
	if an() and not ruhe and not _p.playing:
		nr+=1;_los(_r<=.05);if _r>.5:_sage()
	elif _r<=0.0 and _p.playing:_p.stop()
	if _ansage>0.0 and an():
		_ansage-=dt;if _ansage<=0.0:_sage()
func _sage()->void:
	if Spiel.auftraege.aktiv or Spiel.in_gespraech or Spiel.fahndung>0 or randf()<.35:return
	var s:Array=SENDER[sender-1];var l:Array=s[4].duplicate();for m in Spiel.stand.get("meldungen",[]):l.append("Aus dem Haversunder Boten: „%s“. Das habe ich mir nicht ausgedacht."%str(m).capitalize())
	Spiel.hud.sage(s[3],l[randi()%l.size()],5.0)
