class_name UserProfile
extends Resource

const PROPERTY_ALIAS : String = "alias"

## Profile human-readable alias.
@export var alias : String

func update(property_name : String, value : Variant) -> bool:
	if property_name == PROPERTY_ALIAS:
		var converted : String = value as String
		assert(converted)
		alias = converted
		return true
	return false
