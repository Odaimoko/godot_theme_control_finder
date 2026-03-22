@tool
extends Control

## Lists Control nodes in the currently edited scene that customize theme locally:
## - Theme resource (inspector Theme slot)
## - theme_type_variation
## - Per-item theme_override_* (colors, constants, fonts, sizes, icons, styleboxes)
## One DFS pass per refresh; runs on scene switch or manual refresh only (not every frame).
## Overrides use paths like theme_override_<type>/<name>; use has_theme_*_override (see Control::_get_property_list).

var _editor_interface: EditorInterface

var _item_list: ItemList
var _status_label: Label
## Parallel to ItemList rows for O(1) navigation to the selected Control.
var _listed_controls: Array[Control] = []
## Caches "has any theme override" per refresh to avoid scanning property_list twice (collect + row labels).
var _override_memo: Dictionary = {}


func setup(plugin: EditorPlugin) -> void:
	_editor_interface = plugin.get_editor_interface()
	plugin.scene_changed.connect(_on_editor_scene_changed)


func _ready() -> void:
	name = "ThemeControlDock"
	custom_minimum_size = Vector2(260, 200)
	set_anchors_preset(PRESET_FULL_RECT)
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var vbox := VBoxContainer.new()
	vbox.set_anchors_preset(PRESET_FULL_RECT)
	vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(vbox)

	var toolbar := HBoxContainer.new()
	vbox.add_child(toolbar)

	var refresh_btn := Button.new()
	refresh_btn.text = "Refresh"
	refresh_btn.tooltip_text = "Rescan the edited scene (use after editing theme without switching scenes)."
	refresh_btn.pressed.connect(_on_refresh_pressed)
	toolbar.add_child(refresh_btn)

	_status_label = Label.new()
	_status_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	toolbar.add_child(_status_label)

	_item_list = ItemList.new()
	_item_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_item_list.allow_reselect = true
	_item_list.item_selected.connect(_on_item_selected)
	_item_list.item_activated.connect(_on_item_activated)
	vbox.add_child(_item_list)

	_on_editor_scene_changed(_editor_interface.get_edited_scene_root())


func _on_editor_scene_changed(scene_root: Node) -> void:
	_refresh_from_root(scene_root)


func _on_refresh_pressed() -> void:
	_refresh_from_root(_editor_interface.get_edited_scene_root())


func _refresh_from_root(scene_root: Node) -> void:
	_listed_controls.clear()
	_item_list.clear()
	_override_memo.clear()

	if scene_root == null:
		_status_label.text = "No scene is being edited."
		return

	_collect_theme_controls(scene_root, _listed_controls)

	for i in _listed_controls.size():
		var c: Control = _listed_controls[i]
		_item_list.add_item(_format_list_line(scene_root, c))

	_status_label.text = "%d Control(s) with theme / variation / overrides" % _listed_controls.size()


## DFS; appends references only to avoid large per-frame allocations.
func _collect_theme_controls(node: Node, out: Array[Control]) -> void:
	if node is Control:
		var c := node as Control
		if _control_has_custom_theme(c):
			out.append(c)
	for child in node.get_children():
		_collect_theme_controls(child, out)


func _control_has_custom_theme(c: Control) -> bool:
	# Local Theme resource set in the inspector.
	if c.theme != null:
		return true
	# Non-empty theme_type_variation uses a registered type variation.
	if not c.theme_type_variation.is_empty():
		return true
	if _has_any_theme_override_set_cached(c):
		return true
	return false


func _has_any_theme_override_set_cached(c: Control) -> bool:
	var id := c.get_instance_id()
	if _override_memo.has(id):
		return _override_memo[id]
	var v := _has_any_theme_override_set(c)
	_override_memo[id] = v
	return v


## Walks property names like theme_override_colors/font_color; uses has_theme_*_override for real overrides only.
func _has_any_theme_override_set(c: Control) -> bool:
	for p in c.get_property_list():
		if not p.has("name"):
			continue
		var pname := String(p["name"])
		if not pname.contains("/"):
			continue
		if not pname.begins_with("theme_override_"):
			continue
		var parts := pname.split("/")
		if parts.size() < 2:
			continue
		var cat: String = parts[0]
		var item: String = parts[1]
		match cat:
			"theme_override_colors":
				if c.has_theme_color_override(item):
					return true
			"theme_override_constants":
				if c.has_theme_constant_override(item):
					return true
			"theme_override_fonts":
				if c.has_theme_font_override(item):
					return true
			"theme_override_font_sizes":
				if c.has_theme_font_size_override(item):
					return true
			"theme_override_icons":
				if c.has_theme_icon_override(item):
					return true
			"theme_override_styles":
				if c.has_theme_stylebox_override(item):
					return true
			_:
				pass
	return false


func _format_list_line(scene_root: Node, c: Control) -> String:
	var rel: String
	if c == scene_root:
		rel = str(scene_root.name) + " (scene root)"
	else:
		rel = str(scene_root.get_path_to(c))
	var bits: Array[String] = []
	if c.theme != null:
		bits.append("Theme")
	if not c.theme_type_variation.is_empty():
		bits.append("variation:" + c.theme_type_variation)
	if _has_any_theme_override_set_cached(c):
		bits.append("overrides")
	var tag := ""
	if bits.size() > 0:
		tag = " [" + _comma_join(bits) + "]"
	return rel + tag


## Portable comma join (avoids String.join differences across Godot versions).
func _comma_join(parts: Array[String]) -> String:
	var s := ""
	for i in parts.size():
		if i > 0:
			s += ", "
		s += parts[i]
	return s


func _on_item_selected(index: int) -> void:
	_navigate_to_index(index)


func _on_item_activated(index: int) -> void:
	_navigate_to_index(index)


func _navigate_to_index(index: int) -> void:
	if index < 0 or index >= _listed_controls.size():
		return
	var target: Control = _listed_controls[index]
	# Select in the scene tree and focus the inspector for further theme edits.
	_editor_interface.get_selection().clear()
	_editor_interface.get_selection().add_node(target)
	_editor_interface.edit_node(target)
