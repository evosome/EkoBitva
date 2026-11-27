## Passive view of one battle character: shows the snapshot state
## pushed by the presenter. Attach to `scenes/characters/character.tscn`.
class_name CharacterView extends Node2D


#region fields

var _snapshot: Character.Snapshot

@export var _icon: AnimatedSprite2D
@export var _health_bar: ProgressBar
@export var _name_label: Label

#endregion


#region public

func apply(snapshot: Character.Snapshot) -> void:
	_snapshot = snapshot

	#if _icon and snapshot.icon:
		#_icon.texture = snapshot.icon

	if _health_bar:
		_health_bar.max_value = snapshot.max_health
		_health_bar.value = snapshot.health

	if _name_label:
		_name_label.text = snapshot.display_name


func is_alive() -> bool:
	return _snapshot != null and _snapshot.is_alive

func snapshot() -> Character.Snapshot:
	return _snapshot

#endregion
