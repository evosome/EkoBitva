## Passive view of the battle place: places character views
## at the spawnpoints. Attach to `scenes/arenas/*.tscn`.
class_name ArenaView extends Node2D


#region fields

var _player_view: CharacterView
var _enemy_view: CharacterView

@export var _player_spawnpoint: Node2D
@export var _enemy_spawnpoint: Node2D
@export var _characters_container: Node

#endregion


#region public

func spawn_player(view: CharacterView) -> void:
	_player_view = view
	view.position = _player_spawnpoint.position
	_characters_container.add_child(view)


## Replaces the enemy view with a fresh one (new round enemy).
func spawn_enemy(view: CharacterView) -> void:

	if _enemy_view:
		_enemy_view.queue_free()

	_enemy_view = view
	view.position = _enemy_spawnpoint.position
	_characters_container.add_child(view)

#endregion