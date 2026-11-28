## Passive view of the battle place: places character views
## at the spawnpoints and provides arena-level instruments
## (`shake`, `fx_bullet`) for attack visuals. Attach to `scenes/arenas/*.tscn`.
class_name ArenaView extends Node2D


#region fields

var _player_view: CharacterView
var _enemy_view: CharacterView

var _shake_origin := Vector2.INF
var _shake_tween: Tween

@export var _player_spawnpoint: Node2D
@export var _enemy_spawnpoint: Node2D
@export var _characters_container: Node
@export var _camera: Camera2D

#endregion


#region public (spawning)

func spawn_player(view: CharacterView) -> void:
	_player_view = view
	view.position = _player_spawnpoint.position
	view.face_towards(_enemy_spawnpoint.position)
	_characters_container.add_child(view)


## Replaces the enemy view with a fresh one (new round enemy).
func spawn_enemy(view: CharacterView) -> void:

	if _enemy_view:
		_enemy_view.queue_free()

	_enemy_view = view
	view.position = _enemy_spawnpoint.position
	view.face_towards(_player_spawnpoint.position)
	_characters_container.add_child(view)

#endregion


#region public (instruments for attack visuals)

func get_camera() -> Camera2D:
	return _camera


## Brief random jitter of the whole arena around its resting position.
func shake(power := 6.0) -> void:

	if _shake_origin == Vector2.INF:
		_shake_origin = position

	_kill(_shake_tween)
	position = _shake_origin

	_shake_tween = create_tween()
	for index in 6:
		var offset = Vector2(randf_range(-power, power), randf_range(-power, power))
		_shake_tween.tween_property(_camera, "offset", _shake_origin + offset, 0.04)
	_shake_tween.tween_property(_camera, "offset", _shake_origin, 0.08)


## Fires a small bullet node from `from` to `to`; it frees itself
## on arrival. Purely visual: hit timing is approximated by the caller.
func fx_bullet(from: Vector2, to: Vector2, color: Color, flight: float) -> void:

	var bullet = ColorRect.new()
	bullet.color = color
	bullet.size = Vector2(32, 32)
	bullet.pivot_offset = bullet.size / 2.0
	bullet.position = from - bullet.pivot_offset
	bullet.z_index = 15
	_characters_container.add_child(bullet)

	var travel = create_tween()
	travel.tween_property(bullet, "position", to - bullet.pivot_offset, flight) \
		.set_trans(Tween.TRANS_LINEAR)
	travel.tween_callback(bullet.queue_free)

#endregion


#region private

func _kill(tween: Tween) -> void:
	if tween and tween.is_valid():
		tween.kill()

#endregion
