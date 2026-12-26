extends RefCounted
# Ergaenzt Kollisionskaesten fuer Dinge, durch die man sonst hindurchlaeuft (Fahrraeder, Cafetische, Karren ...). Beliebig oft aufrufbar.
# Danach navi_bauen.gd und umwege.gd laufen lassen. Aufruf: godot --headless --path . res://test/skript.tscn -- werkzeuge/kasten_ergaenzen.gd
const ZEICHEN:=77.0
const WAS:={"rad":[.92,.95,.62],"cafeset":[.86,1.0,.80],"schubkarre":[.8,.9,.8],"reusenstapel":[.94,1.0,.94],"obstauslage":[.96,1.0,.96],"blumenauslage":[.96,1.0,.96],"heuballen":[.92,1.0,.92],"stuhl":[.8,.6,.8],"sandburg":[.7,.6,.7],"buecherkarren":[.95,1.0,.95],"schachtisch":[.8,1.0,.8],"waesche":[.98,1.0,.12]}
func lauf(_n:Node)->void:
	var d:=FileAccess.get_file_as_bytes("res://stadt/kasten.bin");var n:=d.decode_u32(0);var o:=PackedByteArray();var k:=0
	for i in n:
		var a:=4+i*52;if d.decode_float(a+48)!=ZEICHEN:o.append_array(d.slice(a,a+52));k+=1
	var neu:=0
	for i in 16:
		var p:Node=(load("res://stadt/dinge_%d.scn"%i) as PackedScene).instantiate()
		for m in p.get_children():
			if not m is MultiMeshInstance3D or str(m.name).ends_with("_schatten"):continue
			var me:Mesh=m.multimesh.mesh;var na:=me.resource_path.get_file().get_basename().rstrip("0123456789");if na=="radbuegel" or not WAS.has(na):continue
			var f:Array=WAS[na];var bb:=me.get_aabb();var b:PackedFloat32Array=m.multimesh.buffer;var s:int=b.size()/m.multimesh.instance_count
			for j in m.multimesh.instance_count:
				var q:int=j*s;var t:Transform3D=m.transform*Transform3D(Basis(Vector3(b[q],b[q+4],b[q+8]),Vector3(b[q+1],b[q+5],b[q+9]),Vector3(b[q+2],b[q+6],b[q+10])),Vector3(b[q+3],b[q+7],b[q+11]))
				var sk:=t.basis.get_scale();var c:Vector3=t*bb.get_center();var h:Vector3=bb.size*.5*sk*Vector3(f[0],f[1],f[2]);var x:=t.basis.x.normalized();var y:=t.basis.y.normalized()
				# laengliche Raeder koennen in z statt in x liegen
				if na=="rad" and bb.size.z>bb.size.x:h=bb.size*.5*sk*Vector3(f[2],f[1],f[0])
				if na=="waesche" and bb.size.z>bb.size.x:h=bb.size*.5*sk*Vector3(.12,1.0,.98)
				var z:=PackedFloat32Array([c.x,c.y,c.z,h.x,h.y,h.z,x.x,x.y,x.z,y.x,y.y,y.z,ZEICHEN]).to_byte_array();o.append_array(z);neu+=1
		p.free()
	var g:=FileAccess.open("res://stadt/kasten.bin",FileAccess.WRITE);g.store_32(k+neu);g.store_buffer(o);g.close();print("Kaesten ",k," + ",neu)
