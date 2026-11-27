## A concrete level on the roadmap: a level type at some tier.
class_name Level extends RefCounted


#region fields

var _type: LevelType
var _tier: int

#endregion


#region builtins

func _init(type: LevelType, tier: int) -> void:
	_type = type
	_tier = tier


func _to_string() -> String:
	return "Level(tier={tier}, type={type})".format({
		tier = _tier,
		type = _type.resource_path
	})

#endregion


#region getters

func get_type() -> LevelType:
	return _type

func get_tier() -> int:
	return _tier

#endregion


#region static

static func of(tier: int, type: LevelType) -> Level:
	return Level.new(type, tier)

#endregion