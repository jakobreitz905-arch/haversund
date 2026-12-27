class_name Passant extends CharacterBody3D
## Menschen in der Stadt: Passanten, Bewohner mit Tagesablauf, Personal und Figuren der Geschichte
enum T {WEG,STEHT,FLIEHT,KO,ROLLE}
signal angekommen
var fig:Figur;var t:=T.STEHT
var pfad:PackedVector3Array=[];var pi:=0;var tempo:=1.3;var quer:=0.0;var geh_art:="gehen2";var ruhe:="stehen1"
var knoten:=-1;var letzter:=-1;var kante_quer:=false
var leben:=40.0;var ko:=false;var rolle:="passant";var geduckt:=0.0
var v:=0.0;var _hx:=Vector3.ZERO;var _warte:=0.0;var _t:=0.0;var _n:=0;var _flucht:=0.0;var _ausweich:=0.0;var _gruss:=0.0;var fern:=20.0;var _y:=0.0
var fest_y:=-999.0              # feste Hoehe in Raeumen
var name_anzeige:="";var zeilen:Array=[];var bewohner:Dictionary={};var ansprechbar:=true;var unverletzlich:=false;var vogelfrei:=false
var ziel_blick:=0.0;var dreht:=false;var physik:=false;var folgt:Node3D=null
var halt:="";var tuer:=-1;var begleiter:Passant=null;var partner:Passant=null;var hund:Tier=null
static func neu(modell:String)->Passant:return _bau(Passant.new(),modell)
static func _bau(p:Passant,modell:String)->Passant:
	p.name="P_"+modell;p.fig=Figur.neu(modell);p.add_child(p.fig);p.collision_layer=2;p.collision_mask=0
	var k:=CapsuleShape3D.new();k.radius=.25;k.height=1.74;var c:=CollisionShape3D.new();c.shape=k;c.position.y=.87;p.add_child(c);p.add_to_group("leute");p.tree_entered.connect(Uebergang.neu.bind(p),CONNECT_ONE_SHOT|CONNECT_DEFERRED)
	p._n=randi()%8;p.quer=randf_range(-.55,.55);p.tempo=randf_range(1.05,1.5);p.geh_art=["gehen2","gehen","gehen3","gehen2","schlendern"][randi()%5];p.ruhe=["stehen1","stehen2","stehen3"][randi()%3]
	if p.geh_art=="schlendern":p.tempo*=.75
	return p
## Gegenstand in die Hand geben, Steh- und Gehbewegung passen sich an
func halte(n:String,nr:=-1)->void:
	lass();halt=n;var h:Array=Requisit.HALTUNG[n];ruhe=h[0];geh_art=h[1];Requisit.gib(fig,h[2],nr if nr>=0 else randi()%5)
func lass()->void:
	if halt=="":return
	halt="";Requisit.weg(fig);ruhe=["stehen1","stehen2","stehen3"][randi()%3];geh_art=["gehen2","gehen","gehen3"][randi()%3]
func erscheine(dauer:=.7)->void:fig.deckung(0.0);create_tween().tween_method(fig.deckung,0.0,1.0,dauer)
## Verschwindet hinter einer Tuer
func verschwinde(dauer:=.6)->void:
	if has_meta("weg"):return
	set_meta("weg",true);ansprechbar=false;collision_layer=0;Requisit.weg(fig);var w:=create_tween();w.tween_method(fig.deckung,1.0,0.0,dauer);w.tween_callback(_fort)
## Steigt in ein Fahrzeug: unsichtbar und nicht im Weg, bleibt aber bestehen
func verschwinde_kurz()->void:visible=false;collision_layer=0;t=T.STEHT;pfad=[];v=0.0
func zeige_wieder()->void:visible=true;collision_layer=2
func _fort()->void:
	Spiel.leute.leute.erase(self);if hund and is_instance_valid(hund):hund.queue_free()
	queue_free()
func setze(ort:Vector3,blick:=0.0)->void:global_position=ort;rotation.y=blick;ziel_blick=blick;_y=ort.y;_hx=ort;reset_physics_interpolation()
func steh(anim:String,blend:=.35,versatz:=-1.0)->void:t=T.STEHT;v=0.0;pfad=[];fig.spiele(anim,blend,1.0,versatz)
func geh(p:PackedVector3Array,vv:=-1.0,art:="")->void:
	pfad=p;pi=0;t=T.WEG if t!=T.ROLLE else T.ROLLE
	if vv>0.0:tempo=vv
	if art!="":geh_art=art
	while pi<pfad.size()-1 and Vector2(pfad[pi].x-global_position.x,pfad[pi].z-global_position.z).length()<.4:pi+=1
func schau(p:Vector3)->void:var d:=p-global_position;if Vector2(d.x,d.z).length()>.05:ziel_blick=atan2(-d.x,-d.z);dreht=true
func brust()->Vector3:return global_position+Vector3.UP*1.25
func kopf()->Vector3:return global_position+Vector3.UP*1.62
func _boden(x:float,z:float)->float:return fest_y if fest_y>-900.0 else Welt.aktuell.boden_y(x,z)
var _dt2:=0.0;var _fuesse:=false
func _fuss_takt()->void:
	var k:=fig.koerper;k.tempo=v;k.fuss_menge=1.0;k.fuss_halt=clampf((3.4-v)/1.2,0.0,1.0);if k.fuss_l_ort==Vector3.INF:return
	k.fuss_l=clampf(_boden(k.fuss_l_ort.x,k.fuss_l_ort.z)-global_position.y,-.2,.2);k.fuss_r=clampf(_boden(k.fuss_r_ort.x,k.fuss_r_ort.z)-global_position.y,-.2,.2)
func _physics_process(dt:float)->void:
	if fern>85.0 and t==T.WEG and (_n&1)==0:_n+=1;_dt2=dt;return
	dt+=_dt2;_dt2=0.0;_n+=1;_t+=dt;_gruss=maxf(0.0,_gruss-dt)
	if _n%10==0:
		var c:=get_viewport().get_camera_3d();if c:fern=c.global_position.distance_to(global_position);fig.fern=fern
	if ko:return
	if _fuesse and _weich_t<=0.0:_fuss_takt()
	if _weich_t>0.0:
		_weich_t-=dt;var u:=clampf(1.0-_weich_t/_weich_d,0.0,1.0);global_position=_weich_von.lerp(_weich_nach,u*u*(3.0-2.0*u));_y=global_position.y
		if _hecht:return   # der Sprung geht vor: keine Gehanimation, keine Drehung
	_hecht=false
	if dreht:rotation.y=lerp_angle(rotation.y,ziel_blick,1.0-exp(-dt*6.0));if absf(angle_difference(rotation.y,ziel_blick))<.03:dreht=false
	if t==T.STEHT:return
	if t==T.FLIEHT:
		_flucht-=dt
		if _flucht<=0.0:
			t=T.WEG;if pfad.is_empty():Spiel.leute.neuer_weg(self)
		elif pfad.is_empty() or pi>=pfad.size():Spiel.leute.fluchtweg(self,_vor);t=T.FLIEHT
	if pfad.is_empty() or pi>=pfad.size():
		if v>0.0:
			v=0.0;pfad=[];fig.spiele(ruhe,.3);angekommen.emit()
			if t==T.WEG:Spiel.leute.am_ziel(self)
		return
	if _warte>0.0:_warte-=dt;v=move_toward(v,0.0,dt*5.0);_anim();return
	# seitlich versetzt gehen, Hindernissen ausweichen
	var z:=pfad[pi];var p:=global_position;var ri:=Vector3(z.x-p.x,0,z.z-p.z)
	var q:=quer+_ausweich
	if absf(q)>.01 and pi<pfad.size()-1 and t!=T.ROLLE:
		var s:=pfad[pi]-pfad[maxi(pi-1,0)];if s.length()<.1:s=ri
	elif t==T.ROLLE:q=0.0
	if absf(q)>.01:
		var s2:=(pfad[pi]-pfad[maxi(pi-1,0)]) if pi>0 else ri;s2.y=0
		if s2.length()>.1:var r:=s2.normalized().cross(Vector3.UP);z+=r*q;ri=Vector3(z.x-p.x,0,z.z-p.z)
	var l:=ri.length();if l<(.45 if pi<pfad.size()-1 else .12) or (pi<pfad.size()-1 and l<1.4 and ri.dot(Vector3(-sin(rotation.y),0,-cos(rotation.y)))<0.0):pi+=1;return
	var soll:=tempo*(2.6 if t==T.FLIEHT else 1.0)
	if _n%6==0 and t!=T.ROLLE:_umsehen(ri/l)
	if partner!=null:
		if is_instance_valid(partner) and not partner.ko:soll*=clampf(1.0+(partner.global_position-p).dot(ri/l)*.7,.4,1.6)
		else:partner=null
	if _halt>0.0:_halt-=dt;soll=0.0
	v=move_toward(v,soll,dt*4.5);var f:=ri/l;ziel_blick=atan2(-f.x,-f.z);rotation.y=lerp_angle(rotation.y,ziel_blick,1.0-exp(-dt*7.0));var np:=p+f*minf(v*dt,l)
	if _n%2==0 or fern<25.0:_y=_boden(np.x,np.z)
	np.y=lerpf(p.y,_y,1.0-exp(-dt*14.0));global_position=np;_anim()
var _halt:=0.0
var _sw:=0.0
func _anim()->void:
	if fern<11.0 and v>.4:
		_sw+=v*(1.0/60.0);if _sw>(.74 if v<2.0 else 1.1):_sw=0.0;Ton.schritt(global_position,Welt.aktuell.bodenart(global_position.x,global_position.z),fest_y>-900.0,.16 if v<2.0 else .3)
	if v<.12:fig.spiele(ruhe,.3)
	elif t==T.FLIEHT or v>1.95:fig.geht(v,"sprint" if v>4.4 else ("laufen" if v>2.7 else "joggen"),.25)
	else:fig.geht(v,geh_art,.3)
func _umsehen(f:Vector3)->void:
	_ausweich=move_toward(_ausweich,0.0,.05);var sp:=Spiel.spieler
	if fern<40.0:
		for o in Spiel.leute.nahe(global_position,2.2):
			if not is_instance_valid(o) or o==self or o.ko or o==partner or o==begleiter:continue
			var d:Vector3=o.global_position-global_position;d.y=0;var l:=d.length()
			if l>2.2 or l<.01:continue
			var vor:=d.dot(f)
			if vor>.1:
				var s:=d.dot(f.cross(Vector3.UP));_ausweich=clampf(_ausweich-signf(s if absf(s)>.05 else .1)*.22,-1.0,1.0)
				if l<.75 and vor>.4 and get_instance_id()>o.get_instance_id():_halt=.4
		if sp and sp.z!=Spieler.Z.AUTO:
			var d:Vector3=sp.global_position-global_position;d.y=0;var l:=d.length()
			if l<2.0:
				if d.dot(f)>.1:_ausweich=clampf(_ausweich-signf(d.dot(f.cross(Vector3.UP)))*.4,-1.2,1.2)
				if l<.62:
					_halt=.25
					if _gruss<=0.0 and sp.velocity.length()>2.0:_gruss=9.0;Spiel.ruf(self,["He, pass doch auf!","Vorsicht!","Na hör mal!","Augen auf!"][randi()%4])
	if kante_quer and Spiel.verkehr and Spiel.verkehr.auto_kommt(global_position,f):_halt=.5
	# Autos im Weg: um stehende herumgehen, vor fahrenden warten
	if fern<60.0 and Spiel.verkehr:
		for a in Spiel.verkehr.autos:
			if not is_instance_valid(a) or absf(a.global_position.x-global_position.x)+absf(a.global_position.z-global_position.z)>9.0:continue
			var l:Vector3=a.global_transform.affine_inverse()*(global_position+f*1.1);var W:=float(a.d.W)+.38;var L:=float(a.d.L)*.5+.38
			if absf(l.x)>W or absf(l.z)>L or absf(l.y)>1.6:continue
			if a._alt_v.length()>1.2:_halt=.6;break
			var re:=f.cross(Vector3.UP);var s:=(a.global_position-global_position).dot(re);_ausweich=clampf(_ausweich-signf(s if absf(s)>.05 else .1)*.5,-2.4,2.4);break
	# In der Naehe stehen auch die Fuesse der Leute richtig: Bordstein, Stufe, Hang
	if fern<13.0 and fest_y<-900.0 and not String(ruhe).begins_with("sitz") and not String(ruhe).begins_with("tisch") and ruhe!="hocken":_fuesse=true
	else:_fuesse=false;fig.koerper.fuss_menge=0.0;fig.koerper.fuss_halt=0.0
	# Blick zum Spieler, wenn er nah vorbeigeht
	if fern<9.0 and sp and sp.global_position.distance_to(global_position)<4.5:fig.koerper.blick_ziel=sp.kopf()
	else:fig.koerper.blick_ziel=Vector3.INF
## Einem anrollenden Auto aus dem Weg gehen: zur naeheren Seite, bis die Bahn frei ist
func weiche(f:Fahrzeug,vor:Vector3)->void:
	if ko or _weich_t>0.0:return
	var d:=global_position-f.global_position;d.y=0;var re:=vor.cross(Vector3.UP).normalized();var s:=signf(d.dot(re)) if absf(d.dot(re))>.02 else 1.0;var weit:=float(f.d.W)+.62-absf(d.dot(re))
	if weit<=0.0:return
	_weich_d=.55;_weich_t=.55;f.add_collision_exception_with(self);get_tree().create_timer(1.6,false).timeout.connect(func():if is_instance_valid(f) and is_instance_valid(self):f.remove_collision_exception_with(self))
	_weich_von=global_position;_weich_nach=global_position+re*s*weit;_weich_nach.y=_boden(_weich_nach.x,_weich_nach.z);schau(f.global_position)
	if _gruss<=0.0:_gruss=7.0;Spiel.ruf(self,["Ist ja gut, ich geh ja schon!","He, ich stehe hier!","Langsam! Ich habe Füße.","Moment, Moment!","Fahr doch nicht so dicht auf!"][randi()%5])
## Hechtsprung vor einem schnellen Auto. Manche erstarren vor Schreck
var _weich_d:=.55;var _hecht:=false;var _starr_t:=-9.0
func springe(f:Fahrzeug,vor:Vector3,zeit_:float)->void:
	if ko or _weich_t>0.0 or t==T.ROLLE or unverletzlich or _t-_starr_t<1.6 or rolle=="personal" or rolle=="gast" or fest_y>-900.0:return
	if not get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(f.global_position+Vector3.UP*1.0,global_position+Vector3.UP*1.0,1)).is_empty():return   # hinter einer Wand
	_aufbrechen()
	if randf()<.12:_starr_t=_t;fig.koerper.stoss(-vor,.5,.4);Ton.stimme(self,"schreck");return
	var o:=global_position-f.global_position;o.y=0;var re:=vor.cross(Vector3.UP).normalized();var q:=o.dot(re);var s:=signf(q) if absf(q)>.05 else (1.0 if randf()<.5 else -1.0);var r:=get_world_3d().direct_space_state
	for i in 2:   # nicht gegen eine Hauswand springen
		var weit:=float(f.d.W)+1.35-q*s;var z:=global_position+re*s*weit
		if r.intersect_ray(PhysicsRayQueryParameters3D.create(global_position+Vector3.UP*.8,z+Vector3.UP*.8+re*s*.3,1)).is_empty():
			_hecht=true;_weich_d=clampf(zeit_*.8,.38,.62);_weich_t=_weich_d;_weich_von=global_position;_weich_nach=z;_weich_nach.y=_boden(z.x,z.z);rotation.y=atan2(-re.x*s,-re.z*s);ziel_blick=rotation.y;fig.spiele("rolle",.07,1.0/_weich_d);break
		s=-s
	if _weich_t<=0.0:return
	Ton.stimme(self,"schreck");get_tree().create_timer(_weich_d+.25,false).timeout.connect(_nach_sprung)
func _nach_sprung()->void:
	if ko or not is_inside_tree():return
	fig.spiele(ruhe,.3)
	if _gruss<=0.0:_gruss=8.0;Spiel.ruf(self,["Bist du WAHNSINNIG?!","Das war ein Zebrastreifen! Fast!","Meine gute Hose!","Ich hab dein Kennzeichen!","Führerschein im Lotto gewonnen, was?","Das zahlt die Kasse nicht!"][randi()%6])
	if t==T.WEG and randf()<.5:schreck_.call_deferred()
func schreck_()->void:
	if not ko:fliehe(Spiel.spieler.global_position if Spiel.spieler else global_position+Vector3.FORWARD)
## Kurz zur Seite treten (Fahrrad)
func platz(d:Vector3)->void:
	if ko or _weich_t>0.0 or t==T.ROLLE or unverletzlich:return
	_weich_d=.55;_weich_t=.55;_weich_von=global_position;_weich_nach=global_position+d;_weich_nach.y=_boden(_weich_nach.x,_weich_nach.z)
	if _gruss<=0.0 and randf()<.4:_gruss=8.0;Spiel.ruf(self,["Huch! Ein Rad!","Bahn frei, ja ja!","Klingeln hilft nicht gegen Rheuma!","Auf dem Gehweg? Na, meinetwegen."][randi()%4])
var _weich_t:=0.0;var _weich_von:=Vector3.ZERO;var _weich_nach:=Vector3.ZERO
var _gafft:=false
func kann_gaffen()->bool:return not ko and not _gafft and t==T.WEG and rolle=="passant" and _warte<=0.0 and partner==null and begleiter==null
func gaffe(ort:Vector3,ruft:bool)->void:
	_gafft=true;var alt:=ruhe;var dauer:=randf_range(6.0,10.0);var filmt:=halt=="" and randf()<.55
	if filmt:halte("film")
	else:ruhe=["nervoes","umsehen"][randi()%2]
	_warte=dauer;schau(ort);if ruft:Spiel.ruf(self,["Das kommt in den Boten!","Ich halt das mal fest.","Soll ich die Wache rufen? Nein? Gut.","Zehn Taler auf den Rucksack!","Nicht vor meiner Haustür!"][randi()%5] if randf()<.7 else "Oha.",2.8)
	await get_tree().create_timer(dauer,false).timeout
	_gafft=false
	if not filmt:ruhe=alt
	if ko or t==T.FLIEHT:return
	if filmt and halt=="film":lass()
var _vor:=Vector3.ZERO
func fliehe(vor:Vector3)->void:
	if ko or unverletzlich or t==T.ROLLE:return
	_aufbrechen();lass()
	if t!=T.FLIEHT and randf()<.4:Ton.stimme(self,"schreck")
	t=T.FLIEHT;_flucht=randf_range(7.0,12.0);_warte=0.0;_halt=0.0;_vor=vor;Spiel.leute.fluchtweg(self,vor);t=T.FLIEHT   # geh() stellt auf normales Gehen um
func schaden(m:float,durch:Node3D,art:="schlag",_ort:=Vector3.ZERO)->void:
	if ko or unverletzlich:return
	_aufbrechen();leben-=m;fig.blitz();var s:=durch is Spieler or (durch is Fahrzeug and (durch as Fahrzeug).fahrer is Spieler)
	if leben<=0.0:
		ko=true;t=T.KO;lass();collision_layer=0;fig.spiele("tod",.15);var weg:=global_position-durch.global_position if durch else Vector3.BACK;weg.y=0;weg=weg.normalized();var av:Vector3=(durch as Fahrzeug)._alt_v if durch is Fahrzeug else Vector3.ZERO;var pu:=Puppe.los(fig,av*.75+Vector3.UP*clampf(av.length()*.16,0.0,2.8) if av!=Vector3.ZERO else weg*(5.0 if art=="explosion" else .4)+Vector3.UP*(3.6 if art=="explosion" else 0.0),weg*50.0+Vector3.UP*8.0,_ort);fig.koerper.blick_ziel=Vector3.INF;Ton.stimme(self,"ko");Spiel.leute.liegt(self)
		if durch is Fahrzeug and not pu:var d:=(global_position-durch.global_position);d.y=0;var tw:=create_tween();tw.tween_property(self,"global_position",global_position+d.normalized()*clampf(m*.03,.4,2.4),.35).set_ease(Tween.EASE_OUT)
	else:
		fig.spiele("treffer1",.08);fig.koerper.stoss(global_position-durch.global_position if durch else Vector3.BACK,.7,.6);Ton.stimme(self,"schmerz");fliehe.call_deferred(durch.global_position if durch else global_position)
	if s and not vogelfrei:Spiel.vergehen("schuss" if art=="schuss" else "angriff",global_position)
func ausgeredet()->void:
	if t==T.STEHT and not ko:fig.spiele(ruhe,.4)
func weitergehen()->void:
	if not ko and t==T.STEHT:Spiel.leute.neuer_weg(self)
## Hinfallen ohne k. o.: kurz liegen, aufstehen, weglaufen
func stolpere(v0:Vector3)->void:
	if ko:return
	ko=true;t=T.KO;collision_layer=0;var pu:=Puppe.los(fig,v0+Vector3.UP*1.4,Vector3.ZERO,global_position);Ton.stimme(self,"schmerz")
	if not pu:fig.spiele("tod",.1)
	await get_tree().create_timer(randf_range(1.5,2.3),false).timeout
	if is_instance_valid(self) and is_inside_tree() and leben>0.0:
		aufwachen();await get_tree().create_timer(1.3,false).timeout
		if is_instance_valid(self) and is_inside_tree() and not ko and Spiel.spieler:fliehe(Spiel.spieler.global_position)
func aufwachen()->void:
	var pu:=Puppe.von(fig);if pu:_y=global_position.y;pu.aufstehen()
	ko=false;leben=40.0;collision_layer=2;steh("strecken",.8);get_tree().create_timer(3.0,false).timeout.connect(weitergehen)
func sage(text:String,dauer:=3.5)->void:Spiel.ruf(self,text,dauer)

## Wer auf einer Bank sitzt oder im Gespraech steht, wird bei Gefahr zum gewoehnlichen Passanten
func _aufbrechen()->void:
	if not rolle in ["platz","szene"]:return
	rolle="passant";ruhe=["stehen1","stehen2","stehen3"][randi()%3];knoten=-1
