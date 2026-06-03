extends Control

@export var testing := false
@export var schedule_row: PackedScene


@onready var schedule_node: VBoxContainer = get_node("Panel/Body/Content/Schedule")


func _ready() -> void:
	if testing:
		show_schedule([
			Teacher.new("Teacher Teacher1", [Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8)]),
			Teacher.new("Teacher Teacher2", [Shift.new(1, 8), Shift.new(1, 8), Shift.new(1, 8), Shift.new(1, 8), Shift.new(1, 8)]),
			Teacher.new("Teacher Teacher3", [Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8)]),
			Teacher.new("Teacher Teacher4", [Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8)]),
			Teacher.new("Teacher Teacher1", [Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8)]),
			Teacher.new("Teacher Teacher2", [Shift.new(1, 8), Shift.new(1, 8), Shift.new(1, 8), Shift.new(1, 8), Shift.new(1, 8)]),
			Teacher.new("Teacher Teacher3", [Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8)]),
			Teacher.new("Teacher Teacher4", [Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8)]),
			Teacher.new("Teacher Teacher1", [Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8)]),
			Teacher.new("Teacher Teacher2", [Shift.new(1, 8), Shift.new(1, 8), Shift.new(1, 8), Shift.new(1, 8), Shift.new(1, 8)]),
			Teacher.new("Teacher Teacher3", [Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8)]),
			Teacher.new("Teacher Teacher4", [Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8)]),
			Teacher.new("Teacher Teacher1", [Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8)]),
			Teacher.new("Teacher Teacher2", [Shift.new(1, 8), Shift.new(1, 8), Shift.new(1, 8), Shift.new(1, 8), Shift.new(1, 8)]),
			Teacher.new("Teacher Teacher3", [Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8)]),
			Teacher.new("Teacher Teacher4", [Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8)]),
			Teacher.new("Teacher Teacher1", [Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8)]),
			Teacher.new("Teacher Teacher2", [Shift.new(1, 8), Shift.new(1, 8), Shift.new(1, 8), Shift.new(1, 8), Shift.new(1, 8)]),
			Teacher.new("Teacher Teacher3", [Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8)]),
			Teacher.new("Teacher Teacher4", [Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8)]),
			Teacher.new("Teacher Teacher1", [Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8)]),
			Teacher.new("Teacher Teacher2", [Shift.new(1, 8), Shift.new(1, 8), Shift.new(1, 8), Shift.new(1, 8), Shift.new(1, 8)]),
			Teacher.new("Teacher Teacher3", [Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8)]),
			Teacher.new("Teacher Teacher4", [Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8)]),
			Teacher.new("Teacher Teacher1", [Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8)]),
			Teacher.new("Teacher Teacher2", [Shift.new(1, 8), Shift.new(1, 8), Shift.new(1, 8), Shift.new(1, 8), Shift.new(1, 8)]),
			Teacher.new("Teacher Teacher3", [Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8)]),
			Teacher.new("Teacher Teacher4", [Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8)]),
			Teacher.new("Teacher Teacher1", [Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8)]),
			Teacher.new("Teacher Teacher2", [Shift.new(1, 8), Shift.new(1, 8), Shift.new(1, 8), Shift.new(1, 8), Shift.new(1, 8)]),
			Teacher.new("Teacher Teacher3", [Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8)]),
			Teacher.new("Teacher Teacher4", [Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8)]),
			Teacher.new("Teacher Teacher1", [Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8)]),
			Teacher.new("Teacher Teacher2", [Shift.new(1, 8), Shift.new(1, 8), Shift.new(1, 8), Shift.new(1, 8), Shift.new(1, 8)]),
			Teacher.new("Teacher Teacher3", [Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8)]),
			Teacher.new("Teacher Teacher4", [Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8), Shift.new(0, 8)])
		])


func show_schedule(schedule: Array[Teacher]) -> void:
	clear_schedule()
	
	for teacher in schedule:
		var row := schedule_row.instantiate()
		row.teacher = teacher
		schedule_node.add_child(row)


func clear_schedule() -> void:
	for i in range(schedule_node.get_child_count()):
		var target_child: Node = schedule_node.get_child(0)
		schedule_node.remove_child(target_child)
		target_child.queue_free()
	
