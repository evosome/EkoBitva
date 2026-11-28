class_name AnswerVariantButtonUI extends Button


#region constants

const ANSWER_VARIANT_BUTTON_UI_SCENE = preload("uid://br0qj680wyqvx")

#endregion


#region enums

enum ValidationFlags {
	CORRECT,
	INCORRECT,
	DEFAULT
}

#endregion


#region constants

const COLOR_CORRECT: String = &"AnswerButton__Correct"
const COLOR_INCORRECT: String = &"AnswerButton__Incorrect"
const COLOR_DEFAULT: String = &"AnswerButton__Default"

const VALIDATION_COLOR_MAP: Dictionary = {
	ValidationFlags.CORRECT: COLOR_CORRECT,
	ValidationFlags.INCORRECT: COLOR_INCORRECT,
	ValidationFlags.DEFAULT: COLOR_DEFAULT
}

#endregion


#region fields

var _variant: String
var _validation: ValidationFlags = ValidationFlags.DEFAULT

#endregion


#region builtins

func _ready() -> void:
	_update_button_color_by(ValidationFlags.DEFAULT)
	_set_variant_text(_variant)

#endregion


#region getters/setters

func set_validation(validation: ValidationFlags) -> void:
	_validation = validation
	_update_button_color_by(validation)


func _set_variant_text(variant: String) -> void:
	text = variant

#endregion


#region private

func _update_button_color_by(validation: ValidationFlags) -> void:
	var theme_variant_ = VALIDATION_COLOR_MAP.get(validation, COLOR_DEFAULT)
	theme_type_variation = theme_variant_

#endregion


#region static

static func of(variant: String) -> AnswerVariantButtonUI:
	var answer_button_ui = ANSWER_VARIANT_BUTTON_UI_SCENE.instantiate() as AnswerVariantButtonUI
	answer_button_ui._variant = variant
	return answer_button_ui

#endregion
