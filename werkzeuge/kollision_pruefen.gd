extends RefCounted
# Vergleicht Sichtbares mit den Kollisionskoerpern: Wo laeuft man durch etwas hindurch, wo steht eine unsichtbare Wand?
var tm:={};var r:PhysicsDirectSpaceState3D
func dreieck(m:Mesh)->TriangleMesh:
	if not tm.has(m):tm[m]=m.generate_triangle_mesh()
	return tm[m]
func sicht(m:Mesh,t:Transform3D,a:Vector3,b:Vector3)->float:
	var i:=t.affine_inverse();var la:=i*a;var lb:=i*b;var h:Dictionary=dreieck(m).intersect_segment(la,lb);return a.distance_to(t*(h.position as Vector3)) if not h.is_empty() else INF
func koerper(a:Vector3,b:Vector3)->float:var h:=r.intersect_ray(PhysicsRayQueryParameters3D.create(a,b,1));return a.distance_to(h.position) if not h.is_empty() else INF
func lauf(n:Node)->void:
	var w:=Welt.new();n.add_child(w);await w.lade_alles();for i in 4:await n.get_tree().physics_frame
	r=w.get_world_3d().direct_space_state;var e:={}
	for reg in w.regionen:
		for m in reg.get_children():
			if not m is MultiMeshInstance3D or str(m.name).contains("_schatten"):continue
			var me:Mesh=m.multimesh.mesh;var k:String=me.resource_path.get_file().get_basename();if k.begins_with("gras") or k.begins_with("blume") or k in ["farn","deckel","gully"] or k.begins_with("duene"):continue
			if not e.has(k):e[k]=[0,0,0,0,0.0,Vector3.ZERO,0.0]
			if e[k][0]>=4:continue
			var b:PackedFloat32Array=m.multimesh.buffer;var s:=b.size()/maxi(m.multimesh.instance_count,1)
			for i in mini(m.multimesh.instance_count,2):
				var o:=i*s;var t:Transform3D=m.global_transform*Transform3D(Basis(Vector3(b[o],b[o+4],b[o+8]),Vector3(b[o+1],b[o+5],b[o+9]),Vector3(b[o+2],b[o+6],b[o+10])),Vector3(b[o+3],b[o+7],b[o+11]));var a:AABB=t*me.get_aabb();e[k][0]+=1;var mi:=a.get_center();e[k][5]=t.origin;e[k][6]=a.size.y
				var bod:=w.boden_y(t.origin.x,t.origin.z)
				for h in [.35,.8,1.4]:
					if bod+h>a.end.y:continue
					for q in 8:
						for sv in [-.35,0.0,.35]:
							var d:=Vector3(cos(q*TAU/8),0,sin(q*TAU/8));var rad:=Vector2(a.size.x,a.size.z).length()*.5+.6;var von:Vector3=Vector3(mi.x,bod+h,mi.z)+d*rad+d.cross(Vector3.UP)*sv*a.size.x;var nach:Vector3=von-d*rad*1.6;var vs:=sicht(me,t,von,nach);var ks:=koerper(von,nach)
							if vs<INF:
								e[k][1]+=1
								if ks>vs+.45:e[k][2]+=1
							elif ks<rad*1.2:e[k][3]+=1
	var l:=e.keys();l.sort_custom(func(a,b):return float(e[a][2])/maxf(e[a][1],1)>float(e[b][2])/maxf(e[b][1],1))
	for k in l:
		if e[k][1]>0 and (float(e[k][2])/e[k][1]>.25 or e[k][3]>6):print("K %-18s Hoehe %.1f sichtbar %3d, davon durchlaessig %3d %%, unsichtbare Wand %3d   z.B. (%.0f, %.0f)"%[k,e[k][6],e[k][1],int(100.0*e[k][2]/e[k][1]),e[k][3],e[k][5].x,e[k][5].z])
	# Haeuser: von der Strasse her
	var netz:=Netz.new(w);var fehl:={};var ges:=0;var haus:=[]
	for reg in w.regionen:for m in reg.get_children():if m is MeshInstance3D and not str(m.name).begins_with("fern_") and not str(m.name).begins_with("boden_") and not str(m.name).begins_with("umland"):haus.append([m,m.global_transform*m.get_aabb()])
	for i in netz.gehk.size():
		for x in netz.gehk[i]:
			if x[0]<i:continue
			var p:PackedVector3Array=x[1]
			for j in range(1,p.size(),2):
				var f:=(p[j]-p[j-1]);f.y=0;if f.length()<.1:continue
				var q:=f.normalized().cross(Vector3.UP);var o:=Vector3(p[j].x,w.boden_y(p[j].x,p[j].z),p[j].z)
				for sd in [-1.0,1.0]:
					for h in [.5,1.3]:
						var a:Vector3=o+Vector3.UP*h;var b:Vector3=a+q*sd*5.0;var vs:=INF;var wer:=""
						for hh in haus:
							if not (hh[1] as AABB).grow(.1).intersects_segment(a,b):continue
							var z:=sicht(hh[0].mesh,hh[0].global_transform,a,b);if z<vs:vs=z;wer=str(hh[0].name)
						if vs==INF:continue
						ges+=1;var ks:=koerper(a,b)
						if ks>vs+.5:var kk:=wer;if not fehl.has(kk):fehl[kk]=[0,a+q*sd*vs]
						if ks>vs+.5:fehl[wer][0]+=1
	print("K Haeuser: %d Strahlen, %d Haeuser mit Luecken"%[ges,fehl.size()]);var lf:=fehl.keys();lf.sort_custom(func(a,b):return fehl[a][0]>fehl[b][0])
	for k in lf.slice(0,40):print("K   %s: %d bei (%.1f, %.1f, %.1f)"%[k,fehl[k][0],fehl[k][1].x,fehl[k][1].y,fehl[k][1].z])
