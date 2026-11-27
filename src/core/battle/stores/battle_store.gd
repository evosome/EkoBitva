## Single holder of the current level attempt (if any).
extends Node


#region fields

var _current: LevelAttempt

#endregion


#region public

func add(attempt: LevelAttempt) -> void:
	_current = attempt

func get_current() -> LevelAttempt:
	return _current

func has_current() -> bool:
	return _current != null

func remove() -> void:
	_current = null

#endregion