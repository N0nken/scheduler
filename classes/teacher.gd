class_name Teacher
extends RefCounted


var name: String
var shifts: Array[Shift]


func _init(teacher_name: String, schedule: Array[Shift]) -> void:
	name = teacher_name
	shifts = schedule
