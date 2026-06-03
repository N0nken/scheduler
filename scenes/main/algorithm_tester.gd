extends Node


@export var active: bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if not active:
		return
	
	var params = "{
		\"teachers\": [
			{
				\"name\": \"Teacher_0\",
				\"preferences\": [0, 0, 0, 0, 0],
				\"employmentRate\": 1.0,
				\"workingDays\": [true, true, true, true, true],
				\"preferenceImportance\": 1,
				\"dayLengthImportance\": 1
			},
			{
				\"name\": \"Teacher_1\",
				\"preferences\": [1, 1, 1, 1, 1],
				\"employmentRate\": 1.0,
				\"workingDays\": [true, true, true, true, true],
				\"preferenceImportance\": 1,
				\"dayLengthImportance\": 1
			},
			{
				\"name\": \"Teacher_2\",
				\"preferences\": [2, 2, 2, 2, 2],
				\"employmentRate\": 0.75,
				\"workingDays\": [true, true, true, true, true],
				\"preferenceImportance\": 1,
				\"dayLengthImportance\": 1
			},
			{
				\"name\": \"Teacher_3\",
				\"preferences\": [3, 3, 3, 3, 3],
				\"employmentRate\": 0.5,
				\"workingDays\": [true, true, true, true, true],
				\"preferenceImportance\": 1,
				\"dayLengthImportance\": 1
			},
			{
				\"name\": \"Teacher_4\",
				\"preferences\": [4, 4, 4, 4, 4],
				\"employmentRate\": 1.0,
				\"workingDays\": [true, true, true, true, true],
				\"preferenceImportance\": 1,
				\"dayLengthImportance\": 1
			}
		],
		\"teacherDensities\": [
			[1, 2, 3, 3, 3, 3, 3, 3, 2, 2, 1],
			[1, 2, 3, 3, 3, 3, 3, 3, 2, 2, 1],
			[1, 2, 3, 3, 3, 3, 3, 3, 2, 2, 1],
			[1, 2, 3, 3, 3, 3, 3, 3, 2, 2, 1],
			[1, 2, 3, 3, 3, 3, 3, 3, 2, 2, 1]
		]
	}"
	
	get_node("../Algorithm").Solve(params)


func _on_algorithm_algorithm_finished(resultJson: String) -> void:
	print(resultJson)
