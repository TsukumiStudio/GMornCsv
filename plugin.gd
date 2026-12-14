@tool
extends EditorPlugin

const VIEW := preload("gmorn_csv_view.tscn")
var _view: Control
var _dock: EditorDock

func _enter_tree() -> void:
	var key := "gmorn_csv/read_only_dirs"
	if not ProjectSettings.has_setting(key):
		ProjectSettings.set_setting(key, PackedStringArray())
	ProjectSettings.set_initial_value(key, PackedStringArray())
	ProjectSettings.set_as_basic(key, true)
	_view = VIEW.instantiate()
	if _uses_main_screen_dock():
		_dock = EditorDock.new()
		_dock.name = "GMornCsv"
		_dock.title = "GMornCsv"
		_dock.layout_key = "gmorn_csv"
		_dock.icon_name = &"GridContainer"
		_dock.set("default_slot", ClassDB.class_get_integer_constant(&"EditorDock", &"DOCK_SLOT_MAIN_SCREEN"))
		_dock.set("available_layouts", ClassDB.class_get_integer_constant(&"EditorDock", &"DOCK_LAYOUT_MAIN_SCREEN"))
		_dock.add_child(_view)
		add_dock(_dock)
	else:
		EditorInterface.get_editor_main_screen().add_child(_view)
		_view.hide()
	_view.saved.connect(func(path: String): EditorInterface.get_resource_filesystem().update_file(path))
	EditorInterface.get_file_system_dock().selection_changed.connect(_selection_changed)

func _exit_tree() -> void:
	EditorInterface.get_file_system_dock().selection_changed.disconnect(_selection_changed)
	if _dock != null:
		remove_dock(_dock)
		_dock.free()
		_dock = null
	else:
		_view.queue_free()
	_view = null

func _uses_main_screen_dock() -> bool:
	return ClassDB.class_has_integer_constant(&"EditorDock", &"DOCK_SLOT_MAIN_SCREEN")

func _has_main_screen() -> bool:
	return not _uses_main_screen_dock()

func _get_plugin_name() -> String:
	return "GMornCsv"

func _get_plugin_icon() -> Texture2D:
	return EditorInterface.get_base_control().get_theme_icon("GridContainer", "EditorIcons")

func _make_visible(visible: bool) -> void:
	if _dock == null and is_instance_valid(_view):
		_view.visible = visible

func _selection_changed() -> void:
	var paths := EditorInterface.get_selected_paths()
	if paths.size() == 1 and paths[0].get_extension().to_lower() == "csv":
		_view.request_open(paths[0])
		if _dock != null:
			_dock.make_visible()
		else:
			EditorInterface.set_main_screen_editor("GMornCsv")

func _get_unsaved_status(_for_scene: String) -> String:
	if is_instance_valid(_view):
		_view._finish_edit()
	return _view.file_path if is_instance_valid(_view) and _view.dirty else ""

func _save_external_data() -> void:
	if is_instance_valid(_view) and _view.dirty:
		_view.save_file()
