## Fixed-size grid of accessories owned by the player.
class_name Inventory extends RefCounted


#region constants

const DEFAULT_SIZE = 128

#endregion


#region fields

var _size: int
var _item_array: Array[Accessory]
var _space_remaining: int

#endregion


#region builtins

func _init(size: int = DEFAULT_SIZE) -> void:
	_item_array = []
	_item_array.resize(size)
	_item_array.fill(null)
	_size = size
	_space_remaining = size

#endregion


#region getters

func get_size() -> int:
	return _size

func is_full() -> bool:
	return _space_remaining == 0

func get_all() -> Array[Accessory]:
	return _item_array

#endregion


#region public

## Puts the accessory into the first free slot.
## Returns the slot index or `-1` when there is no space left.
func push(accessory: Accessory) -> int:
	var first_empty_index = _find_first_empty()
	if first_empty_index == -1:
		return -1

	_set_at(first_empty_index, accessory)
	return first_empty_index


## Puts the accessory into a concrete slot.
func add_at(accessory: Accessory, index: int) -> bool:
	if !_can_add_at(index):
		return false

	_set_at(index, accessory)
	return true


func pop_at(index: int) -> Accessory:
	var item = _item_array[index]
	if item:
		_remove_at(index)
	return item


func get_snapshot() -> Snapshot:
	return Snapshot.new(_size, _build_items_snapshots())

#endregion


#region private

func _can_add_at(index: int) -> bool:
	var item = _item_array[index]
	return item == null

func _set_at(index: int, accessory: Accessory) -> void:
	_item_array[index] = accessory
	_space_remaining -= 1

func _remove_at(index: int) -> void:
	_item_array[index] = null
	_space_remaining += 1

func _find_first_empty() -> int:
	var index = 0

	while index < _size && !_can_add_at(index):
		index += 1

	if index == _size:
		index = -1

	return index

func _build_items_snapshots() -> Array[Accessory.Snapshot]:
	var items: Array[Accessory.Snapshot] = []
	items.resize(_size)
	for index in _size:
		var accessory = _item_array[index]
		items[index] = accessory.get_snapshot() if accessory else null
	return items

#endregion


#region inner classes

class Snapshot extends RefCounted:
	var size: int
	var items: Array[Accessory.Snapshot]

	func _init(size: int, items: Array[Accessory.Snapshot]) -> void:
		self.size = size
		self.items = items

#endregion