extends Button
class_name Task
var task_data : Dictionary = {}

func setup(data : Dictionary):
	task_data = data.duplicate()
	text = task_data.get("title", "Title goes here")
	mouse_entered.connect(_on_task_mouse_entered)
	mouse_exited.connect(_on_task_mouse_exited)
	pressed.connect(_on_task_button_pressed)
func _on_task_mouse_entered() -> void:
	text = EventBus.calculate_time_left(task_data.duplicate(), task_data["day"] == 7)

func _on_task_mouse_exited() -> void:
	text = task_data.get("title", "Tile goes here")

func _on_task_button_pressed() -> void:
	EventBus.display_task_data.emit(task_data.duplicate())
	EventBus.current_task = self
