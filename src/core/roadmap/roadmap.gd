## Domain of one game world map: the level tree and the pool
## the level types were drawn from. Shares its lifetime
## with the `PlayerSession`, so it has no own store.
class_name Roadmap extends RefCounted


#region constants

const DEFAULT_TILEMAP_SIZE = 16

#endregion


#region fields

var _type: RoadmapType
var _level_tree: LevelTree
var _level_type_pool: LevelTypePool

#endregion


#region builtins

func _init(type: RoadmapType) -> void:
	_type = type
	_level_tree = LevelTree.new()
	_level_type_pool = type.level_type_pool

#endregion


#region getters

func get_type() -> RoadmapType:
	return _type

func get_level_tree() -> LevelTree:
	return _level_tree

func get_level_type_pool() -> LevelTypePool:
	return _level_type_pool

func get_tilemap_size() -> int:
	return DEFAULT_TILEMAP_SIZE

#endregion


#region public

func tilemap_to_global(coord: Vector2i) -> Vector2:
	return Vector2(coord) * DEFAULT_TILEMAP_SIZE


func get_snapshot() -> Snapshot:
	return Snapshot.new(_level_tree.get_root().get_snapshot() if _level_tree.get_root() else null)

#endregion


#region static

static func of(type: RoadmapType) -> Roadmap:
	return Roadmap.new(type)

#endregion


#region inner classes

class Snapshot extends RefCounted:
	var root: LevelTree.LevelNode.Snapshot

	func _init(root: LevelTree.LevelNode.Snapshot) -> void:
		self.root = root

#endregion