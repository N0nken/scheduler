class_name ScheduleRow
extends HBoxContainer


var teacher: Teacher


func _ready() -> void:
	get_node("Teacher").text = teacher.name[0] + ". " + teacher.name.split(" ")[-1]
	get_node("Monday").text = str(teacher.shifts[0].start) + "-" + str(teacher.shifts[0].end)
	get_node("Tuesday").text = str(teacher.shifts[1].start) + "-" + str(teacher.shifts[1].end)
	get_node("Wednesday").text = str(teacher.shifts[2].start) + "-" + str(teacher.shifts[2].end)
	get_node("Thursday").text = str(teacher.shifts[3].start) + "-" + str(teacher.shifts[3].end)
	get_node("Friday").text = str(teacher.shifts[4].start) + "-" + str(teacher.shifts[4].end)
