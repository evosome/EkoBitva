## Pure rule: rolling gold and accessories for a finished round.
class_name TreasureRollRule extends RefCounted


#region constants

## Amount of accessory rolls inside one treasure
const MIN_LOOT_AMOUNT = 0
const MAX_LOOT_AMOUNT = 2

## How far above the round tier a rolled item quality may reach
const MAX_TIER_DRIFT = 2

#endregion


#region static

static func roll(round_type: RoundType, tier: int) -> Treasure:
	var items: Array[Accessory] = []

	var possible_loot = round_type.possible_loot
	if possible_loot.is_empty():
		return Treasure.new(round_type.base_gold, items)

	for i in range(randi_range(MIN_LOOT_AMOUNT, MAX_LOOT_AMOUNT)):
		var loot_type = possible_loot.pick_random()
		items.append(
			Accessory
			.random_of(loot_type)
			.range_tier(tier, tier + MAX_TIER_DRIFT)
			.include_rarity(Accessory.ALL_RARITIES)
			.include_quality(Accessory.ALL_QUALITIES)
			.build()
		)

	return Treasure.new(round_type.base_gold, items)

#endregion