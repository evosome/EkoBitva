## Presenter-side glue: turns immutable domain snapshots into the view
## data objects that passive views in `src/ui` are able to consume.
## It never touches entities or systems - snapshots only.
class_name ViewDataFactory extends RefCounted


#region roadmap

static func node_id(snapshot: LevelTree.LevelNode.Snapshot) -> StringName:
	return &"%d" % snapshot.node_id

static func level_node(snapshot: LevelTree.LevelNode.Snapshot) -> LevelNodeViewData:
	return LevelNodeViewData.of(
		node_id(snapshot),
		snapshot.position,
		snapshot.icon,
		node_state(snapshot.state)
	)

static func level_line(
		parent: LevelTree.LevelNode.Snapshot,
		child: LevelTree.LevelNode.Snapshot
) -> LevelLineViewData:
	return LevelLineViewData.between(
		parent.position,
		child.position,
		node_state(child.state)
	)

static func node_state(state: int) -> LevelNodeViewData.State:
	match state:
		LevelTree.NodeStates.PASSED:
			return LevelNodeViewData.State.PASSED
		LevelTree.NodeStates.UNLOCKED:
			return LevelNodeViewData.State.UNLOCKED
		_:
			return LevelNodeViewData.State.LOCKED

#endregion


#region player

static func item_of(snapshot: Accessory.Snapshot) -> ItemViewData:

	if !snapshot:
		return null

	return ItemViewData.of(snapshot.icon, _rarity(snapshot.rarity), _quality(snapshot.quality))

static func inventory(snapshot: Inventory.Snapshot) -> Array[ItemViewData]:
	var items: Array[ItemViewData] = []
	for item in snapshot.items:
		items.append(item_of(item))
	return items

static func treasure_items(snapshot: Treasure.Snapshot) -> Array[ItemViewData]:
	var items: Array[ItemViewData] = []
	for item in snapshot.items:
		items.append(item_of(item))
	return items

static func fish_entry(snapshot: Fishtiary.Entry.Snapshot) -> FishEntryViewData:
	return FishEntryViewData.of(
		&"%d" % snapshot.entry_id,
		snapshot.icon,
		snapshot.name,
		snapshot.is_unlocked
	)

#endregion


#region battle

static func question(snapshot: Question.Snapshot, number: int) -> QuestionViewData:
	var variants: Array[String] = []
	variants.assign(snapshot.variants)

	return QuestionViewData.of(
		number,
		snapshot.title,
		snapshot.bank_name,
		snapshot.bank_color,
		variants,
		snapshot.timeout
	)

static func answer_result(result: AnswerResult) -> AnswerResultViewData:
	return AnswerResultViewData.of(
		result.get_correct_answer_idx(),
		result.get_user_answer_idx(),
		result.is_correct()
	)

static func round_indicator(index: int, snapshot: Round.Snapshot) -> RoundIndicatorViewData:
	var id = &"round_%d" % index
	return RoundIndicatorViewData.of(id, snapshot.is_boss, RoundIndicatorViewData.State.PENDING)

#endregion


#region private

static func _rarity(rarity: Accessory.Rarity) -> ItemViewData.Rarity:
	match rarity:
		Accessory.Rarity.RARE:
			return ItemViewData.Rarity.RARE
		Accessory.Rarity.EPIC:
			return ItemViewData.Rarity.EPIC
		Accessory.Rarity.LEGENDARY:
			return ItemViewData.Rarity.LEGENDARY
		_:
			return ItemViewData.Rarity.COMMON

static func _quality(quality: Accessory.Quality) -> ItemViewData.Quality:
	match quality:
		Accessory.Quality.GOOD:
			return ItemViewData.Quality.GOOD
		Accessory.Quality.BEST:
			return ItemViewData.Quality.BEST
		_:
			return ItemViewData.Quality.COMMON

#endregion