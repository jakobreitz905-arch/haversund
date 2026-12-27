extends RefCounted
# Prueft die Zerlegung in Silben: godot --headless --path . res://test/skript.tscn -- test/sprache.gd
var gut:=0;var schlecht:=0
func ok(ja:bool,was:String)->void:
	if ja:gut+=1
	else:schlecht+=1
	print("  ","ok     " if ja else "FEHLER ",was)
func v(t:String)->String:return " ".join(Sprache.silben(t).map(func(s:Dictionary)->String:return s.o+"-"+s.v))
func lauf(_n:Node)->void:
	ok(v("Hafen")=="h-a s-x","Hafen: "+v("Hafen"));ok(v("Leuchtturm")=="l-eu p-u","Leuchtturm: "+v("Leuchtturm"));ok(v("Moin.")=="m-o h-i" ,"Moin: "+v("Moin."));ok(v("Zwei Bier")=="l-ei p-i","Zwei Bier: "+v("Zwei Bier"))
	var f:=Sprache.silben("Hast du den Kompass?");var a:=Sprache.silben("Du hast den Kompass.");ok(f[-1].h>f[0].h and a[-1].h<a[0].h,"Frage steigt (%.2f), Aussage faellt (%.2f)"%[f[-1].h,a[-1].h])
	var t:="Um zwanzig vor drei ging der Leuchtturm aus. Leuchttürme gehen nicht einfach aus.";var l:=Sprache.silben(t);var d:=Sprache.dauer(l);ok(d>t.length()*.04 and d<t.length()*.072+2.8,"%d Silben in %.1f s, der Untertitel steht %.1f s"%[l.size(),d,t.length()*.072+2.8])
	var steigt:=true;for i in range(1,l.size()):steigt=steigt and l[i].t>l[i-1].t
	ok(steigt,"Silben kommen nacheinander");ok(Sprache.silben("… !").is_empty() and Sprache.dauer([])==0.0,"Text ohne Woerter bleibt stumm")
	var fehlt:=[];for g in ["m","f"]:
		for s in Sprache.silben("Äpfel, Öl, über Bäume 1874 Ypsilon jawohl! Ei? Aua Zoo Fisch Meer Lohn"):if not Ton.hat("si_%s_%s_%s"%[g,s.v,s.o]):fehlt.append(s)
	ok(fehlt.is_empty(),"Zu jeder Silbe gibt es einen Klang, fehlend: %s"%str(fehlt));print("ERGEBNIS: ",gut," gut, ",schlecht," schlecht")
