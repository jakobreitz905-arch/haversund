extends RefCounted
# Sucht Gehwege, auf denen etwas im Weg steht, und legt einen kleinen Bogen darum: stadt/umwege.json
# Aufruf: godot --headless --path . res://test/skript.tscn -- werkzeuge/umwege.gd   (nach jeder Aenderung der Stadt)
var r:PhysicsDirectSpaceState3D;var q:=PhysicsShapeQueryParameters3D.new();var w:Welt
func frei(p:Vector2)->bool:
	var a:=w.bodenart(p.x,p.y);if a==7 or a==9:return false
	q.transform=Transform3D(Basis(),Vector3(p.x,w.boden_y(p.x,p.y)+1.05,p.y));return r.intersect_shape(q,1).is_empty()
func lauf(n:Node)->void:
	Netz._umwege={}   # von den urspruenglichen Wegen ausgehen
	w=Welt.new();n.add_child(w);await w.lade_alles();for i in 4:await n.get_tree().physics_frame
	r=w.get_world_3d().direct_space_state;var k:=CapsuleShape3D.new();k.radius=.27;k.height=1.1;q.shape=k;q.collision_mask=1
	var netz:=Netz.new(w);var aus:={};var gut:=0;var offen:=0
	for a in netz.gehk.size():
		for e in netz.gehk[a]:
			if e[0]<a:continue
			var l:PackedVector3Array=e[1];var p:PackedVector2Array=[]
			for i in range(1,l.size()):
				var A:=Vector2(l[i-1].x,l[i-1].z);var B:=Vector2(l[i].x,l[i].z);var m:=maxi(1,int(ceil(A.distance_to(B)/.4)))
				for j in m:p.append(A.lerp(B,float(j)/m))
			if l.is_empty():continue
			p.append(Vector2(l[l.size()-1].x,l[l.size()-1].z));var zu:=[];var eins:=false
			for x in p:var z:=not frei(x) and w.bodenart(x.x,x.y)!=7;zu.append(z);eins=eins or z
			if not eins:continue
			var i:=0;var wichtig:={};var neu:=p.duplicate()
			while i<p.size():
				if not zu[i]:i+=1;continue
				var j:=i
				while j+1<p.size() and (zu[j+1] or (j+4<p.size() and (zu[j+2] or zu[j+3] or zu[j+4]))):j+=1
				var fertig:=false
				for d in [.35,.6,.9,1.2,1.6,2.0,2.5,3.0,3.6,4.2,5.0,6.0,7.0,8.5]:
					var rampe:=int(ceil(d/.4))+2;var rl:=clampi(rampe,1,maxi(i,1));var rr:=clampi(rampe,1,maxi(p.size()-1-j,1))
					for s in [1.0,-1.0]:
						var ok:=true;var t:={}
						for x in range(maxi(0,i-rl),mini(p.size()-1,j+rr)+1):
							var v:float=1.0 if x>=i and x<=j else .5+.5*cos(PI*(float(i-x)/rl if x<i else float(x-j)/rr))
							var ri:Vector2=(p[mini(x+1,p.size()-1)]-p[maxi(x-1,0)]).normalized();var c:Vector2=p[x]+Vector2(-ri.y,ri.x)*s*d*v
							if (x==0 or x==p.size()-1) and v>.01:ok=false;break
							if not frei(c):ok=false;break
							t[x]=c
						if ok:
							for x in t:neu[x]=t[x];wichtig[x]=true
							fertig=true;break
					if fertig:break
				if fertig:gut+=1
				else:offen+=1;print("     offen bei (%.1f, %.1f), Kante %d-%d, %d Punkte"%[p[i].x,p[i].y,a,e[0],p.size()])
				i=j+1
			if wichtig.is_empty():continue
			var o:=[]
			for x in neu.size():if wichtig.has(x) or x%5==0 or x==neu.size()-1:o.append([snappedf(neu[x].x,.01),snappedf(neu[x].y,.01)])
			aus[Netz.kennung(l[0],l[l.size()-1])]=o
	var f:=FileAccess.open("res://stadt/umwege.json",FileAccess.WRITE);f.store_string(JSON.stringify(aus));f.close();print("Umwege: %d gelegt, %d offen, %d Kanten"%[gut,offen,aus.size()])
