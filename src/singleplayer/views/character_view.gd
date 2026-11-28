## Passive view of one battle character: shows the snapshot state
## pushed by the presenter and owns its sprite state graph
## (`Idle` / `Attack` / `Death`). Also provides the instrument
## methods (`lunge`, `flash`, `pop_number`, `play_attack_anim`,
## `play_death`) that attack visuals compose into choreography.
## Attach to `scenes/characters/character.tscn`.
class_name CharacterView extends Node2D


#region constants

## Sprite animation states. `DEAD` is terminal: the sprite stays
## in `Death` and is never returned to `Idle`.
enum SpriteState { IDLE, ATTACK, DEAD }

const IDLE_ANIM := &"Idle"
const ATTACK_ANIM := &"Attack"
const DEATH_ANIM := &"Death"

#endregion


#region fields

var _snapshot: Character.Snapshot
var _applied_health: int = -1
var _rest_position := Vector2.INF
var _sprite_state: SpriteState = SpriteState.IDLE

var _lunge_tween: Tween
var _flash_tween: Tween
var _death_tween: Tween
var _health_tween: Tween

@export var _sprite: AnimatedSprite2D
# @export var _health_bar: ProgressBar
# @export var _name_label: Label

## Direction the artwork looks at by default. Scenes whose art
## already looks left must set this to false.
@export var natural_facing_right := true

#endregion


#region builtins

func _ready() -> void:
	_enter_idle()

#endregion


#region public (data)

func apply(snapshot: Character.Snapshot) -> void:
	_snapshot = snapshot

	#if _icon and snapshot.icon:
		#_icon.texture = snapshot.icon

	# if _health_bar:
	# 	_health_bar.max_value = snapshot.max_health
	# 	_animate_health(snapshot.health)

	# if _name_label:
	# 	_name_label.text = snapshot.display_name


func is_alive() -> bool:
	return _snapshot != null and _snapshot.is_alive

func snapshot() -> Character.Snapshot:
	return _snapshot

#endregion


#region public (instruments for attack visuals)

## Turns the character towards `target_position`: flips the icon
## only, so position tweens and damage popups are unaffected.
func face_towards(target_position: Vector2) -> void:

	if !_sprite:
		return

	var facing_right := target_position.x >= position.x
	_sprite.flip_h = facing_right != natural_facing_right


## Plays `Attack` and, once the animation has fully played,
## returns the sprite to `Idle` on its own. Awaitable: callers may
## `await` it to sync with the end of the stance. A dead
## character never attacks.
func play_attack_anim() -> void:

	if _sprite_state == SpriteState.DEAD:
		return

	_sprite_state = SpriteState.ATTACK

	if not _play(ATTACK_ANIM):
		_enter_idle()
		return

	await _sprite.animation_finished

	# A death may have happened while the stance was playing.
	if _sprite_state == SpriteState.ATTACK:
		_enter_idle()


## Quick dash towards `toward` and back to the resting position.
func lunge(toward: Vector2, distance := 64.0, duration := 0.14) -> void:

	_ensure_rest_position()
	_kill(_lunge_tween)

	position = _rest_position
	var apex = _rest_position + (toward - _rest_position).normalized() * distance

	_lunge_tween = create_tween()
	_lunge_tween.tween_property(self, "position", apex, duration) \
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_lunge_tween.tween_property(self, "position", _rest_position, duration * 1.6) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)


## Red flash of the whole view (children inherit modulate).
func flash(color := Color(1.0, 0.35, 0.35), duration := 0.3) -> void:
	_kill(_flash_tween)

	modulate = color
	_flash_tween = create_tween()
	_flash_tween.tween_property(self, "modulate", Color.WHITE, duration)


## Floating damage number above the character.
func pop_number(text: String) -> void:

	var label = Label.new()
	label.text = text
	label.position = Vector2(-14.0, -46.0)
	label.z_index = 20
	label.add_theme_color_override("font_color", Color(1.0, 0.45, 0.4))
	add_child(label)

	var popup = create_tween()
	popup.tween_property(label, "position:y", label.position.y - 44.0, 1.2)
	popup.parallel().tween_property(label, "modulate:a", 0.0, 0.7)
	popup.tween_callback(label.queue_free)


## Fade, tilt and sink. Awaitable: the presenter sequence waits
## for it before the attempt advances. The view is replaced later.
func play_death() -> void:

	_ensure_rest_position()
	_kill(_death_tween)
	_kill(_lunge_tween)

	position = _rest_position

	_death_tween = create_tween()
	_death_tween.set_parallel(true)
	_death_tween.tween_property(self, "modulate:a", 0.0, 0.5)
	_death_tween.tween_property(self, "rotation_degrees", 24.0, 0.5)
	_death_tween.tween_property(self, "position", _rest_position + Vector2(0, 26.0), 0.5)

	_sprite_state = SpriteState.DEAD
	_play(DEATH_ANIM)

	await _death_tween.finished

#endregion


#region private

## Transitions to `Idle`. Private: the state graph is the view's
## own business, outsiders only request `Attack` and `Death`.
func _enter_idle() -> void:
	_sprite_state = SpriteState.IDLE
	_play(IDLE_ANIM)


## Starts `name` only when the sprite and its frames are actually
## there: a character type may skip any of the three states.
func _play(name: StringName) -> bool:

	if !_sprite or !_sprite.sprite_frames:
		return false

	if !_sprite.sprite_frames.has_animation(name):
		return false

	_sprite.play(name)
	return true


func _ensure_rest_position() -> void:
	if _rest_position == Vector2.INF:
		_rest_position = position


# func _animate_health(value: int) -> void:

# 	if !_health_bar:
# 		return

# 	var should_tween = _applied_health >= 0 and value < _applied_health

# 	if should_tween:
# 		_kill(_health_tween)
# 		_health_tween = create_tween()
# 		_health_tween.tween_property(_health_bar, "value", value, 0.35) \
# 			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
# 	else:
# 		_health_bar.value = value

# 	_applied_health = value


func _kill(tween: Tween) -> void:
	if tween and tween.is_valid():
		tween.kill()

#endregion
