## Tree of level nodes of a roadmap: parent-child unlock dependencies.
class_name LevelTree extends RefCounted


#region enums

enum NodeStates {
	LOCKED,
	UNLOCKED,
	PASSED
}

#endregion


#region fields

var _root: LevelNode = null

#endregion


#region getters

func get_root() -> LevelNode:
	return _root

#endregion


#region public

func create_root(level: Level, position: Vector2) -> LevelNode:
	if _root:
		push_error("Root of level tree is already existing!")
		return _root

	var root = LevelNode.new(self, level, position)
	_root = root
	root.unlock()
	return root

#endregion


#region inner classes

class LevelNode extends RefCounted:

	var _tree: LevelTree
	var _position: Vector2
	var _state: NodeStates = NodeStates.LOCKED
	var _level: Level
	var _parent: LevelNode
	var _children: Array[LevelNode] = []

	func _init(tree: LevelTree, level: Level, position: Vector2, parent: LevelNode = null) -> void:
		_tree = tree
		_position = position
		_level = level
		_parent = parent

	func get_level() -> Level:
		return _level

	func get_position() -> Vector2:
		return _position

	func get_state() -> NodeStates:
		return _state

	func get_parent() -> LevelNode:
		return _parent

	func get_children() -> Array[LevelNode]:
		return _children

	func is_unlocked() -> bool:
		return _state == NodeStates.UNLOCKED

	func create_child(level: Level, position: Vector2) -> LevelNode:
		var new_node = LevelNode.new(_tree, level, position, self)
		_children.append(new_node)
		return new_node

	## Unlocks the node if its parent allows it.
	## Returns `true` when the state actually changed.
	func unlock() -> bool:
		if _parent && _parent.get_state() == NodeStates.LOCKED:
			return false
		if _state != NodeStates.LOCKED:
			return false

		_state = NodeStates.UNLOCKED
		return true

	## Marks the node passed and unlocks its children.
	## Returns every node whose state has changed (self first).
	func pass_() -> Array[LevelNode]:
		if _parent && _parent.get_state() == NodeStates.LOCKED:
			return []

		_state = NodeStates.PASSED
		var changed: Array[LevelNode] = [self]
		for child in _children:
			if child.unlock():
				changed.append(child)
		return changed


	func get_snapshot() -> Snapshot:
		return Snapshot.of(self)

	## Recursive immutable view of the node subtree for presenters.
	class Snapshot extends RefCounted:
		var node_id: int
		var position: Vector2
		var state: int
		var icon: Texture2D
		var children: Array[Snapshot] = []

		static func of(node: LevelNode) -> Snapshot:
			var snapshot = Snapshot.new()
			snapshot.node_id = node.get_instance_id()
			snapshot.position = node.get_position()
			snapshot.state = node.get_state()
			snapshot.icon = node.get_level().get_type().roadmap_icon
			for child in node.get_children():
				snapshot.children.append(Snapshot.of(child))
			return snapshot

#endregion