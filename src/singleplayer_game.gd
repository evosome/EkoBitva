extends Node


#region constants

const LOADING_SCREEN_NAME = "LoadingScreen"

#endregion


#region fields

var _config: GameConfig
var _navigation: NavigationManager

#endregion


#region builtins

func _ready() -> void:
	_config = GameConfig.new()
	_navigation = NavigationManager.new(self)
	_navigation.switch_to(
		LOADING_SCREEN_NAME,
		Screen.Context.new(_navigation, _config)
	)

#endregion
