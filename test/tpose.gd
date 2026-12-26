extends Node
## Sucht laufend nach Figuren in der Ruhehaltung (T-Pose). Wird von Pruefung und Bot mitgenutzt.
var funde:={};var _n:=0
func _process(_dt:float)->void:
	_n+=1
	for f in get_tree().root.find_children("*","Figur",true,false) if _n%9==0 else []:
		if not f.is_visible_in_tree() or f.sk==null:continue
		var w:=0.0
		for k in ["Bip01 L UpperArm","Bip01 R UpperArm","Bip01 L Forearm","Bip01 R Forearm"]:var i:int=f.sk.find_bone(k);w+=f.sk.get_bone_pose_rotation(i).angle_to(f.sk.get_bone_rest(i).basis.get_rotation_quaternion())
		if w<.10:
			var p:Node=f.get_parent();var s:="%s | %s | %s | anim '%s' laeuft %s | baum %s | fern %.0f"%[p.name.rstrip("0123456789") if p else "?",p.get("rolle") if p and p.get("rolle")!=null else p.get_class() if p else "",f.modell,f.ap.assigned_animation,f.ap.is_playing(),f._zustand if f.baum else "-",f.fern]
			if not funde.has(s):funde[s]=0
			funde[s]+=1
func bericht()->void:
	for s in funde:print("     T-POSE %dx %s"%[funde[s],s])
