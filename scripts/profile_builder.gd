extends Node

signal move_next(selected : UserProfile)

signal move_back()

@export_file("*.tscn") var profile_viewer_scene_path : String

@export var invalid_profile_name_color : Color = Color.DARK_RED

@onready var profile_list : ItemList = $%ProfileList

@onready var new_profile_popup : PopupPanel = $%NewProfilePopup

@onready var new_profile_name : LineEdit = $%NewNameInput

@onready var profiles : Dictionary[String, UserProfile] = {}

@onready var valid_font_color : Color = new_profile_name.get_theme_color("font_color")

@onready var delete_profile_icon : Texture2D = preload("res://resources/icons/user-minus-line.png")

@onready var profile_viewer : ProfileViewer

@onready var selected_profile : UserProfile

@onready var button_next : Button = $%NavigateNext

@onready var button_previous : Button = $%NavigateBack

func _ready() -> void:
	assert(not(profile_viewer_scene_path == null or profile_viewer_scene_path.is_empty()))
	var profile_viewer_packed_scene : PackedScene = load(profile_viewer_scene_path)
	assert(profile_viewer_packed_scene and profile_viewer_packed_scene.can_instantiate())
	profile_viewer = profile_viewer_packed_scene.instantiate()
	var profile_viewer_script : Script = profile_viewer.get_script()
	while profile_viewer_script != null:
		if profile_viewer_script.get_global_name() == "ProfileViewer":
			break
		profile_viewer_script = profile_viewer_script.get_base_script()
	assert(profile_viewer_script)
	profile_viewer.property_updated.connect(_profile_property_updated)
	$%ViewerPanel.add_child(profile_viewer)

	profile_list.set_item_metadata(0, "New")
	profile_list.item_clicked.connect(_profile_list_item_selected)
	new_profile_name.text_submitted.connect(_submit_new_profile_name)
	new_profile_name.text_changed.connect(_on_new_profile_name_changed)

	button_next.pressed.connect(func () -> void : if selected_profile : move_next.emit(selected_profile))
	button_previous.pressed.connect(func () -> void: move_back.emit())

func _profile_property_updated(property_name : String, value : Variant) -> void:
	if selected_profile == null:
		profile_viewer.validate_profile_update(property_name, false, null)
	else:
		var old_name : String = selected_profile.get(UserProfile.PROPERTY_ALIAS)
		if property_name == UserProfile.PROPERTY_ALIAS:
			var n : String = value as String
			if (not n) or (n != selected_profile.alias and profiles.has(n)):
				profile_viewer.validate_profile_update(property_name, false, selected_profile.alias)
				return
		var result : bool = selected_profile.update(property_name, value)
		var v : Variant = selected_profile.get(property_name)
		profile_viewer.validate_profile_update(property_name, result, v)
		if result and property_name == UserProfile.PROPERTY_ALIAS:
			profiles.erase(old_name)
			profiles[v as String] = selected_profile
			for i : int in range(profile_list.item_count):
				if profile_list.get_item_text(i) == old_name:
					profile_list.set_item_text(i, v)
					break

func _on_new_profile_name_changed(n : String) -> void:
	new_profile_name.add_theme_color_override("font_color", invalid_profile_name_color if n in profiles else valid_font_color)

func _submit_new_profile_name(n : String) -> void:
	if n in profiles:
		return
	new_profile_popup.hide()
	var nu : UserProfile = _create_new_profile(n)
	profiles[n] = nu
	profile_list.add_item(n, delete_profile_icon)
	selected_profile = nu
	profile_viewer.set_profile(nu)
	profile_list.select(profile_list.item_count - 1)
	button_next.disabled = false
	# TODO Profile list should provide an avatar instead of a delete icon.

func _profile_list_item_selected(id : int, at_position: Vector2, _mouse_button_index: int) -> void:
	if new_profile_popup.visible:
		return
	if profile_list.get_item_metadata(id): # If there's a meta-data, it means it's the "<<New>>" item.
		selected_profile = null
		button_next.disabled = true
		profile_viewer.set_profile(null)
		new_profile_name.clear()
		new_profile_popup.show()
		new_profile_name.grab_focus()
	else:
		var region : Rect2 = profile_list.get_item_rect(id)
		var icon_region : Rect2 = Rect2(region.position, delete_profile_icon.get_size())
		if icon_region.has_point(at_position):
			pass # Delete if certain mouse button ?
		else:
			selected_profile = profiles[profile_list.get_item_text(id)]
			profile_viewer.set_profile(selected_profile)
			button_next.disabled = false

## Retrieve user profiles list.
func _retrieve_existing_profiles() -> Array[UserProfile]:
	return []

## Retrieve user profile from last session. If there's not, returns null.
func _retrieve_from_last() -> UserProfile:
	return null

## Create new base profile
func _create_new_profile(n : String) -> UserProfile:
	var nu : UserProfile = UserProfile.new()
	nu.alias = n
	return nu
