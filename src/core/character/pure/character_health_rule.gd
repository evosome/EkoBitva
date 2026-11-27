## Pure rule: how the maximum health of a character depends on its tier.
class_name CharacterHealthRule extends RefCounted


#region constants

const BASE_MAX_HEALTH = 100.0
const TIER_MULTIPLIER = 0.6

## Tier zero would make any character die instantly
const MIN_TIER = 1

#endregion


#region static

static func max_health_for(tier: int) -> int:
	return int(BASE_MAX_HEALTH * TIER_MULTIPLIER * maxi(MIN_TIER, tier))

#endregion