class_name Requisit extends Node3D
## Gegenstaende, die Leute tragen oder benutzen: in der Hand, senkrecht haengend, zwischen beiden Haenden, Akkordeon, Leine und Schnur
enum A {LOT,MITTE,AKKORDEON,SEIL}
## Haltung: Bewegung im Stehen, Bewegung im Gehen, Gegenstand
const HALTUNG:={
	"schirm":["schirm_steh","schirm_geh","schirm"],"beutel":["warten","gehen2","beutel"],"tasche":["stehen2","gehen","tasche"],"koffer":["warten","gehen3","koffer"],"kiste":["tragen_steh","tragen","kiste"],
	"kaffee":["trinken_steh","schlendern","becher"],"handy":["tippen","schlendern","handy"],"telefon":["telefon","gehen3","handy"],"zeitung":["lesen","gehen2","zeitung"],"film":["filmen","gehen2","film"],"foto":["foto","schlendern","kamera"]}
static var _netze:={}
var art:=A.LOT;var fig:Figur;var h1:Node3D;var h2:Node3D;var versatz:=Vector3.ZERO;var teile:Array=[];var anker:Node3D;var ziel:Node3D;var ziel_ort:=Vector3.INF;var ziel_versatz:=Vector3.ZERO
static func mesh(n:String,weit:=45.0)->MeshInstance3D:
	if not _netze.has(n):_netze[n]=load("res://stadt/vorlagen/%s.res"%n)
	var m:=MeshInstance3D.new();m.mesh=_netze[n];m.visibility_range_end=weit*1.5;m.visibility_range_end_margin=12.0;m.visibility_range_fade_mode=GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF;m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON;return m
static func _an(f:Figur,k:Node3D)->Node3D:
	k.add_to_group("requisit");if not f.has_meta("req"):f.set_meta("req",[])
	(f.get_meta("req") as Array).append(k);return k
static func in_hand(f:Figur,seite:String,n:String,t:=Transform3D(),weit:=45.0)->Node3D:
	var m:=mesh(n,weit);f.hand(seite).add_child(m);m.transform=t;return _an(f,m)
static func _neu(f:Figur,art_:A,n:String,weit:float,b:=Basis())->Requisit:
	var r:=Requisit.new();r.art=art_;r.fig=f;r.physics_interpolation_mode=Node.PHYSICS_INTERPOLATION_MODE_OFF;f.add_child(r);r.h1=f.hand("R");r.h2=f.hand("L")
	if n!="":var m:=mesh(n,weit);m.basis=b;r.add_child(m);r.teile.append(m)
	_an(f,r);return r
## Gegenstand geben. nr waehlt Farbe oder Sorte
static func gib(f:Figur,was:String,nr:=0)->Node3D:
	var quer:=Basis(Vector3.UP,PI*.5);var flach:=Basis(Vector3(0,0,1),Vector3(0,1,0),Vector3(-1,0,0))
	match was:
		"schirm":return in_hand(f,"R","regenschirm%d"%(nr%5),Transform3D(Basis(),Vector3(0,.02,0)),90.0)
		"handy":return in_hand(f,"R","handy",Transform3D(flach,Vector3(-.018,.03,-.01)),22.0)
		"becher","krug":return in_hand(f,"R",was,Transform3D(Basis(),Vector3(-.03,0,.0)),26.0)
		"besen","angel":return in_hand(f,"R",was,Transform3D(),70.0)
		"pinsel":return in_hand(f,"R","leine_hund",Transform3D(Basis.from_scale(Vector3(1,1,.24)),Vector3(-.01,.02,.0)),18.0)
		"beutel","tasche":
			var r:=_neu(f,A.LOT,"beutel%d"%([0,2,3][nr%3] if was=="beutel" else 1),45.0,quer);if was=="tasche" or nr%2==0:r.h1=f.hand("L")
			return r
		"koffer":return _neu(f,A.LOT,"koffer",50.0,quer)
		"kiste":var r:=_neu(f,A.MITTE,"tragekiste%d"%(nr%4),50.0);r.versatz=Vector3(0,.07,-.02);return r
		"zeitung":var r:=_neu(f,A.MITTE,"zeitung",40.0);r.versatz=Vector3(0,.06,-.03);return r
		"kamera":var r:=_neu(f,A.MITTE,"fotoapparat",25.0);r.versatz=Vector3(0,.03,-.02);return r
		"film":return _neu(f,A.MITTE,"handy",25.0,Basis(Vector3.BACK,PI*.5))
		"gitarre":var m:=mesh("gitarre",50.0);f.add_child(m);m.transform=Transform3D(Basis(Vector3.BACK,PI-.38),Vector3(.12,1.0,-.185));return _an(f,m)
		"akkordeon":
			var r:=_neu(f,A.AKKORDEON,"",50.0)
			for n in ["akkordeon_r","akkordeon_balg","akkordeon_l"]:var m:=mesh(n,50.0);r.add_child(m);r.teile.append(m)
			return r
	push_warning("Gegenstand fehlt: "+was);return null
static func weg(f:Figur)->void:
	if f==null or not f.has_meta("req"):return
	for k in f.get_meta("req"):if is_instance_valid(k):k.queue_free()
	f.remove_meta("req")
## Leine oder Schnur von einer Hand zu einem Knoten oder einem festen Ort
static func seil(f:Figur,seite:String,n:String,ziel_:Node3D,ort:=Vector3.INF,versatz_:=Vector3.ZERO,am_griff:=Vector3.ZERO)->Requisit:
	var r:=_neu(f,A.SEIL,n,60.0);r.h1=f.hand(seite);r.ziel=ziel_;r.ziel_ort=ort;r.ziel_versatz=versatz_;r.versatz=am_griff;r.top_level=true;return r
func _lokal(k:Node3D,o:=Vector3.ZERO)->Vector3:
	# Ort der Hand im Raum der Figur, ohne Umweg ueber die Welt (die Figur selbst wird vom Spiel zwischengerechnet)
	var a:=k.get_parent() as Node3D;return fig.sk.transform*(a.transform*(k.transform*o))
func _process(_dt:float)->void:
	if fig.fern>60.0:return
	match art:
		A.LOT:position=_lokal(h1)+versatz
		A.MITTE:position=(_lokal(h1)+_lokal(h2))*.5+versatz
		A.AKKORDEON:
			var r:=_lokal(h1)+Vector3(-.145,.0,.035);var l:=_lokal(h2)+Vector3(.055,.0,.02);l.z=lerpf(l.z,r.z,.5);var d:=r-l;var b:=Basis(Vector3.UP,-atan2(d.z,d.x)*0.0+atan2(-d.z,d.x))*Basis(Vector3.BACK,atan2(d.y,Vector2(d.x,d.z).length()))
			teile[0].position=r;teile[2].transform=Transform3D(b,l);teile[1].transform=Transform3D(b*Basis.from_scale(Vector3(d.length(),1,1)),l)
		A.SEIL:
			var von:=fig.get_global_transform_interpolated()*_lokal(h1,versatz);var nach:=ziel_ort
			if is_instance_valid(ziel):nach=ziel.get_global_transform_interpolated()*ziel_versatz
			elif not nach.is_finite():queue_free();return   # ein geloeschter Hund ist fuer Godot gleich null
			var d:=nach-von;var l:=d.length();if l<.02:return
			global_transform=Transform3D(Basis.looking_at(d/l,Vector3.UP if absf(d.y)<l*.98 else Vector3.RIGHT)*Basis.from_scale(Vector3(1,1,l)),von)
