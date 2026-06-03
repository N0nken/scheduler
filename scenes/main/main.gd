extends Control


func _on_run_scheduler_pressed() -> void:
	if get_node("Content/Body/Result").visible == true:
		get_node("Content/Body/Result").visible = false
		get_node("Content/Body/SchedulerForm").visible = true
		get_node("Content/Header/RunScheduler").text = "Cancel"
	else:
		get_node("Content/Body/Result").visible = true
		get_node("Content/Body/SchedulerForm").visible = false
		get_node("Content/Header/RunScheduler").text = "Run Scheduler"
	
