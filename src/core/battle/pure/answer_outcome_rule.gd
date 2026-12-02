## Pure rule: who gets punished for the given answer result.
class_name AnswerOutcomeRule extends RefCounted


#region enums

enum Target {
	ENEMY,
	PLAYER,
}

#endregion


#region static

static func resolve_target(result: AnswerResult) -> Target:
	return Target.ENEMY if result.is_correct() else Target.PLAYER

#endregion