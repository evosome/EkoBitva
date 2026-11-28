## Presenter of the battle screen. It contains no battle rules at all:
## `BattleSystem` decides what happens, this screen only mirrors snapshots
## into passive views, owns the answer countdown and forwards the player
## answer back to the system as a command.
class_name BattleScreen extends Screen


#region constants

const ARENA_VIEW_SCENE = preload("res://scenes/arenas/common_arena.tscn")

## Seconds the player gets to see the answer result before
## the consequences are applied and the next question arrives.
const RESULT_PRESENT_SECONDS = 1.2

#endregion


#region fields

@export var _question_layer: QuestionLayerUI
@export var _battle_viewport_container: Node
@export var _round_indicator_path_container: Control
@export var _treasure_bag_container: Control

var _navigation: NavigationManager
var _config: GameConfig
var _level_node_id: int

var _countdown: CountdownTimer
var _arena_view: ArenaView
var _player_view: CharacterView
var _enemy_view: CharacterView
var _round_path_ui: RoundPathUI
var _treasure_bag_ui: TreasureBagUI

var _gold_total: int = 0
var _presenting_result: bool = false
var _over: bool = false

## Outcome of `resolve_outcome()`, recorded by the `damage_applied`
## handler and awaited by the answer sequence before `advance()`.
var _pending_visual: AttackVisual
var _pending_stage: AttackStage
var _pending_death_view: CharacterView

#endregion


#region screen

func on_enter(ctx) -> void:
	_navigation = ctx.navigation
	_config = ctx.config
	_level_node_id = ctx.level_node_id
	print_debug("[Battle] Entered for level node ", _level_node_id)

	var snapshot = BattleSystem.start_attempt_for_node(_level_node_id)
	if !snapshot:
		push_error("[Battle] Screen was entered without a startable level, node: ", _level_node_id)
		return

	_setup_arena_view(snapshot)
	if !_arena_view or !_player_view:
		push_error("[Battle] Battle views are not ready, the battle cannot be presented")
		return

	_setup_round_path(snapshot)
	_setup_treasure_bag()
	_connect_battle()

	print_debug("[Battle] Attempt started: tier ", snapshot.level_tier,
		", rounds ", snapshot.rounds.size(),
		", player ", snapshot.player.display_name)
	BattleSystem.begin()


func on_exit() -> void:
	_disconnect_battle()
	_stop_countdown()
	_free_views()

	if !_over:
		print_debug("[Battle] Exited mid-attempt, abandoning node ", _level_node_id)
		BattleSystem.abandon()
	else:
		print_debug("[Battle] Exited after the attempt was over")

#endregion


#region private (setup)

func _setup_arena_view(attempt: LevelAttempt.Snapshot) -> void:
	_arena_view = _instantiate_arena(attempt.arena_scene)
	if !_arena_view:
		return

	_battle_viewport_container.add_child(_arena_view)

	_player_view = _instantiate_character_view(attempt.player)
	if !_player_view:
		push_error("[Battle] Player view could not be created, battle cannot be presented")
		return

	_arena_view.spawn_player(_player_view)


## Character views come from the `packed_scene` of the character's
## type. A type without a proper scene is a configuration error:
## the view is not created and the caller reports it.
func _instantiate_character_view(character: Character.Snapshot) -> CharacterView:

	if !character.packed_scene:
		push_error("[Battle] Character type has no view scene: ", character.display_name)
		return null

	var view = character.packed_scene.instantiate() as CharacterView
	if !view:
		push_error("[Battle] Character view scene is not a CharacterView: ",
			character.packed_scene.resource_path)
		return null

	view.apply(character)
	return view


func _instantiate_arena(scene: PackedScene) -> ArenaView:
	var arena = scene.instantiate() as ArenaView if scene else null
	if !arena:
		push_warning("[Battle] Arena scene of the level is missing or is not an ArenaView, using the common one")
		arena = ARENA_VIEW_SCENE.instantiate() as ArenaView
	if !arena:
		push_error("[Battle] The common arena scene is not an ArenaView, check its root script")
	return arena


func _setup_round_path(attempt: LevelAttempt.Snapshot) -> void:
	_round_path_ui = RoundPathUI.make()
	_round_indicator_path_container.add_child(_round_path_ui)
	for snapshot in attempt.rounds:
		_round_path_ui.add_indicator(ViewDataFactory.round_indicator(snapshot.index, snapshot))


func _setup_treasure_bag() -> void:
	_treasure_bag_ui = TreasureBagUI.make()
	_treasure_bag_container.add_child(_treasure_bag_ui)


func _connect_battle() -> void:
	BattleSystem.round_started.connect(_on_round_started)
	BattleSystem.question_presented.connect(_on_question_presented)
	BattleSystem.answer_resolved.connect(_on_answer_resolved)
	BattleSystem.damage_applied.connect(_on_damage_applied)
	BattleSystem.treasure_gained.connect(_on_treasure_gained)
	BattleSystem.round_passed.connect(_on_round_passed)
	BattleSystem.attempt_over.connect(_on_attempt_over)
	_question_layer.answer_chosen.connect(_on_answer_chosen)


func _disconnect_battle() -> void:
	BattleSystem.round_started.disconnect(_on_round_started)
	BattleSystem.question_presented.disconnect(_on_question_presented)
	BattleSystem.answer_resolved.disconnect(_on_answer_resolved)
	BattleSystem.damage_applied.disconnect(_on_damage_applied)
	BattleSystem.treasure_gained.disconnect(_on_treasure_gained)
	BattleSystem.round_passed.disconnect(_on_round_passed)
	BattleSystem.attempt_over.disconnect(_on_attempt_over)
	_question_layer.answer_chosen.disconnect(_on_answer_chosen)


func _free_views() -> void:

	if _arena_view:
		_arena_view.queue_free()
		_arena_view = null
		_player_view = null
		_enemy_view = null

	if _round_path_ui:
		_round_path_ui.queue_free()
		_round_path_ui = null

	if _treasure_bag_ui:
		_treasure_bag_ui.queue_free()
		_treasure_bag_ui = null

	_question_layer.hide_question()
	_question_layer.reset_countdown()

#endregion


#region private (countdown)

func _start_countdown(seconds: int) -> void:
	_stop_countdown()

	if seconds <= 0:
		return

	_countdown = CountdownTimer.new(seconds, self)
	_countdown.tick.connect(_on_countdown_ticked)
	_countdown.timeout.connect(_on_countdown_timeout)
	_countdown.start()


func _stop_countdown() -> void:
	if _countdown:
		_countdown.stop()
		_countdown = null

#endregion


#region event handlers

func _on_round_started(round: Round.Snapshot) -> void:
	print_debug("[Battle] Round ", round.index, " started, enemy ", round.enemy.display_name,
		" (", round.enemy.health, "/", round.enemy.max_health, " HP)",
		" boss: ", round.is_boss)

	_round_path_ui.set_indicator_state(
		&"round_%d" % round.index,
		RoundIndicatorViewData.State.CURRENT
	)

	_enemy_view = _instantiate_character_view(round.enemy)
	if !_enemy_view:
		push_error("[Battle] Enemy view could not be created for round ", round.index)
		return

	_arena_view.spawn_enemy(_enemy_view)


func _on_question_presented(question: Question.Snapshot, number: int) -> void:
	print_debug("[Battle] Question #", number, ": ", question.title,
		" (timeout ", question.timeout, "s)")

	_presenting_result = false
	_question_layer.show_question(ViewDataFactory.question(question, number))
	_start_countdown(question.timeout)


func _on_answer_resolved(result: AnswerResult) -> void:
	print_debug("[Battle] Answer resolved: user ", result.get_user_answer_idx(),
		", correct ", result.get_correct_answer_idx(),
		", reason ", result.get_end_reason())

	_stop_countdown()
	_presenting_result = true
	_question_layer.show_result(ViewDataFactory.answer_result(result))

	await get_tree().create_timer(RESULT_PRESENT_SECONDS).timeout
	if !is_inside_tree():
		print_debug("[Battle] Sequence cancelled: screen left during the result pause")
		return

	# Consequences: damage lands on the views, the attack animation
	# plays out, the death beat follows - and only then the attempt
	# moves on (next question / round loot / finish).
	BattleSystem.resolve_outcome()

	# The answer panel covers the battle area, so it is taken away
	# for the time of the animations; the next `question_presented`
	# brings it back.
	if _pending_visual or _pending_death_view:
		_question_layer.hide_question()

	if _pending_visual:
		print_debug("[Battle] Playing attack animation (visual): ", _pending_visual.resource_path)
		await _pending_visual.play(_pending_stage)
		if !is_inside_tree():
			print_debug("[Battle] Sequence cancelled during the attack animation")
			return

	if _pending_death_view:
		print_debug("[Battle] Playing death animation")
		await _pending_death_view.play_death()
		if !is_inside_tree():
			print_debug("[Battle] Sequence cancelled during the death animation")
			return

	_clear_pending()
	BattleSystem.advance()


func _on_damage_applied(target: AnswerOutcomeRule.Target, amount: int, snapshot: Character.Snapshot) -> void:

	var victim_view = _enemy_view if target == AnswerOutcomeRule.Target.ENEMY else _player_view
	if !victim_view:
		push_error("[Battle] damage_applied has no view for target: ", target)
		return

	var attacker_view = _player_view if victim_view == _enemy_view else _enemy_view
	var was_alive = victim_view.is_alive()
	print_debug("[Battle] Damage: ", amount, " to ", snapshot.display_name,
		" (", snapshot.health, "/", snapshot.max_health, " HP left)")

	victim_view.apply(snapshot)
	_record_attack_steps(attacker_view, victim_view, amount, was_alive and !snapshot.is_alive)


## Stores what the answer sequence has to await before advancing:
## the attack choreography from the attacker's `AttackType.visual`
## and, when the victim died, its death view. A missing or foreign
## `visual` is reported but degrades to the plain state update
## (the health bar tween of `apply` is always there).
func _record_attack_steps(
		attacker_view: CharacterView,
		victim_view: CharacterView,
		amount: int,
		died: bool
	) -> void:

	_clear_pending()

	if died:
		_pending_death_view = victim_view

	if !attacker_view or !victim_view or !_arena_view:
		return

	var attacker_snapshot = attacker_view.snapshot()
	if !attacker_snapshot or !attacker_snapshot.attack_type:
		return

	var visual = attacker_snapshot.attack_type.visual
	if visual is AttackVisual:
		_pending_visual = visual
		_pending_stage = AttackStage.of(attacker_view, victim_view, _arena_view, amount)
	elif visual == null:
		push_error("Unable to play visuals for attack, because it's not set")
	else:
		push_error("Attribute `visual` on attack type is not AttackVisual-like object")


func _clear_pending() -> void:
	_pending_visual = null
	_pending_stage = null
	_pending_death_view = null


func _on_treasure_gained(treasure: Treasure.Snapshot) -> void:
	_gold_total += treasure.gold
	print_debug("[Battle] Treasure gained: ", treasure.gold, " gold, ",
		treasure.items.size(), " items (bag total: ", _gold_total, ")")
	_treasure_bag_ui.set_gold(_gold_total)
	_treasure_bag_ui.add_items(ViewDataFactory.treasure_items(treasure))


func _on_round_passed(index: int) -> void:
	print_debug("[Battle] Round ", index, " passed")
	_round_path_ui.set_indicator_state(
		&"round_%d" % index,
		RoundIndicatorViewData.State.PASSED
	)


func _on_answer_chosen(variant_idx: int) -> void:

	if _presenting_result:
		print_debug("[Battle] Ignoring a late answer tap: variant ", variant_idx)
		return

	print_debug("[Battle] Player answered with variant ", variant_idx)
	_stop_countdown()
	BattleSystem.submit_answer(variant_idx)


func _on_countdown_ticked(seconds: int) -> void:
	_question_layer.set_countdown(seconds)


func _on_countdown_timeout() -> void:

	if _presenting_result:
		return

	print_debug("[Battle] Countdown timeout, submitting an empty answer")
	BattleSystem.submit_answer(-1)


func _on_attempt_over(result: LevelResult) -> void:
	_over = true
	print_debug("[Battle] Attempt over: ", "win" if result.is_win() else "loss",
		", applying it to node ", _level_node_id)
	SessionSystem.apply_level_result(_level_node_id, result)
	_navigation.switch_to(
		"LevelSelectionScreen",
		Screen.Context.new(_navigation, _config)
	)

#endregion


#region inner classes

## Context of the battle screen carries the roadmap node id
## of the level the player has chosen.
class Context extends Screen.Context:

	var level_node_id: int

	func _init(
			navigation: NavigationManager = null,
			config: GameConfig = null,
			level_node_id: int = -1
	) -> void:
		super(navigation, config)
		self.level_node_id = level_node_id

#endregion
