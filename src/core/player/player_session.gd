## Long-living aggregate of the player progress in one game:
## character, inventory, fishtiary, roadmap and level results.
class_name PlayerSession extends RefCounted


#region fields

var _character_type: CharacterType
var _inventory: Inventory
var _fishtiary: Fishtiary
var _roadmap: Roadmap
var _level_result_map: Dictionary[Level, LevelResult] = {}

#endregion


#region builtins

func _init(
		character_type: CharacterType,
		inventory: Inventory,
		fishtiary: Fishtiary,
		roadmap: Roadmap
) -> void:
	_character_type = character_type
	_inventory = inventory
	_fishtiary = fishtiary
	_roadmap = roadmap

#endregion


#region getters

func get_character_type() -> CharacterType:
	return _character_type

func get_inventory() -> Inventory:
	return _inventory

func get_fishtiary() -> Fishtiary:
	return _fishtiary

func get_roadmap() -> Roadmap:
	return _roadmap

func get_last_result_of(level: Level) -> LevelResult:
	return _level_result_map.get(level)

func has_level_result(level: Level) -> bool:
	return _level_result_map.has(level)

#endregion


#region public

func add_level_result(level: Level, result: LevelResult) -> void:
	_level_result_map[level] = result


func get_snapshot() -> Snapshot:
	return Snapshot.of(self)

#endregion


#region static

## Builds a brand new session with empty inventory and
## a fishtiary containing all provided fish types (locked).
static func new_game(
		character_type: CharacterType,
		fish_types: Array[FishType],
		roadmap: Roadmap
) -> PlayerSession:
	var inventory = Inventory.new()
	var fishtiary = Fishtiary.new(fish_types)
	return PlayerSession.new(character_type, inventory, fishtiary, roadmap)

#endregion


#region inner classes

class Snapshot extends RefCounted:
	var character_name: String
	var character_icon: Texture2D
	var inventory: Inventory.Snapshot
	var fishtiary: Fishtiary.Snapshot
	var roadmap: Roadmap.Snapshot

	static func of(session: PlayerSession) -> Snapshot:
		var snapshot = Snapshot.new()
		var character_type = session.get_character_type()
		snapshot.character_name = character_type.name
		snapshot.character_icon = character_type.icon
		snapshot.inventory = session.get_inventory().get_snapshot()
		snapshot.fishtiary = session.get_fishtiary().get_snapshot()
		snapshot.roadmap = session.get_roadmap().get_snapshot()
		return snapshot

#endregion