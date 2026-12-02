## Melee choreography: a fast lunge at the target, the damage
## popup is synced with the impact frame, then back to the guard.
class_name MeleeAttackVisual extends AttackVisual


@export var lunge_distance := 72.0
@export var lunge_seconds := 0.12


func play(stage: AttackStage) -> void:
	await stage.attacker.play_attack_anim()
	stage.attacker.lunge(stage.target.position, lunge_distance, lunge_seconds)
	await stage.tree.create_tween().tween_interval(lunge_seconds).finished
	stage.target.pop_number(stage.damage_text())
