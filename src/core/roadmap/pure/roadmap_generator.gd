## Pure contract: produce a placement plan for a new roadmap.
@abstract
class_name RoadmapGenerator extends Resource


#region public

@abstract
func generate_plan(depth: int, level_types: Array[LevelType]) -> RoadmapPlan

#endregion