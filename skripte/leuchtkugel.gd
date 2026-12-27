class_name Leuchtkugel extends Node3D
## Brennende Leuchtkugel: helles rotes Licht, blendet Gegner im Umkreis, setzt Autos in Brand
var _t:=0.0;var _l:OmniLight3D;var _f:MeshInstance3D;var _klebt:Node3D;var _versatz:=Vector3.ZERO
static func neu(ort:Vector3,von:Node3D,an:Object)->Leuchtkugel:
	var k:=Leuchtkugel.new();Spiel.welt.add_child(k);k.global_position=ort;k._l=OmniLight3D.new();k._l.light_color=Color(1,.28,.12);k._l.omni_range=22.0;k._l.shadow_enabled=false;k.add_child(k._l);k._f=Szenen.flamme(.5);k.add_child(k._f)
	if an is Node3D and is_instance_valid(an):
		k._klebt=an;k._versatz=(an as Node3D).global_transform.affine_inverse()*ort
		if an is Fahrzeug and (an as Fahrzeug).fahrer!=von:(an as Fahrzeug).schaden(130.0,von,"feuer",ort)
	for g in k.get_tree().get_nodes_in_group("gegner"):
		if not g.ko and g.global_position.distance_to(ort)<7.0:g._taumel=maxf(g._taumel,1.5);g.fig.koerper.stoss((g.global_position-ort).normalized(),.6)
	Ton.spiele3d("krach",ort,-8.0,1.9,60.0);return k
func _process(dt:float)->void:
	_t+=dt;if is_instance_valid(_klebt):global_position=_klebt.global_transform*_versatz
	var a:=minf(1.0,_t*8.0)*(1.0-smoothstep(5.5,7.0,_t));_l.light_energy=a*(2.2+.5*sin(_t*31.0)+.3*sin(_t*47.0))*Zeit.vor/maxf(Zeit.belichtung*Zeit.anpassung*.16,1.0)
	if fmod(_t,.18)<dt:Wirkung.rauch(global_position+Vector3.UP*.2)
	if _t>7.0:queue_free()
