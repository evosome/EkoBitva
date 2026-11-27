## Presenter of the battle screen. It contains no battle rules at all:
## `BattleSystem` decides what happens, this screen only mirrors snapshots
## into passive views, owns the answer countdown and forwards the player
## answer back to the system as a command.
class_name BattleScreen extends Screen


#region constants

const CHARACTER_VIEW_SCENE = preload("res://scenes/characters/character.tscn")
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

#endregion


#region screen

func on_enter(ctx) -> void:
	_navigation = ctx.navigation
	_config = ctx.config
	_level_node_id = ctx.level_node_id

	var snapshot = BattleSystem.start_attempt_for_node(_level_node_id)
	if !snapshot:
		push_error("Battle screen was entered without a startable level")
		return

	_setup_arena_view(snapshot)
	_setup_round_path(snapshot)
	_setup_treasure_bag()
	_connect_battle()

	BattleSystem.begin()


func on_exit() -> void:
	_disconnect_battle()
	_stop_countdown()
	_free_views()

	if !_over:
		BattleSystem.abandon()

#endregion


#region private (setup)

func _setup_arena_view(attempt: LevelAttempt.Snapshot) -> void:
	_arena_view = _instantiate_arena(attempt.arena_scene)
	_battle_viewport_container.add_child(_arena_view)

	_player_view = CHARACTER_VIEW_SCENE.instantiate() as CharacterView
	_player_view.apply(attempt.player)
	_arena_view.spawn_player(_player_view)


func _instantiate_arena(scene: PackedScene) -> ArenaView:
	var arena = scene.instantiate() as ArenaView if scene else null
	if !arena:
		arena = ARENA_VIEW_SCENE.instantiate() as ArenaView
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
	_round_path_ui.set_indicator_state(
		&"round_%d" % round.index,
		RoundIndicatorViewData.State.CURRENT
	)

	_enemy_view = CHARACTER_VIEW_SCENE.instantiate() as CharacterView
	_enemy_view.apply(round.enemy)
	_arena_view.spawn_enemy(_enemy_view)


func _on_question_presented(question: Question.Snapshot, number: int) -> void:
	_presenting_result = false
	_question_layer.show_question(ViewDataFactory.question(question, number))
	_start_countdown(question.timeout)


func _on_answer_resolved(result: AnswerResult) -> void:
	_stop_countdown()
	_presenting_result = true
	_question_layer.show_result(ViewDataFactory.answer_result(result))

	await get_tree().create_timer(RESULT_PRESENT_SECONDS).timeout
	if !is_inside_tree():
		return

	BattleSystem.presentation_finished()


func _on_damage_applied(target: AnswerOutcomeRule.Target, _amount: int, snapshot: Character.Snapshot) -> void:
	if target == AnswerOutcomeRule.Target.ENEMY and _enemy_view:
		_enemy_view.apply(snapshot)
	elif target == AnswerOutcomeRule.Target.PLAYER and _player_view:
		_player_view.apply(snapshot)


func _on_treasure_gained(treasure: Treasure.Snapshot) -> void:
	_gold_total += treasure.gold
	_treasure_bag_ui.set_gold(_gold_total)
	_treasure_bag_ui.add_items(ViewDataFactory.treasure_items(treasure))


func _on_round_passed(index: int) -> void:
	_round_path_ui.set_indicator_state(
		&"round_%d" % index,
		RoundIndicatorViewData.State.PASSED
	)


func _on_answer_chosen(variant_idx: int) -> void:
	if _presenting_result:
		return
	_stop_countdown()
	BattleSystem.submit_answer(variant_idx)


func _on_countdown_ticked(seconds: int) -> void:
	_question_layer.set_countdown(seconds)


func _on_countdown_timeout() -> void:
	if _presenting_result:
		return
	BattleSystem.submit_answer(-1)


func _on_attempt_over(result: LevelResult) -> void:
	_over = true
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