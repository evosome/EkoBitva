## A single presented question: an immutable pair of a question type
## and the bank it came from, plus the answering timeout.
class_name Question extends RefCounted


#region fields

var _type: QuestionType
var _question_bank: QuestionBank
var _timeout_seconds: int = -1

#endregion


#region builtins

func _init(type: QuestionType, question_bank: QuestionBank) -> void:
	_type = type
	_question_bank = question_bank
	_timeout_seconds = _type.seconds_to_answer

#endregion


#region getters

func get_type() -> QuestionType:
	return _type

func get_question_bank() -> QuestionBank:
	return _question_bank

func has_timeout() -> bool:
	return _timeout_seconds > 0

func get_timeout() -> int:
	return _timeout_seconds

#endregion


#region public

func get_snapshot() -> Snapshot:
	return Snapshot.of(self)

#endregion


#region static

static func of(type: QuestionType, question_bank: QuestionBank) -> Question:
	return Question.new(type, question_bank)

#endregion


#region inner classes

class Snapshot extends RefCounted:
	var title: String
	var description: String
	var image: Texture2D
	var bank_name: String
	var bank_color: Color
	var variants: Array[String] = []
	var timeout: int = -1

	static func of(question: Question) -> Snapshot:
		var snapshot = Snapshot.new()
		var type = question.get_type()
		var bank = question.get_question_bank()
		snapshot.title = type.title
		snapshot.description = type.description
		snapshot.image = type.image
		snapshot.bank_name = bank.name if bank else ""
		snapshot.bank_color = bank.color if bank else Color.WHITE
		snapshot.variants.assign(type.answer_variants)
		snapshot.timeout = question.get_timeout() if question.has_timeout() else -1
		return snapshot

#endregion