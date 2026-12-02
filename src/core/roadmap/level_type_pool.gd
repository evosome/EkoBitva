class_name LevelTypePool extends Resource


#region fields

var _pool: Array[LevelType]

@export var _level_types: Array[LevelType]

#endregion


#region public

func get_next() -> LevelType:

	if _pool.size() == 0:
		_fill_and_shuffle()

	return _pool.pop_front()


## Takes up to `amount` level types from the pool at once.
func take(amount: int) -> Array[LevelType]:
	var taken: Array[LevelType] = []
	for i in amount:
		var next = get_next()
		if next == null:
			break
		taken.append(next)
	return taken

#endregion


#region private

func _fill_and_shuffle() -> void:
	for type in _level_types:
		_pool.append(type)
	_level_types.shuffle()

#endregion
