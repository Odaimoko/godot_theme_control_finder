@tool
extends EditorPlugin

## Registers the Theme Control Finder dock; lifetime matches the plugin.

const ThemeControlDock := preload("res://addons/theme_control_finder/theme_control_dock.gd")

var _dock: Control


func _enter_tree() -> void:
	_dock = ThemeControlDock.new()
	_dock.setup(self)
	_dock.name = "Theme Finder"
	add_control_to_dock(DOCK_SLOT_RIGHT_BR, _dock)


func _exit_tree() -> void:
	if _dock != null:
		remove_control_from_docks(_dock)
		_dock.queue_free()
		_dock = null
