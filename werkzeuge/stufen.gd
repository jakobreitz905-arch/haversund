extends RefCounted
# Schreibt stadt/stufen.json: bei welcher Entfernung (Meter) welches Netz seine Detailstufe wechselt. Nach jedem Stadtbau aufrufen:
# godot --headless --path . res://test/skript.tscn -- werkzeuge/stufen.gd
var _merk:={}
func kanten(m:Mesh)->Array:
	if _merk.has(m):return _merk[m]
	var o:=[]
	for s in m.get("_surfaces"):
		var l:Array=s.get("lods",[]);for i in range(0,l.size(),2):var e:=snappedf(float(l[i])*1920.0/1.25,1.0);if not e in o:o.append(e)
	o.sort();_merk[m]=o;return o
func lauf(_n:Node)->void:
	var aus:={}
	for i in 16:
		for art in ["region","dinge"]:
			var p:Node=(load("res://stadt/%s_%d.scn"%[art,i]) as PackedScene).instantiate();var d:={}
			for m in p.get_children():
				if not m is GeometryInstance3D:continue
				var k:=kanten(m.mesh if m is MeshInstance3D else m.multimesh.mesh);if k.size()>0:d[str(m.name)]=k
			aus["%s_%d"%[art,i]]=d;p.free()
	var f:=FileAccess.open("res://stadt/stufen.json",FileAccess.WRITE);f.store_string(JSON.stringify(aus));f.close();var z:={}
	for r in aus:for m in aus[r]:var k:=str(aus[r][m]);z[k]=z.get(k,0)+1
	print("Stufen ",z)
