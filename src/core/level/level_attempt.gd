## Aggregate of one playthrough of a level: the arena, the player,
## all rounds and the treasure collected. Holds the battle phase so
## `BattleSystem` stays stateless - the attempt is the state holder.
class_name LevelAttempt extends RefCounted


#region enums

enum Phases {
	## Created, but the first round is not opened yet
	PREPARING,
	## A question is on screen, waiting for the answer
	AWAITING_ANSWER,
	## The answer is resolved and being shown to the player
	SHOWING_RESULT,
	## The attempt has ended, the result is stored
	FINISHED,
}

#endregion


#region fields

var _level: Level
var _arena: Arena
var _player_character: Character
var _rounds: Array[Round] = []
var _round_index: int = -1
var _treasure_bag: TreasureBag

var _phase: Phases = Phases.PREPARING
var _pending_result: AnswerResult
var _outcome_resolved: bool = false
var _level_result: LevelResult

#endregion


#region builtins

func _init(
		level: Level,
		arena: Arena,
		player_character: Character,
		rounds: Array[Round]
) -> void:
	_level = level
	_arena = arena
	_player_character = player_character
	_rounds = rounds
	_treasure_bag = TreasureBag.new()

#endregion


#region getters

func get_level() -> Level:
	return _level

func get_arena() -> Arena:
	return _arena

func get_player_character() -> Character:
	return _player_character

func get_rounds() -> Array[Round]:
	return _rounds

func get_round_index() -> int:
	return _round_index

func get_phase() -> Phases:
	return _phase

func get_treasure_bag() -> TreasureBag:
	return _treasure_bag

func get_level_result() -> LevelResult:
	return _level_result

func current_round() -> Round:
	if _round_index < 0 or _round_index >= _rounds.size():
		return null
	return _rounds[_round_index]

func has_next_round() -> bool:
	return _round_index + 1 < _rounds.size()

func is_over() -> bool:
	return _phase == Phases.FINISHED

func has_pending_result() -> bool:
	return _pending_result != null

func pending_result() -> AnswerResult:
	return _pending_result

#endregion


#region public

## Opens the next round and puts its enemy into the arena.
func begin_round() -> Round:
	if is_over():
		push_error("Unable to begin a round of a finished attempt")
		return null
	if !has_next_round():
		push_error("There is no next round in the attempt")
		return null

	_round_index += 1
	var round = current_round()
	_arena.set_enemy_character(round.get_enemy_character())
	_phase = Phases.AWAITING_ANSWER
	return round


## Stores the resolved answer. Only possible while waiting for it.
func accept_answer(result: AnswerResult) -> bool:
	if _phase != Phases.AWAITING_ANSWER:
		push_error("Unable to accept an answer: attempt phase is ", _phase)
		return false

	_pending_result = result
	_phase = Phases.SHOWING_RESULT
	return true


## Consumes the stored answer once the presenter asks for its
## consequences. The phase stays `SHOWING_RESULT` until a fresh
## question is actually shown, so no answer can slip in between
## the outcome resolution and the presentation advance.
func take_pending_result() -> AnswerResult:
	var result = _pending_result
	_pending_result = null
	return result


## Marks that the consequences of the consumed answer (damage)
## have been applied; `consume_outcome_resolved` guards the advance.
func mark_outcome_resolved() -> void:
	_outcome_resolved = true


## Returns true exactly once per resolved outcome.
func consume_outcome_resolved() -> bool:
	var resolved = _outcome_resolved
	_outcome_resolved = false
	return resolved


## Puts the attempt back to waiting once the next question is shown.
func mark_awaiting_answer() -> void:
	if !is_over():
		_phase = Phases.AWAITING_ANSWER


func add_treasure(treasure: Treasure) -> void:
	_treasure_bag.add(treasure)


## Locks the attempt with its final result.
func complete(result: LevelResult) -> void:
	if is_over():
		return
	_level_result = result
	_phase = Phases.FINISHED


func get_snapshot() -> Snapshot:
	return Snapshot.of(self)

#endregion


#region inner classes

class Snapshot extends RefCounted:
	var level_tier: int
	var arena_scene: PackedScene
	var player: Character.Snapshot
	var enemy: Character.Snapshot
	var rounds: Array[Round.Snapshot] = []
	var round_index: int
	var phase: int
	var gold: int
	var items_amount: int

	static func of(attempt: LevelAttempt) -> Snapshot:
		var snapshot = Snapshot.new()
		snapshot.level_tier = attempt.get_level().get_tier()
		var arena_type = attempt.get_arena().get_type()
		snapshot.arena_scene = arena_type.packed_scene if arena_type else null
		snapshot.player = attempt.get_player_character().get_snapshot()
		snapshot.round_index = attempt.get_round_index()
		snapshot.phase = attempt.get_phase()
		snapshot.gold = attempt.get_treasure_bag().get_total_gold()
		snapshot.items_amount = attempt.get_treasure_bag().get_items().size()

		var enemy = attempt.get_arena().get_enemy_character()
		snapshot.enemy = enemy.get_snapshot() if enemy else null

		for index in attempt.get_rounds().size():
			snapshot.rounds.append(attempt.get_rounds()[index].get_snapshot(index))

		return snapshot

#endregion