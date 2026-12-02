## Pure rule: which enemy type the round sends into the arena.
class_name EnemyPickRule extends RefCounted


#region static

static func pick(round_type: RoundType, fallback: CharacterType) -> CharacterType:
	var possible = round_type.possible_enemy_types
	if possible.is_empty():
		return fallback
	return possible.pick_random()

#endregion