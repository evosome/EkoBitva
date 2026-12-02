## Presenter of the new game generation screen. It starts the session
## through `SessionSystem` and just keeps the animation playing while
## the game world is being built.
class_name RoadmapGenerationScreen extends Screen


#region fields

@export var _animation_player: AnimationPlayer

#endregion


#region screen

func on_enter(ctx) -> void:

	_animation_player.play("loading_anim")

	SessionSystem.start_new_game(
		ctx.config.character_type,
		ctx.config.collect_fish_types(),
		ctx.config.generation_info
	)

	await _animation_player.animation_finished
	ctx.navigation.switch_to(
		"LevelSelectionScreen",
		Screen.Context.new(ctx.navigation, ctx.config)
	)


func on_exit() -> void:
	pass

#endregion
