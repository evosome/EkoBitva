## Collection of all known fish with unlock progress.
class_name Fishtiary extends RefCounted


#region fields

var _entries: Dictionary[FishType, Entry] = {}

#endregion


#region builtins

func _init(fish_types: Array[FishType]) -> void:
	for fish_type in fish_types:
		_entries[fish_type] = Entry.new(fish_type)

#endregion


#region getters

func get_entry(fish_type: FishType) -> Entry:
	if not _entries.has(fish_type):
		_entries[fish_type] = Entry.new(fish_type)
	return _entries[fish_type]

func get_entries() -> Array[Entry]:
	var entries: Array[Entry]
	entries.assign(_entries.values())
	return entries

#endregion


#region public

## Unlocks the entry of the fish type. Returns the unlocked entry
## or `null` when it had been unlocked before.
func unlock_entry(fish_type: FishType) -> Entry:
	var entry = get_entry(fish_type)
	if entry.is_unlocked():
		return null

	entry._is_unlocked = true
	return entry


func get_snapshot() -> Snapshot:
	return Snapshot.of(self)

#endregion


#region inner classes

class Entry extends RefCounted:
	var _fish_type: FishType
	var _is_unlocked: bool = false

	func _init(fish_type: FishType) -> void:
		_fish_type = fish_type

	func is_unlocked() -> bool:
		return _is_unlocked

	func get_fish_type() -> FishType:
		return _fish_type

	func get_snapshot() -> Snapshot:
		return Snapshot.of(self)

	## Immutable view of a single encyclopedia entry.
	class Snapshot extends RefCounted:
		var entry_id: int
		var name: String
		var icon: Texture2D
		var is_unlocked: bool

		static func of(entry: Entry) -> Snapshot:
			var snapshot = Snapshot.new()
			var type = entry.get_fish_type()
			snapshot.entry_id = type.get_instance_id()
			snapshot.name = type.name
			snapshot.icon = type.icon
			snapshot.is_unlocked = entry.is_unlocked()
			return snapshot


class Snapshot extends RefCounted:
	var entries: Array[Entry.Snapshot] = []

	static func of(fishtiary: Fishtiary) -> Snapshot:
		var snapshot = Snapshot.new()
		for entry in fishtiary.get_entries():
			snapshot.entries.append(entry.get_snapshot())
		return snapshot

#endregion