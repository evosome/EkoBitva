## Accumulates treasures over a level attempt: all gold and items
## the player has won so far. Announcing is the systems' job.
class_name TreasureBag extends RefCounted


#region fields

var _items: Array[Accessory] = []
var _total_gold: int = 0

#endregion


#region getters

func get_items() -> Array[Accessory]:
	return _items

func get_total_gold() -> int:
	return _total_gold


func get_snapshot() -> Snapshot:
	return Snapshot.of(self)

#endregion


#region public

func add(treasure: Treasure) -> void:
	_items.append_array(treasure.get_items())
	_total_gold += treasure.get_gold()

#endregion


#region inner classes

class Snapshot extends RefCounted:
	var total_gold: int
	var items: Array[Accessory.Snapshot] = []

	static func of(bag: TreasureBag) -> Snapshot:
		var snapshot = Snapshot.new()
		snapshot.total_gold = bag.get_total_gold()
		for item in bag.get_items():
			snapshot.items.append(item.get_snapshot())
		return snapshot

#endregion