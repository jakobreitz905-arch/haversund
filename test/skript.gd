extends Node
# Fuehrt ein Pruefskript aus: godot --headless --path . res://test/skript.tscn -- <datei.gd> [weitere Angaben]; das Skript braucht func lauf(n:Node)
func _ready()->void:_los.call_deferred()
func _los()->void:
	var g:=GDScript.new();g.source_code=FileAccess.get_file_as_string(OS.get_cmdline_user_args()[0]);var e:=g.reload()
	if e!=OK:print("Pruefskript fehlerhaft");get_tree().quit(1);return
	var o:Object=g.new();await o.call("lauf",self);get_tree().quit()
