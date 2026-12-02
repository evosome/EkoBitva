## Owns the player session lifecycle and applying level results.
extends Node


#region signals

## A brand new session has been created: snapshot of it.
signal session_started(snapshot: PlayerSession.Snapshot)

## Loot and progress of a finished attempt have been applied.
signal level_result_applied(level: Level, result: LevelResult)

## A fishtiary entry has just been unlocked: snapshot of it.
signal fishtiary_entry_unlocked(snapshot: Fishtiary.Entry.Snapshot)

#endregion


#region public

func start_new_game(
		character_type: CharacterType,
		fish_types: Array[FishType],
		generation_info: RoadmapGenerationInfo
) -> void:
	var roadmap = RoadmapSystem.generate(generation_info)
	var session = PlayerSession.new_game(character_type, fish_types, roadmap)
	SessionStore.add(session)
	session_started.emit(session.get_snapshot())


func snapshot() -> PlayerSession.Snapshot:
	var session = SessionStore.get_current()
	return session.get_snapshot() if session else null


## Moves the attempt loot into the inventory, unlocks fishtiary
## entries and the passed level node on the map.
func apply_level_result(node_id: int, result: LevelResult) -> void:
	var session = SessionStore.get_current()
	if !session:
		push_error("Unable to apply level result: there is no active session")
		return

	LootSystem.claim_treasure_bag(session.get_inventory(), result.get_final_treasure_bag())

	for fish_type in result.get_unlocked_fishes():
		var entry = session.get_fishtiary().unlock_entry(fish_type)
		if entry:
			fishtiary_entry_unlocked.emit(entry.get_snapshot())

	var is_win = result.is_win()
	var level = RoadmapSystem.find_level_by_node_id(session.get_roadmap(), node_id)
	session.add_level_result(level, result)
	
	if level and is_win:
		RoadmapSystem.mark_level_passed(session.get_roadmap(), level)

	level_result_applied.emit(level, result)

#endregion