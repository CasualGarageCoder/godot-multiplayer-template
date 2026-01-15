extends ProfileViewer

@export var invalid_value_font_color : Color = Color.DARK_RED

@onready var profile : UserProfile = null

@onready var normal_font_color : Color

@onready var alias_editor : LineEdit = $AliasEdit

func _ready() -> void:
	alias_editor.text_changed.connect(_change_alias)
	normal_font_color = alias_editor.get_theme_color("font_color")

func _change_alias(n : String) -> void:
	property_updated.emit(UserProfile.PROPERTY_ALIAS, n)

func validate_profile_update(property_name : String, accepted : bool, _value : Variant) -> void:
	match property_name:
		UserProfile.PROPERTY_ALIAS:
			alias_editor.add_theme_color_override("font_color", normal_font_color if accepted else invalid_value_font_color)

func set_profile(p : UserProfile) -> bool:
	alias_editor.editable = p != null
	if p:
		profile = p
		alias_editor.text = profile.alias
		alias_editor.add_theme_color_override("font_color", normal_font_color)
		return true
	else:
		alias_editor.clear()
		return false
