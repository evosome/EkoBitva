## Ranged choreography: the bullet crosses the arena, the damage
## popup fires when it hits.
class_name RangedAttackVisual extends AttackVisual


@export var flight_seconds := 0.25
@export var bullet_color := Color(1.0, 0.85, 0.3)


func play(stage: AttackStage) -> void:
	await stage.attacker.play_attack_anim()
	stage.arena.fx_bullet(stage.attacker.position, stage.target.position, bullet_color, flight_seconds)
	await stage.tree.create_tween().tween_interval(flight_seconds).finished
	stage.target.pop_number(stage.damage_text())
