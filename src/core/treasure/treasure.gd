## A single reward drop: gold plus rolled accessories.
class_name Treasure extends RefCounted


#region fields

var _gold: int = 0
var _items: Array[Accessory]

#endregion


#region builtins

func _init(gold: int, items: Array[Accessory]) -> void:
	_gold = gold
	_items = items


func _to_string() -> String:
	return "Treasure(gold={gold}, items_amount={items_amount})".format({
		gold = _gold,
		items_amount = _items.size()
	})

#endregion


#region getters

func get_gold() -> int:
	return _gold

func get_items() -> Array[Accessory]:
	return _items


func get_snapshot() -> Snapshot:
	return Snapshot.of(self)

#endregion


#region inner classes

class Snapshot extends RefCounted:
	var gold: int
	var items: Array[Accessory.Snapshot] = []

	static func of(treasure: Treasure) -> Snapshot:
		var snapshot = Snapshot.new()
		snapshot.gold = treasure.get_gold()
		for item in treasure.get_items():
			snapshot.items.append(item.get_snapshot())
		return snapshot

#endregion