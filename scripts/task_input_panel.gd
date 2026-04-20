extends VBoxContainer
class_name TaskInputPanel
@onready var title : LineEdit = $Title
@onready var description : LineEdit = $Description
@onready var day_option : OptionButton = $DayOption
@export var hours : OptionButton
@export var minutes : OptionButton
@export var am_pm : OptionButton
@onready var submit_button : Button = $Submit
@export var task_output_panel : VBoxContainer
@export var task_description : ColorRect
@export var main : Main

func _ready():
	for i in range(1,13):
		hours.add_item("%02d" % [i], i)
	for i in range(60):
		minutes.add_item("%02d" % [i], i)
	submit_button.pressed.connect(_on_submit_button_pressed)
	
func _on_submit_button_pressed() -> void:
	var hours_input : float = clamp(float(hours.text), 1 , 12)
	var minutes_input : float = clamp(float(minutes.text), 0, 59)
	var day_input : int = day_option.get_selected_id()
	var hour_24 = EventBus.convert_to_24_hour(hours_input, am_pm.get_selected_id())
	var absolute_minutes = day_input * 24 * 60 + hour_24 * 60 + minutes_input
	var task_data : Dictionary = {
		"title": title.text,
		"description": description.text,
		"day": day_input,
		"hours": hours_input,
		"minutes": minutes_input,
		"am_pm" : am_pm.get_selected_id(),
		"daily_time" : hours_input + minutes_input + am_pm.get_selected_id(),
		"total_time" : day_input + hours_input + minutes_input + am_pm.get_selected_id(),
		"absolute_minutes" : absolute_minutes
	}
	title.text = ""
	description.text = ""
	create_task(task_data)

func create_task(task_data : Dictionary) -> void:
	print(task_data)
	for i in main.task_array:
		if i == task_data:
			return
	main.task_array.append(task_data)
	main.create_tasks(main.current_task_enum)
