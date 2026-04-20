import os
import time
from plyer import notification
godot_folder = "Godot"
project_name = "hackathon_ui_project"
sub_folder = "time_save"
save_file = "time_save.json"
app_data = os.getenv("APPDATA")
save_file_dir = os.path.join(app_data, godot_folder, project_name, sub_folder, save_file)
script_dir = os.path.dirname(os.path.abspath(__file__))
pid_path = os.path.join(script_dir, "pid.txt")
print(save_file_dir)
with open(pid_path, "w") as f:
    f.write(str(os.getpid()))
try:
    while True:
        if os.path.exists("stop.txt"):
            break

        notification.notify(
            title="Test Notification",
            message="Plyer is working!",
            timeout=1
        )
        time.sleep(5)
except KeyboardInterrupt:
    print("Stopped manually.")

print("Exited")
