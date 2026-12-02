## Ephemeral context of a single attack animation: everything the
## `AttackVisual` may touch, passed explicitly instead of being looked
## up. Built by `BattleScreen` on `damage_applied` and dropped together
## with the running coroutine. Visuals must never store it.
class_name AttackStage extends RefCounted


#region fields

var attacker: CharacterView
var target: CharacterView
var arena: ArenaView
var camera: Camera2D
var amount: int
var tree: SceneTree

#endregion


#region static

static func of(attacker: CharacterView, target: CharacterView, arena: ArenaView, amount: int) -> AttackStage:
	var stage = AttackStage.new()
	stage.attacker = attacker
	stage.target = target
	stage.arena = arena
	stage.camera = arena.get_camera()
	stage.amount = amount
	stage.tree = arena.get_tree()
	return stage

#endregion


#region public

## Waits `seconds` of real time. Returns false when the battle view
## has gone away meanwhile - the visual must stop its choreography
## as soon as it sees false.
func delay(seconds: float) -> bool:

	if !tree:
		return false

	await tree.create_timer(seconds).timeout
	return _views_alive()


func is_over() -> bool:
	return !_views_alive()


func damage_text() -> String:
	return "-%d" % amount

#endregion


#region private

func _views_alive() -> bool:

	if arena == null or !is_instance_valid(arena) or arena.is_queued_for_deletion():
		return false

	if attacker == null or !is_instance_valid(attacker) or attacker.is_queued_for_deletion():
		return false

	if target == null or !is_instance_valid(target) or target.is_queued_for_deletion():
		return false

	return true

#endregion
