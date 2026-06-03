extends HSplitContainer


func _process(_delta: float) -> void:
	@warning_ignore("narrowing_conversion")
	self.split_offsets[0] = (self.size.x / 3 * 2 - self.size.x / 2)


func _on_algorithm_algorithm_finished(resultJson: String) -> void:
	var json: Dictionary = JSON.parse_string(resultJson)
	if json["status"] == false:
		return
	
	var schedule: Array[Teacher] = []
	
	var teachers: Array = json["teachers"]
	for teacher in teachers:
		var teacher_schedule: Array[Shift] = []
		for shift in teacher["schedule"]:
			teacher_schedule.append(Shift.new(shift[0], shift[1]))
			
		schedule.append(Teacher.new(teacher["name"], teacher_schedule))

	get_node("ScheduleVisualizerContainer/ScheduleVisualizer").show_schedule(schedule)
