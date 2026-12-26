class_name Navi extends Node
## Wegenetz fuer Gegner und Wache: vorberechnete Kacheln (64 m) werden rund um den Spieler ein- und ausgeblendet
const S:="res://stadt/navi/"
const G:=64.0
static var aktuell:Navi
var da:={};var reg:={};var karte:RID;var _t:=0.0;var w:Welt
static func laden(welt:Welt)->Navi:
	var n:=Navi.new();n.name="Navi";n.w=welt;n._start();welt.add_child(n);aktuell=n;return n
func _start()->void:
	karte=w.get_world_3d().navigation_map;NavigationServer3D.map_set_cell_size(karte,.15);NavigationServer3D.map_set_cell_height(karte,.15);NavigationServer3D.map_set_edge_connection_margin(karte,.45);NavigationServer3D.map_set_active(karte,true)
	for f in DirAccess.get_files_at(S):var g:=f.trim_suffix(".remap");if g.ends_with(".res"):var t:=g.trim_suffix(".res").split("_");da[Vector2i(int(t[0]),int(t[1]))]=S+g
func um(p:Vector3,r:=100.0)->void:
	var a:=Vector2i(floori((p.x-r)/G),floori((p.z-r)/G));var b:=Vector2i(floori((p.x+r)/G),floori((p.z+r)/G))
	for x in range(a.x,b.x+1):
		for z in range(a.y,b.y+1):
			var k:=Vector2i(x,z);if reg.has(k) or not da.has(k):continue
			var i:=NavigationServer3D.region_create();var m:NavigationMesh=load(da[k]);NavigationServer3D.region_set_navigation_mesh(i,m);NavigationServer3D.region_set_map(i,karte);reg[k]=[i,m]
	for k in reg.keys():
		var mi:=Vector3((k.x+.5)*G,0,(k.y+.5)*G);if maxf(absf(mi.x-p.x),absf(mi.z-p.z))>r+G*1.6:NavigationServer3D.free_rid(reg[k][0]);reg.erase(k)
func _physics_process(dt:float)->void:
	_t-=dt
	if _t<=0.0 and Spiel.spieler:_t=.6;um(Spiel.spieler.global_position)
## Nach einem Ortswechsel sofort nachladen
func gleich()->void:_t=0.0
func _exit_tree()->void:
	for k in reg:NavigationServer3D.free_rid(reg[k][0])
	reg.clear();if aktuell==self:aktuell=null
## Naechster begehbarer Punkt
func punkt(p:Vector3)->Vector3:return NavigationServer3D.map_get_closest_point(karte,p) if NavigationServer3D.map_get_iteration_id(karte)>0 else p
func weg(a:Vector3,b:Vector3)->PackedVector3Array:
	if NavigationServer3D.map_get_iteration_id(karte)==0:return PackedVector3Array()
	var w:=NavigationServer3D.map_get_path(karte,a,b,true)
	# direkt nach einem Ortswechsel ist die Umgebung noch nicht geladen: lieber kein Weg als einer aus einem anderen Viertel
	if w.size()>0 and w[0].distance_to(a)>8.0:return PackedVector3Array()
	return w
