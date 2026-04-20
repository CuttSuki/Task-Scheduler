extends Control
class_name Main
var task_array : Array = []
@export var task_input_panel : TaskInputPanel
@export var task_output_panel : VBoxContainer
@export var sorter : OptionButton
@export var task_description : TaskDescription
@export var delete_button : Button
var save_file_path : String = ProjectSettings.globalize_path("user://time_save.json")
enum TaskEnum {SUNDAY, MONDAY, TUESDAY, WEDNESDAY, THURSDAY, FRIDAY, SATURDAY, DAILY, ALL}
var current_task_enum : TaskEnum = TaskEnum.ALL

func _ready() -> void:
	delete_button.pressed.connect(func():
		remove_task_data(EventBus.current_task))
	sorter.item_selected.connect(_on_sorter_item_selected)
	for key in TaskEnum.keys():
		var value : int = TaskEnum.get(key)
		sorter.add_item(key, value)
	load_task_data()

func _process(delta: float) -> void:
	compare_tasks()
	
func create_tasks(task_enum : TaskEnum) -> void:
	print("Current task enum:", task_enum)
	for i in task_output_panel.get_children():
		if i is Task:
			i.queue_free()
	task_array.sort_custom(sort_tasks)
	for i in task_array:
		if task_enum == TaskEnum.ALL or task_enum == i["day"]:
			var task_path : PackedScene = load("res://scenes/task.tscn")
			var task : Task = task_path.instantiate()
			task.setup(i)
			task_output_panel.add_child(task)

func compare_tasks() -> void:
	if task_array.size() > 0:
		var current_abs_min = EventBus.get_system_time_dict()["absolute_minutes"]
		for task in task_array.duplicate():
			var time_diff = task["absolute_minutes"] - current_abs_min
			print(time_diff)
			if time_diff == 0:
				OS.alert(task.get("description"), task.get("title"))
				break
				
func sort_tasks(a : Dictionary, b : Dictionary):
	if a and b:
		return a["total_time"] < b["total_time"]

func _on_sorter_item_selected(index : int):
	var id : int = sorter.get_item_id(index)
	current_task_enum = id
	create_tasks(current_task_enum)
	task_description.visible = false

func enable_notification_system() -> void:
	var global_dir = ProjectSettings.globalize_path("res://python_scripts/")
	print(global_dir)
	var args = ["/c", "py %snotification.py" % global_dir]
	var result = []
	OS.create_process("cmd.exe", args)
	print("Result:", result)



func _exit_tree() -> void:
	kill_py_tasks()
	save_task_data()
	
func kill_py_tasks() -> void:
	var pid_path = ProjectSettings.globalize_path("res://python_scripts/pid.txt")
	var pid_file = FileAccess.open(pid_path, FileAccess.READ)
	var pid : int = pid_file.get_line().to_int()
	var exit_code = OS.execute("taskkill", ["/PID", str(pid), "/F"])
	print(exit_code)

func load_task_data() -> void:
	if not FileAccess.file_exists(save_file_path):
		OS.alert("Cannot find file : %s" % save_file_path)
		return
	var file = FileAccess.open(save_file_path, FileAccess.READ)
	var contents = file.get_as_text()
	var json = JSON.new()
	var err = json.parse(contents)
	if err != OK:
		OS.alert("There was an error loading the file : %s" % err)
		file.close()
		return
	var data : Dictionary = json.data
	for i in data:
		task_array.append(data[i])
	create_tasks(current_task_enum)
	
func save_task_data() -> void:
	var temp_dict : Dictionary = {}
	for i in range(task_array.size()):
		temp_dict[i] = task_array[i]
	var file = FileAccess.open(save_file_path, FileAccess.WRITE)
	var json = JSON.new()
	var json_string = json.stringify(temp_dict)
	file.store_string(json_string)
	file.close()
	
func remove_task_data(task : Task) -> void:
	var task_data : Dictionary = task.task_data
	for i in task_array:
		print(i)
		print(task_data)
		if i == task_data:
			task_array.erase(i)
	task_description.visible = false
	task.queue_free()
