## Owns roadmap generation and level node state changes.
extends Node


#region signals

## A node on the map changed its state: snapshot of that node.
signal node_state_changed(snapshot: LevelTree.LevelNode.Snapshot)

#endregion


#region public

## Builds a new roadmap entity and fills it using a generator plan.
func generate(generation_info: RoadmapGenerationInfo) -> Roadmap:
	var roadmap = Roadmap.of(generation_info.roadmap_type)
	var level_types = roadmap.get_level_type_pool().take(generation_info.roadmap_depth + 1)
	var plan = generation_info.roadmap_generator.generate_plan(
		generation_info.roadmap_depth,
		level_types
	)
	_apply_plan(roadmap, plan)
	return roadmap


func find_level_by_node_id(roadmap: Roadmap, node_id: int) -> Level:
	var root = roadmap.get_level_tree().get_root()
	return _find_level_by_id(root, node_id)


## Marks the level node passed and unlocks its children.
func mark_level_passed(roadmap: Roadmap, level: Level) -> void:
	var root = roadmap.get_level_tree().get_root()
	var node = _find_level_node(root, level)
	if !node:
		push_error("LevelTree has no node for level: ", level)
		return

	for changed in node.pass_():
		node_state_changed.emit(changed.get_snapshot())

#endregion


#region private

func _apply_plan(roadmap: Roadmap, plan: RoadmapPlan) -> void:
	var tree = roadmap.get_level_tree()
	var nodes_by_index: Array[LevelTree.LevelNode] = []

	for placement in plan.placements:
		var level = Level.of(placement.tier, placement.level_type)
		var position = roadmap.tilemap_to_global(placement.tile_position)

		if placement.parent_index < 0:
			nodes_by_index.append(tree.create_root(level, position))
		else:
			var parent = nodes_by_index[placement.parent_index]
			nodes_by_index.append(parent.create_child(level, position))

func _find_level_by_id(node: LevelTree.LevelNode, node_id: int) -> Level:
	if node == null:
		return null

	if node.get_instance_id() == node_id:
		return node.get_level()

	for child in node.get_children():
		var found = _find_level_by_id(child, node_id)
		if found:
			return found

	return null

func _find_level_node(node: LevelTree.LevelNode, level: Level) -> LevelTree.LevelNode:
	if node == null:
		return null

	if node.get_level() == level:
		return node

	for child in node.get_children():
		var found = _find_level_node(child, level)
		if found:
			return found

	return null

#endregion