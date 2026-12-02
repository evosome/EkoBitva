## Battle participant: a creature of some type at some tier with health.
## Pure domain entity - it knows nothing about nodes, sprites and scenes.
## Its state is protected by `take_damage`; the world reads it only
## through `Snapshot`.
class_name Character extends RefCounted


#region fields

var _type: CharacterType
var _tier: int
var _health: int
var _max_health: int
var _buffs: Array[BuffType] = []

#endregion


#region builtins

func _init(type: CharacterType, tier: int, max_health: int) -> void:
	_type = type
	_tier = tier
	_max_health = maxi(1, max_health)
	_health = _max_health


func _to_string() -> String:
	return "Character(type={type}, tier={tier}, health={health}/{max_health})".format({
		type = _type.name,
		tier = _tier,
		health = _health,
		max_health = _max_health
	})

#endregion


#region getters

func get_type() -> CharacterType:
	return _type

func get_tier() -> int:
	return _tier

func get_health() -> int:
	return _health

func get_max_health() -> int:
	return _max_health

func get_buffs() -> Array[BuffType]:
	return _buffs

func is_alive() -> bool:
	return _health > 0

#endregion


#region public

## Deals damage to the character, never letting the health drop
## below zero. Returns the actually applied damage amount.
func take_damage(amount: int) -> int:
	var applied = clampi(amount, 0, _health)
	_health -= applied
	print_debug("Character {character} took {applied} damage. Remaining HP: {health}".format({
		character = _type.name,
		applied = applied,
		health = _health
	}))
	return applied

func add_buff(buff: BuffType) -> void:
	if not _buffs.has(buff):
		_buffs.append(buff)

func remove_buff(buff: BuffType) -> void:
	_buffs.erase(buff)


func get_snapshot() -> Snapshot:
	return Snapshot.of(self)

#endregion


#region static

## Characters are built by systems: the max health is decided
## by `CharacterHealthRule` there, never inside the entity.
static func of(type: CharacterType, tier: int, max_health: int) -> Character:
	return Character.new(type, tier, max_health)

#endregion


#region inner classes

class Snapshot extends RefCounted:
	var character_id: int
	var icon: Texture2D
	var display_name: String
	var tier: int
	var health: int
	var max_health: int
	var is_alive: bool
	var attack_type: AttackType
	var packed_scene: PackedScene

	static func of(character: Character) -> Snapshot:
		var snapshot = Snapshot.new()
		snapshot.character_id = character.get_instance_id()
		snapshot.icon = character.get_type().icon
		snapshot.display_name = character.get_type().name
		snapshot.tier = character.get_tier()
		snapshot.health = character.get_health()
		snapshot.max_health = character.get_max_health()
		snapshot.is_alive = character.is_alive()
		snapshot.attack_type = character.get_type().attack_type
		snapshot.packed_scene = character.get_type().packed_scene
		return snapshot

#endregion
