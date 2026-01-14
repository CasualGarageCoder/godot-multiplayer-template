extends Node


@onready var profile_list : ItemList = $%ProfileList

@onready var new_profile_popup : PopupPanel = $%NewProfilePopup

@onready var new_profile_name : LineEdit = $%NewNameInput

func _ready() -> void:
	profile_list.set_item_metadata(0, "New")
	profile_list.item_selected.connect(_profile_list_item_selected)

func _profile_list_item_selected(id : int) -> void:
	if new_profile_popup.visible:
		return
	if profile_list.get_item_metadata(id): # If there's a meta-data, it means it's the "<<New>>" item.
		new_profile_name.clear()
		new_profile_popup.show()
	pass
	
## Retrieve user profiles list.
func _retrieve_existing_profiles() -> Array[UserProfile]:
	return []

## Retrieve user profile from last session. If there's not, returns null.
func _retrieve_from_last() -> UserProfile:
	return null
