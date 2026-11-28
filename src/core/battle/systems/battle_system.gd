## Owns the level attempt lifecycle: building, rounds, questions,
## answers and loot. Every command is synchronous and emits snapshots;
## all timing (countdowns, result presentation) is the presenter's job.
extends Node


#region constants

const DEFAULT_CORRECT_ANSWER_DAMAGE = 25
const DEFAULT_WRONG_ANSWER_DAMAGE = 25

#endregion


#region signals

## A new round has been opened: snapshot of the round.
signal round_started(snapshot: Round.Snapshot)

## A question is ready to be shown to the player.
signal question_presented(snapshot: Question.Snapshot, question_number: int)

## The player has answered (or ran out of time).
signal answer_resolved(result: AnswerResult)

## Damage has been applied to one of the characters.
signal damage_applied(target: AnswerOutcomeRule.Target, amount: int, snapshot: Character.Snapshot)

## A round has been passed and its treasure collected into the bag.
signal treasure_gained(snapshot: Treasure.Snapshot)
signal round_passed(index: int)

## The attempt has ended.
signal attempt_over(result: LevelResult)

#endregion


#region fields

var correct_answer_damage := DEFAULT_CORRECT_ANSWER_DAMAGE
var wrong_answer_damage := DEFAULT_WRONG_ANSWER_DAMAGE

#endregion


#region public

## Builds the attempt for the roadmap node and stores it.
## Returns its snapshot for the presenter to render the initial view.
func start_attempt_for_node(node_id: int) -> LevelAttempt.Snapshot:
	var session = SessionStore.get_current()
	if !session:
		push_error("Unable to start an attempt: there is no player session")
		return null

	var level = RoadmapSystem.find_level_by_node_id(session.get_roadmap(), node_id)
	if !level:
		push_error("Unable to start an attempt: there is no level for node ", node_id)
		return null

	return start_attempt(level)


func start_attempt(level: Level) -> LevelAttempt.Snapshot:
	var session = SessionStore.get_current()
	if !session:
		push_error("Unable to start an attempt: there is no player session")
		return null

	var tier = level.get_tier()
	var max_health = CharacterHealthRule.max_health_for(tier)
	var player = Character.of(session.get_character_type(), tier, max_health)

	var level_type = level.get_type()
	var arena = Arena.make(level_type.arena_type, player)

	var rounds: Array[Round] = []
	var round_types = level_type.round_sequence.get_round_types() if level_type.round_sequence else []
	for round_type in round_types:
		var enemy_type = EnemyPickRule.pick(round_type, session.get_character_type())
		var enemy = Character.of(enemy_type, tier, max_health)
		rounds.append(Round.make(round_type, tier, enemy))

	var attempt = LevelAttempt.new(level, arena, player, rounds)
	BattleStore.add(attempt)
	return attempt.get_snapshot()


func snapshot() -> LevelAttempt.Snapshot:
	if !BattleStore.has_current():
		return null
	return BattleStore.get_current().get_snapshot()


## Opens the first round. Called once the presenter is ready.
func begin() -> void:
	var attempt = BattleStore.get_current()
	if !attempt:
		push_error("There is no level attempt to begin")
		return

	if attempt.get_rounds().is_empty():
		_finish(attempt, true)
		return

	_open_round(attempt)


## Resolves the answer of the current question. `variant_idx` < 0
## means the player ran out of time.
func submit_answer(variant_idx: int) -> void:
	var attempt = BattleStore.get_current()
	if !attempt:
		return

	if attempt.get_phase() != LevelAttempt.Phases.AWAITING_ANSWER:
		push_error("Unable to submit an answer: attempt phase is ", attempt.get_phase())
		return

	var round = attempt.current_round()
	var question = round.get_current_question() if round else null
	if !question:
		push_error("Unable to submit an answer: there is no current question")
		return

	var reason = AnswerResult.EndReasons.ANSWERED
	if variant_idx < 0:
		reason = AnswerResult.EndReasons.NO_ANSWER

	var result = AnswerResult.new(reason, variant_idx, question.get_type().correct_answer_index)
	attempt.accept_answer(result)
	answer_resolved.emit(result)


## Called by the presenter once the answer result has been shown.
## Convenience wrapper: resolves the outcome and advances right away.
## Presenters that animate the outcome use `resolve_outcome()` and
## `advance()` with the animation awaited in between.
func presentation_finished() -> void:
	resolve_outcome()
	advance()


## Applies the consequences of the resolved answer: computes the
## target, deals the damage and emits `damage_applied`. Stops there:
## the presenter is free to play the attack animation and only then
## calls `advance()`.
func resolve_outcome() -> void:
	var attempt = BattleStore.get_current()
	if !attempt or !attempt.has_pending_result():
		return

	var result = attempt.take_pending_result()
	var round = attempt.current_round()
	var target = AnswerOutcomeRule.resolve_target(result)
	var amount = correct_answer_damage
	if target == AnswerOutcomeRule.Target.PLAYER:
		amount = wrong_answer_damage

	var victim = round.get_enemy_character()
	if target == AnswerOutcomeRule.Target.PLAYER:
		victim = attempt.get_player_character()

	victim.take_damage(amount)
	attempt.mark_outcome_resolved()
	damage_applied.emit(target, amount, victim.get_snapshot())


## Moves the attempt to the next question, next round or to finish.
## Only valid right after `resolve_outcome()`.
func advance() -> void:
	var attempt = BattleStore.get_current()
	if !attempt or !attempt.consume_outcome_resolved():
		push_error("Unable to advance: there is no resolved outcome waiting")
		return

	var round = attempt.current_round()

	if !round.get_enemy_character().is_alive():
		_finish_round(attempt, round)
		return

	if !attempt.get_player_character().is_alive():
		_finish(attempt, false)
		return

	_present_question(attempt, round)


## Drops the current attempt without a result (player left the battle).
func abandon() -> void:
	BattleStore.remove()

#endregion


#region private

func _open_round(attempt: LevelAttempt) -> void:
	var round = attempt.begin_round()
	if !round:
		return

	round_started.emit(round.get_snapshot(attempt.get_round_index()))
	_present_question(attempt, round)

func _present_question(attempt: LevelAttempt, round: Round) -> void:
	var question = round.next_question()
	if !question:
		_finish_round(attempt, round)
		return

	attempt.mark_awaiting_answer()
	question_presented.emit(question.get_snapshot(), round.get_asked_count())

func _finish_round(attempt: LevelAttempt, round: Round) -> void:
	var treasure = LootSystem.roll_treasure(round.get_type(), round.get_tier())
	attempt.add_treasure(treasure)
	treasure_gained.emit(treasure.get_snapshot())

	round_passed.emit(attempt.get_round_index())

	if attempt.has_next_round():
		_open_round(attempt)
	else:
		_finish(attempt, true)

func _finish(attempt: LevelAttempt, is_win: bool) -> void:
	if attempt.is_over():
		return

	var result = LevelResult.of(is_win, attempt.get_treasure_bag())
	attempt.complete(result)
	BattleStore.remove()
	attempt_over.emit(result)

#endregion
