extends SceneTree
# Misst fuer die waehlbaren Figuren Hautton und mittlere Helligkeit von Oberteil, Hose und Schuhen: daten/kleider.json
# Aufruf: godot --headless --path . -s werkzeuge/kleider_messen.gd
const L:=["Female_Adult_04","Female_Adult_07","Female_Adult_01","Female_Adult_12","Female_Adult_05","Female_Adult_08","Male_Adult_20","Male_Adult_04","Male_Adult_01","Male_Adult_12","Male_Adult_07","Male_Adult_14"]
func _init()->void:
	var aus:={}
	for n in L:
		var w:Node=load("res://figuren/%s.scn"%n).instantiate();var sk:Skeleton3D=w.get_node("Skelett");var m:MeshInstance3D=sk.get_node("Koerper");var a:Array=m.mesh.surface_get_arrays(0)
		var b:=Image.load_from_file(ProjectSettings.globalize_path("res://figuren/tex/%s_koerper_f.webp"%n));var s:={"haut":[Vector3.ZERO,0],"oben":[Vector3.ZERO,0],"unten":[Vector3.ZERO,0],"schuhe":[Vector3.ZERO,0]};var g:=Kleidung.gruppen(sk,m.skin)
		for i in (a[0] as PackedVector3Array).size():
			var u:Vector2=(a[4] as PackedVector2Array)[i];var c:=b.get_pixel(int(fposmod(u.x,1.0)*(b.get_width()-1)),int(fposmod(u.y,1.0)*(b.get_height()-1))).srgb_to_linear();var gr:=Kleidung.maske(a,i,g);var k:="haut" if gr.a>.6 else ("oben" if gr.r>.7 else ("unten" if gr.g>.7 else ("schuhe" if gr.b>.7 else "")))
			if k!="":s[k][0]+=Vector3(c.r,c.g,c.b);s[k][1]+=1
		var d:={}
		for k in s:var q:Vector3=s[k][0]/maxf(1.0,s[k][1]);d[k]=[snappedf(q.x,.0001),snappedf(q.y,.0001),snappedf(q.z,.0001)]
		aus[n]=d;print(n," ",d);w.free()
	var f:=FileAccess.open("res://daten/kleider.json",FileAccess.WRITE);f.store_string(JSON.stringify(aus," "));f.close();quit()
