## Default roadmap: one wavy path of levels going down.
class_name DefaultGenerator extends RoadmapGenerator


#region constants

const NODE_PADDING = 5
const NODE_WAVE_AMPLITUDE = 2

#endregion


#region public

func generate_plan(depth: int, level_types: Array[LevelType]) -> RoadmapPlan:
	if level_types.is_empty():
		push_error("Unable to generate a roadmap plan without level types")
		return RoadmapPlan.new()

	var plan = RoadmapPlan.new()
	var parent = plan.place(-1, 0, level_types[0], Vector2i.ZERO)
	var direction = 1

	for d in range(1, depth + 1):
		var position = Vector2i(
			clampi(direction * NODE_WAVE_AMPLITUDE + randi_range(2, 10), 1, 14),
			d * NODE_PADDING
		)
		var level_type = level_types[min(d, level_types.size() - 1)]
		parent = plan.place(parent.index, d, level_type, position)
		direction = -direction

	return plan

#endregion