class_name Fahrrad extends Node3D
## Abgestelltes Fahrrad zum Aufsteigen. Die gruenen Stadtraeder stehen an den Buegeln und kommen von allein dorthin zurueck.
const STAENDER:=[[-43.6,1.6,1.57],[43.6,-61.8,1.57],[34.0,185.4,0.0],[-284.0,216.4,0.0],[-204.0,212.0,0.0],[-58.0,-69.4,1.57],[-398.0,214.0,0.0],[-126.0,187.0,.6],[119.4,60.0,0.0],[-243.0,-60.0,0.0],[200.0,187.5,0.0],[2.5,-430.0,.4]]
static var alle:Array=[]
var farbe:=3;var heim:=Transform3D();var hat_heim:=false;var benutzt:=false;var eigen:=false;var modell:Node3D;var _p:Dictionary;var _t:=0.0;var tempo:=1.0
static func neu(f:int,p:Vector3,d:float,fest:=true)->Fahrrad:
	var r:=Fahrrad.new();r.farbe=f;r.modell=Radler.rad_bauen(f);r.add_child(r.modell);Spiel.welt.add_child(r);r.global_position=p;r.rotation.y=d;r.modell.rotation.z=.10;r.heim=r.global_transform;r.hat_heim=fest;alle.append(r);r._p=Spiel.punkt(r,"Aufs Rad steigen",r.nimm,1.7,func():return r.visible and not Spiel.auftraege.rad_zu,-.35);return r
static func aufstellen()->void:
	for x in alle:if is_instance_valid(x):x.queue_free()
	alle.clear()
	for s in STAENDER:
		var p:=Vector3(s[0],0,s[1]);p.y=Spiel.welt.boden_y(p.x,p.z);if Navi.aktuell and Spiel.welt.bodenart(p.x,p.z) in [7,9]:continue
		neu(3,p,s[2])
	eigenes()
## Das rote Rad aus dem Rennen "Rund um den Wall" steht am Bootshaus und ist etwas schneller
static func eigenes()->void:
	if not Spiel.stand.get("rad_eigen",false):return
	for x in alle:if is_instance_valid(x) and x.eigen:return
	var r:=neu(1,Vector3(-128.6,Spiel.welt.boden_y(-128.6,187.4),187.4),.5);r.eigen=true;r.tempo=1.14
func _exit_tree()->void:alle.erase(self);Spiel.punkt_weg(_p)
func nimm()->void:Spiel.spieler.aufsitzen(self)
func _physics_process(dt:float)->void:
	_t-=dt;if _t>0.0 or benutzt or not hat_heim:return
	_t=3.0;var p:=Spiel.spieler.global_position
	if global_position.distance_to(heim.origin)>2.0 and global_position.distance_to(p)>90.0 and heim.origin.distance_to(p)>40.0:global_transform=heim;modell.rotation.z=.10;modell.position=Vector3.ZERO
## Hinstellen oder, nach einem Sturz, hinlegen
func ab(t:Transform3D,liegt:=false)->void:
	benutzt=false;visible=true;var y:=Spiel.welt.boden_y(t.origin.x,t.origin.z) if absf(Spiel.welt.boden_y(t.origin.x,t.origin.z)-t.origin.y)<.7 else t.origin.y;t.origin.y=y;global_transform=t;modell.rotation.z=1.42 if liegt else .10;modell.position=Vector3(0,.16 if liegt else 0.0,0);if t.origin.y<-.3 and hat_heim:global_transform=heim
