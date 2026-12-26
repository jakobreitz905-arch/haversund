extends RefCounted
# Berechnet das Wegenetz je 64-m-Kachel aus Boden, Haeusern und Moebeln: skript.tscn -- werkzeuge/navi_bauen.gd [x z]
const G:=64.0
const RAND:=1.5
var dreiecke:={}
func _rein(k:Vector2i,a:Vector3,b:Vector3,c:Vector3)->void:
	if not dreiecke.has(k):dreiecke[k]=PackedVector3Array()
	var l:PackedVector3Array=dreiecke[k];l.append(a);l.append(b);l.append(c);dreiecke[k]=l
func _tri(a:Vector3,b:Vector3,c:Vector3)->void:
	var x0:=minf(a.x,minf(b.x,c.x))-RAND;var x1:=maxf(a.x,maxf(b.x,c.x))+RAND;var z0:=minf(a.z,minf(b.z,c.z))-RAND;var z1:=maxf(a.z,maxf(b.z,c.z))+RAND
	for x in range(maxi(-8,floori(x0/G)),mini(7,floori(x1/G))+1):
		for z in range(maxi(-8,floori(z0/G)),mini(7,floori(z1/G))+1):_rein(Vector2i(x,z),a,b,c)
func lauf(n:Node)->void:
	var w:=Welt.new();n.add_child(w);await w.lade_alles();var t0:=Time.get_ticks_msec()
	for r in w.regionen:
		for b in r.find_children("*","StaticBody3D",true,false):
			var o:Vector3=b.position
			for c in b.get_children():
				if not c is CollisionShape3D or not c.shape is ConcavePolygonShape3D:continue
				var f:PackedVector3Array=c.shape.get_faces()
				for i in range(0,f.size(),3):
					var p:=f[i]+o;var q:=f[i+1]+o;var s:=f[i+2]+o
					if maxf(p.y,maxf(q.y,s.y))<-.35:continue
					_tri(p,q,s)
	print("Boden ",Time.get_ticks_msec()-t0)
	var f:=FileAccess.open("res://stadt/kasten.bin",FileAccess.READ);var nk:=f.get_32();var d:=f.get_buffer(nk*52)
	const E:=[[0,1,2],[2,1,3],[4,6,5],[5,6,7],[0,4,1],[1,4,5],[2,3,6],[3,7,6],[0,2,4],[2,6,4],[1,5,3],[3,5,7]]
	for i in nk:
		var o:=i*52;var c:=Vector3(d.decode_float(o),d.decode_float(o+4),d.decode_float(o+8));var h:=Vector3(d.decode_float(o+12),d.decode_float(o+16),d.decode_float(o+20));var x:=Vector3(d.decode_float(o+24),d.decode_float(o+28),d.decode_float(o+32));var y:=Vector3(d.decode_float(o+36),d.decode_float(o+40),d.decode_float(o+44));var z:=x.cross(y);var e:=[]
		for k in 8:e.append(c+x*h.x*(1.0 if k&1 else -1.0)+y*h.y*(1.0 if k&2 else -1.0)+z*h.z*(1.0 if k&4 else -1.0))
		for t in E:
			# Umlaufsinn so waehlen, dass die Flaeche nach aussen zeigt
			var a:Vector3=e[t[0]];var b:Vector3=e[t[1]];var g:Vector3=e[t[2]];if (b-a).cross(g-a).dot((a+b+g)/3.0-c)>0.0:_tri(a,g,b)
			else:_tri(a,b,g)
	for k in w.hallenboden():
		var a:Vector3=k[0]-k[1];var b:Vector3=k[0]+k[1];_tri(Vector3(a.x,b.y,a.z),Vector3(b.x,b.y,a.z),Vector3(b.x,b.y,b.z));_tri(Vector3(a.x,b.y,a.z),Vector3(b.x,b.y,b.z),Vector3(a.x,b.y,b.z))
	print("Kasten ",nk," ",Time.get_ticks_msec()-t0," ms, Kacheln ",dreiecke.size())
	DirAccess.make_dir_recursive_absolute("res://stadt/navi");var a:=OS.get_cmdline_user_args();var keys:Array=dreiecke.keys();if a.size()>2:keys=[Vector2i(int(a[1]),int(a[2]))]
	var offen:=0;var summe:=0;var warte:=[]
	for k in keys:
		if not dreiecke.has(k):continue
		var src:=NavigationMeshSourceGeometryData3D.new();src.add_faces(dreiecke[k],Transform3D.IDENTITY);var m:=NavigationMesh.new();m.cell_size=.15;m.cell_height=.15;m.agent_radius=.30;m.agent_height=1.65;m.agent_max_climb=.4501;m.agent_max_slope=46.0;m.region_min_size=6.0;m.region_merge_size=20.0;m.edge_max_length=0.0;m.edge_max_error=1.3;m.detail_sample_distance=6.0;m.detail_sample_max_error=1.0
		m.border_size=RAND;m.filter_baking_aabb=AABB(Vector3(k.x*G-RAND,-3,k.y*G-RAND),Vector3(G+2*RAND,60,G+2*RAND));warte.append([k,m,src])
	var fertig:=[0]
	while warte.size()>0 or offen>0:
		while offen<4 and warte.size()>0:
			var j:Array=warte.pop_front();offen+=1;NavigationServer3D.bake_from_source_geometry_data_async(j[1],j[2],func():fertig.append(j))
		await n.get_tree().process_frame
		while fertig.size()>1:
			var j:Array=fertig.pop_back();offen-=1;summe+=_sichern(w,j[0],j[1])
	print("Polygone ",summe," in ",Time.get_ticks_msec()-t0," ms")
func _sichern(w:Welt,k:Vector2i,m:NavigationMesh)->int:
	var v:=m.get_vertices();var o:=NavigationMesh.new();o.cell_size=.15;o.cell_height=.15;var neu:={};var nv:PackedVector3Array=[];var pn:=[]
	for i in m.get_polygon_count():
		var p:=m.get_polygon(i);var c:=Vector3.ZERO;for x in p:c+=v[x]
		c/=p.size();if not _gut(w,c):continue
		var q:PackedInt32Array=[]
		for x in p:
			if not neu.has(x):neu[x]=nv.size();nv.append(v[x])
			q.append(neu[x])
		pn.append(q)
	if pn.is_empty():return 0
	o.set_vertices(nv);for q in pn:o.add_polygon(q)
	ResourceSaver.save(o,"res://stadt/navi/%d_%d.res"%[k.x,k.y],ResourceSaver.FLAG_COMPRESS);return pn.size()
func _gut(w:Welt,c:Vector3)->bool:
	if c.y<-.3:return false
	if c.x>325.0 and c.x<410.0 and c.z>245.0 and c.z<300.0:return c.y<7.5 # Frachter
	if c.x<-320 and c.x>-345 and c.z>205:return c.y<4.5 # Seebruecke
	var h:=w.hoehe(c.x,c.z);if h<.3 and c.y<3.2:return true
	return c.y<h+1.25 # keine Daecher
