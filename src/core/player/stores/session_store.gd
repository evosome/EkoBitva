## Single holder of the current player session (if any).
extends Node


#region fields

var _current: PlayerSession

#endregion


#region public

func add(session: PlayerSession) -> void:
	_current = session

func get_current() -> PlayerSession:
	return _current

func has_current() -> bool:
	return _current != null

func remove() -> void:
	_current = null

#endregion