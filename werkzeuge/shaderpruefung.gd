extends SceneTree
# Uebersetzt alle Shader einmal und meldet Fehler
func _init()->void:
	for f in DirAccess.get_files_at("res://shader"):
		if f.ends_with(".gdshader"):
			var s:Shader=load("res://shader/"+f);print("== ",f," ",s.get_shader_uniform_list().size())
	quit()
