## A single round of a level attempt: the enemy, the question bank
## rotation and the questions progress. Owns the question cursor
## (the old `QuestionPool` behaviour is folded in here).
class_name Round extends RefCounted


#region constants

## How many questions a player must answer to finish a round
const QUESTIONS_PER_ROUND = 3

#endregion


#region fields

var _type: RoundType
var _tier: int
var _enemy_character: Character

var _question_types: Array[QuestionType] = []
var _question_bank: QuestionBank
var _asked_count: int = 0
var _current_question: Question

#endregion


#region builtins

func _init(type: RoundType, tier: int, enemy_character: Character) -> void:
	_type = type
	_tier = tier
	_enemy_character = enemy_character
	_question_bank = type.associated_question_bank
	if _question_bank:
		_question_types = _question_bank.question_types.duplicate()

#endregion


#region getters

func get_type() -> RoundType:
	return _type

func get_tier() -> int:
	return _tier

func get_enemy_character() -> Character:
	return _enemy_character

func get_current_question() -> Question:
	return _current_question

func get_asked_count() -> int:
	return _asked_count

func get_questions_total() -> int:
	return QUESTIONS_PER_ROUND

func is_finished() -> bool:
	return _asked_count >= QUESTIONS_PER_ROUND

func has_questions() -> bool:
	return !_question_types.is_empty()

#endregion


#region public

## Produces the next question of the round, `null` when the round
## has no questions left (either the limit is reached or the bank
## is empty). Rotates the bank queue like the old pool did.
func next_question() -> Question:
	if is_finished() or _question_types.is_empty():
		_current_question = null
		return null

	var question_type = _question_types.pop_front()
	_question_types.push_back(question_type)

	_asked_count += 1
	_current_question = Question.of(question_type, _question_bank)
	return _current_question


func get_snapshot(index: int) -> Snapshot:
	return Snapshot.of(self, index)

#endregion


#region static

static func make(type: RoundType, tier: int, enemy_character: Character) -> Round:
	return Round.new(type, tier, enemy_character)

#endregion


#region inner classes

class Snapshot extends RefCounted:
	var index: int
	var tier: int
	var is_boss: bool
	var enemy: Character.Snapshot
	var questions_total: int
	var questions_answered: int
	var has_questions: bool

	static func of(round: Round, index: int) -> Snapshot:
		var snapshot = Snapshot.new()
		snapshot.index = index
		snapshot.tier = round.get_tier()
		snapshot.is_boss = round.get_type().is_boss()
		snapshot.enemy = round.get_enemy_character().get_snapshot()
		snapshot.questions_total = round.get_questions_total()
		snapshot.questions_answered = round.get_asked_count()
		snapshot.has_questions = round.has_questions()
		return snapshot

#endregion