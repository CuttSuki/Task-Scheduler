extends ColorRect
class_name TaskDescription
@export var title : Label
@export var description : Label
@export var time_difference : Label
@onready var exit_button : Button = $Exit


func _ready() -> void:
	EventBus.display_task_data.connect(_on_display_task_data)
	exit_button.pressed.connect(func():
		visible = false)

func _on_display_task_data(task_data : Dictionary):
	visible = true
	title.text = "Title :%s" % [task_data.get("title")]
	description.text = "Description : %s" % [task_data.get("description")]
	time_difference.text = "Time left: %s" % [EventBus.calculate_time_left(task_data, task_data["day"] == 7)]
	
