## Pure data: where the levels of a roadmap should be placed.
## Generators produce it, `RoadmapSystem` applies it to the entity.
class_name RoadmapPlan extends RefCounted


#region fields

var placements: Array[NodePlacement] = []

#endregion


#region public

func place(parent_index: int, tier: int, level_type: LevelType, tile_position: Vector2i) -> NodePlacement:
	var placement = NodePlacement.new(placements.size(), parent_index, tier, level_type, tile_position)
	placements.append(placement)
	return placement

#endregion


#region inner classes

class NodePlacement extends RefCounted:
	var index: int
	var parent_index: int
	var tier: int
	var level_type: LevelType
	var tile_position: Vector2i

	func _init(index: int, parent_index: int, tier: int, level_type: LevelType, tile_position: Vector2i) -> void:
		self.index = index
		self.parent_index = parent_index
		self.tier = tier
		self.level_type = level_type
		self.tile_position = tile_position

#endregion