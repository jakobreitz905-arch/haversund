class_name Grenze extends Node
## Haelt die Spielfigur in Haversund: Kurz vor dem Rand kommt ein Hinweis, dahinter dreht sie mit einer kurzen Blende um.
## Schwimmer holt Fischer Focke zurueck an Land.
const LAND:=507.0;const MEER:=470.0;const HINWEIS:=11.0;const INNEN:=474.0;const VORAUS:=.45
## Die drei Strassen aus der Stadt, verlaengert ins Umland (x, z)
const STRASSEN:=[[Vector2(222,-512),Vector2(268,-700)],[Vector2(-512,184),Vector2(-700,180)],[Vector2(512,178),Vector2(700,168)]]
const LAND_SPRUCH:=["Weiter draußen gibt es nur Gegend. Zurück.","Wald, Wald und noch mehr Wald. Nein danke.","Ich bin gerade erst zurückgekommen. Hiergeblieben.","Hinter dem Hügel kommt noch ein Hügel. Kenne ich schon."]
const MEER_SPRUCH:=["Fischer Focke: „Bis Dänemark sind's noch vierzig Meilen. Trockene dich ab.“","Fischer Focke: „Zweiter Fang heute. Der erste war ein Stiefel.“","Fischer Focke: „Mit der Strömung diskutiert man nicht.“"]
var _innen:=Vector3.INF;var _t:=0.0;var _hinweis_t:=0.0;var _dreht:=false;var _nr:=0
## Wie weit ein Punkt vor (negativ) oder hinter dem Rand liegt
static func drueber(p:Vector3)->float:return maxf(maxf(absf(p.x),-p.z)-LAND,p.z-MEER)
func _physics_process(dt:float)->void:
	var s:=Spiel.spieler
	if _dreht or s==null or not Spiel.laeuft or Spiel.in_gespraech or s.ko or s.z==Spieler.Z.FEST:return
	var k:Node3D=s.auto if s.z==Spieler.Z.AUTO and s.auto else s;var v:Vector3=s.auto.linear_velocity if k!=s else s.velocity;var p:=k.global_position;var d:=drueber(p)
	_t-=dt;_hinweis_t-=dt
	if _t<=0.0 and maxf(absf(p.x),absf(p.z))<INNEN and (k!=s or s.is_on_floor()):_t=.3;_innen=p
	if d>-HINWEIS and _hinweis_t<=0.0 and drueber(p+v)>d+.2:_hinweis_t=12.0;Spiel.hud.hinweis("Hier endet Haversund.",2.5)
	if d>0.0 or drueber(p+v*VORAUS)>0.0 and d>-HINWEIS*2.5 or p.y<-14.0:_umkehren(s)
func _umkehren(s:Spieler)->void:
	_dreht=true;var weg:=s.z==Spieler.Z.SCHWIMMEN;await Spiel.hud.blende(1.0,.3)
	if is_instance_valid(s) and not s.ko:
		if weg:s.versetze(s.letzter_boden+Vector3.UP*.1,s.rotation.y+PI)
		else:_zurueck(s)
		await get_tree().create_timer(.25).timeout
	_hinweis_t=6.0;await Spiel.hud.blende(0.0,.6);_nr+=1
	if weg:Spiel.hud.hinweis(MEER_SPRUCH[_nr%MEER_SPRUCH.size()],5.0)
	elif is_instance_valid(s):Spiel.ruf(s,LAND_SPRUCH[_nr%LAND_SPRUCH.size()],3.6)
	_dreht=false
## Zurueck an die letzte Stelle innerhalb der Stadt, Blick zur Stadtmitte hin. Auto und Fahrrad kommen mit.
func _zurueck(s:Spieler)->void:
	var k:Node3D=s.auto if s.z==Spieler.Z.AUTO and s.auto else s;var ziel:=_innen
	if ziel.distance_to(k.global_position)>90.0:   # nach einem Ortswechsel liegt die gemerkte Stelle woanders
		ziel=k.global_position.clamp(Vector3(-INNEN,-100,-INNEN),Vector3(INNEN,100,INNEN));ziel.y=Spiel.welt.boden_y(ziel.x,ziel.z)
		if Spiel.welt.bodenart(ziel.x,ziel.z)==7:ziel=s.letzter_boden
	var r:=ziel-k.global_position;var w:=atan2(-r.x,-r.z)
	if k!=s:
		Spiel.verkehr.neu_ordnen();var f:=s.auto;f.linear_velocity=Vector3.ZERO;f.angular_velocity=Vector3.ZERO;f.global_transform=Transform3D(Basis(Vector3.UP,w),ziel+Vector3.UP*.35);f.reset_physics_interpolation();Spiel.kamera.gier=w
	elif s.z==Spieler.Z.RAD:s.global_position=ziel+Vector3.UP*.1;s.rotation.y=w;s.ziel_blick=w;s.rad_v=0.0;s.velocity=Vector3.ZERO;s.reset_physics_interpolation();Spiel.kamera.gier=w
	else:s.versetze(ziel+Vector3.UP*.1,w)
