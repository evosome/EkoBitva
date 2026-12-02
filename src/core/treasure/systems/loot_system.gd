## Owns everything about rewards: rolling treasures and
## moving them into the player inventory.
extends Node


#region signals

## A bag of loot has been added into the inventory: snapshot of it.
signal inventory_changed(snapshot: Inventory.Snapshot)

#endregion


#region public

## Rolls the treasure for a finished round.
func roll_treasure(round_type: RoundType, tier: int) -> Treasure:
	return TreasureRollRule.roll(round_type, tier)


## Empties the treasure bag of a finished attempt into the inventory.
func claim_treasure_bag(inventory: Inventory, treasure_bag: TreasureBag) -> void:
	if !treasure_bag:
		return

	for item in treasure_bag.get_items():
		inventory.push(item)

	inventory_changed.emit(inventory.get_snapshot())

#endregion