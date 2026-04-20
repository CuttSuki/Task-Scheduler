extends Node2D
class_name EventBusAutoload
signal display_task_data(task_data : Dictionary)
var current_task : Task
func get_system_time_dict() -> Dictionary:
	var now : Dictionary = Time.get_datetime_dict_from_system()
	var total_minutes = now.weekday * 24 * 60 + now.hour * 60 + now.minute
	var time_dict : Dictionary = {
		"day" : now.weekday,
		"hours" : now.hour,
		"minutes" : now.minute,
		"seconds" : now.second,
		"total_time" : now.weekday + now.hour + now.minute + now.second,
		"daily_time" : now.hour + now.minute + now.second,
		"absolute_minutes" : total_minutes
	}
	return time_dict

func get_absolute_minutes(day: int, hour: int, minute: int, am_pm: int) -> int:
	var hour_24 = convert_to_24_hour(hour, am_pm)
	return day * 24 * 60 + hour_24 * 60 + minute

func get_current_time_key(key : String) -> float:
	return get_system_time_dict()[key]
	
func convert_to_24_hour(hour: int, am_pm: int) -> int:
	if hour == 12:
		return 0 if am_pm == 0 else 12
	return hour + am_pm

func calculate_time_left(set_time: Dictionary, daily: bool = true) -> String:
	var current_time = get_system_time_dict()

	var current_day = current_time["day"]
	var target_day = set_time["day"]
	var current_hour = current_time["hours"]
	var current_minute = current_time["minutes"]

	var target_hour = convert_to_24_hour(set_time["hours"], set_time["am_pm"])
	var target_minute = set_time["minutes"]

	var weekday_diff = target_day - current_day

	# If same day, but target time already passed, treat it as next week's same day
	if weekday_diff == 0:
		if target_hour < current_hour or (target_hour == current_hour and target_minute <= current_minute):
			if not daily:
				weekday_diff += 7

	# If target day is before today, move to next week
	elif weekday_diff < 0:
		if not daily:
			weekday_diff += 7

	# Now compute hour/minute difference
	var hour_diff = target_hour - current_hour
	var minute_diff = target_minute - current_minute

	if minute_diff < 0:
		minute_diff += 60
		hour_diff -= 1

	if hour_diff < 0:
		hour_diff += 24
		if not daily:
			weekday_diff = int(weekday_diff - 1 + 7) % 7

	var day_part = "%d d, " % weekday_diff if not daily else ""
	return "%s%02d h, %02d m" % [day_part, hour_diff, minute_diff]
