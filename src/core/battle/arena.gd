## Domain record of the battle place: which characters face each other
## right now. Visual spawning (spawnpoints, background) lives in the
## `ArenaView` - the arena itself is node-free.
class_name Arena extends RefCounted


#region fields

var _type: ArenaType
var _player_character: Character
var _enemy_character: Character
var _is_purged: bool = false

#endregion


#region builtins

func _init(type: ArenaType, player_character: Character) -> void:
	_type = type
	_player_character = player_character

#endregion


#region getters

func get_type() -> ArenaType:
	return _type

func get_player_character() -> Character:
	return _player_character

func get_enemy_character() -> Character:
	return _enemy_character

func is_purged() -> bool:
	return _is_purged

#endregion


#region public

## Replaces the current enemy with a new one (every round
## sends its own enemy into the arena).
func set_enemy_character(enemy_character: Character) -> void:
	_enemy_character = enemy_character

func mark_purged() -> void:
	_is_purged = true


func get_snapshot() -> Snapshot:
	return Snapshot.of(self)

#endregion


#region static

static func make(type: ArenaType, player_character: Character) -> Arena:
	return Arena.new(type, player_character)

#endregion


#region inner classes

class Snapshot extends RefCounted:
	var player: Character.Snapshot
	var enemy: Character.Snapshot
	var is_purged: bool

	static func of(arena: Arena) -> Snapshot:
		var snapshot = Snapshot.new()
		snapshot.player = arena.get_player_character().get_snapshot()
		snapshot.enemy = arena.get_enemy_character().get_snapshot() if arena.get_enemy_character() else null
		snapshot.is_purged = arena.is_purged()
		return snapshot

#endregion
