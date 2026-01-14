@abstract class_name ProfileViewer
extends Control

## Emitted when a profile property is submitted for review.
signal property_updated(property_name : String, value : Variant)

## Callback called after profile property update emission to validate the modification
## @param property_name profile property identifier
## @param accepted <code>true</code> if the modification has been accepted
## @param value new value of the property (or the old one if not accepted)
@abstract func validate_profile_update(property_name : String, accepted : bool, value : Variant) -> void

## (Re)Initialize the UI with the user profile.
## @return <code>true</code> if the user profile is valid else <code>false</code>
@abstract func set_profile(profile : UserProfile) -> bool
