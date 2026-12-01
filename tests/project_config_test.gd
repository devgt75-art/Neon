extends SceneTree

func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var app_name := str(ProjectSettings.get_setting("application/config/name", ""))
	var app_version := str(ProjectSettings.get_setting("application/config/version", ""))
	var package_id := str(ProjectSettings.get_setting("application/config/identifier", ""))
	var main_scene := str(ProjectSettings.get_setting("application/run/main_scene", ""))
	var errors: Array[String] = []

	if app_name != "NeonSurvivor":
		errors.append("Unexpected application name: " + app_name)
	if app_version.is_empty():
		errors.append("Application version is missing")
	if not package_id.begins_with("com.") or package_id.count(".") < 2 or package_id != package_id.to_lower():
		errors.append("Application identifier is missing or malformed: " + package_id)
	if main_scene != "res://scenes/Main.tscn":
		errors.append("Unexpected main scene: " + main_scene)
	if not FileAccess.file_exists("res://icon.svg"):
		errors.append("Application icon file is missing")
	if not FileAccess.file_exists("res://scenes/Main.tscn"):
		errors.append("Main scene file is missing")

	if not errors.is_empty():
		for error in errors:
			push_error(error)
		quit(1)
		return

	print("Project configuration test passed: name, version, identifier, main scene and icon.")
	quit(0)
