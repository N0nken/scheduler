class_name TeacherInfoListBox
extends Panel

signal requested_deletion(node: TeacherInfoListBox)


func _on_delete_pressed() -> void:
	requested_deletion.emit(self)
