## Presenter of the level selection screen. It renders the roadmap and
## the player session from snapshots only and forwards the player's
## choices as commands to the core systems.
class_name LevelSelectionScreen extends Screen


#region fields

@export var _roadmap_container: Node
@export var _player_info_container: Node

var _navigation: NavigationManager
var _config: GameConfig

var _roadmap_ui: RoadmapUI
var _player_info_ui: PlayerInfoUI
var _inventory_ui: InventoryUI
var _fishtiary_ui: FishtiaryUI

var _node_ids: Dictionary[StringName, int] = {}
var _unlocked_ids: Dictionary[StringName, bool] = {}

#endregion


#region screen

func on_enter(ctx) -> void:
	_navigation = ctx.navigation
	_config = ctx.config

	var snapshot = SessionSystem.snapshot()
	if !snapshot:
		push_error("There is no active session to select level from")
		return

	_setup_player_info_view(snapshot)
	_setup_roadmap_view(snapshot)
	_connect_systems()


func on_exit() -> void:
	_disconnect_systems()
	_free_views()

#endregion


#region private (roadmap)

func _setup_roadmap_view(session: PlayerSession.Snapshot) -> void:

	_roadmap_ui = RoadmapUI.make()
	_roadmap_container.add_child(_roadmap_ui)
	_roadmap_ui.icon_selected.connect(_on_icon_selected)

	var root = session.roadmap.root
	if root:
		_draw_node(root, null)
		var first_unlocked = _find_first_unlocked(root)
		if first_unlocked:
			_roadmap_ui.zoom_to(first_unlocked.position)


func _draw_node(node, parent) -> void:

	_add_node(node)

	if parent:
		_roadmap_ui.add_level_line(ViewDataFactory.level_line(parent, node))

	for child in node.children:
		_draw_node(child, node)


func _add_node(snapshot: LevelTree.LevelNode.Snapshot) -> void:
	var data = ViewDataFactory.level_node(snapshot)
	_node_ids[data.id] = snapshot.node_id
	_unlocked_ids[data.id] = snapshot.state == LevelTree.NodeStates.UNLOCKED
	_roadmap_ui.add_level_node(data)


func _find_first_unlocked(node):
	if node.state == LevelTree.NodeStates.UNLOCKED:
		return node

	for child in node.children:
		var found = _find_first_unlocked(child)
		if found:
			return found

	return null

#endregion


#region private (player info)

func _setup_player_info_view(session: PlayerSession.Snapshot) -> void:

	_player_info_ui = PlayerInfoUI.make()
	_player_info_container.add_child(_player_info_ui)

	_player_info_ui.set_character_name(session.character_name)
	_player_info_ui.set_character_icon(session.character_icon)

	_setup_inventory_view(session.inventory)
	_setup_fishtiary_view(session.fishtiary)


func _setup_inventory_view(inventory: Inventory.Snapshot) -> void:

	_inventory_ui = InventoryUI.make()
	_player_info_ui.inventory_container().add_child(_inventory_ui)
	_inventory_ui.fill_slots(Inventory.DEFAULT_SIZE)
	_render_inventory(inventory)


func _setup_fishtiary_view(fishtiary: Fishtiary.Snapshot) -> void:

	_fishtiary_ui = FishtiaryUI.make()
	_player_info_ui.fishtiary_container().add_child(_fishtiary_ui)

	for entry in fishtiary.entries:
		_fishtiary_ui.add_entry(ViewDataFactory.fish_entry(entry))


func _render_inventory(inventory: Inventory.Snapshot) -> void:
	var items = ViewDataFactory.inventory(inventory)
	for index in _inventory_ui.get_slots():
		_inventory_ui.set_item(index, items[index] if index < items.size() else null)

#endregion


#region private (systems)

func _connect_systems() -> void:
	RoadmapSystem.node_state_changed.connect(_on_node_state_changed)
	LootSystem.inventory_changed.connect(_on_inventory_changed)
	SessionSystem.fishtiary_entry_unlocked.connect(_on_entry_unlocked)


func _disconnect_systems() -> void:
	RoadmapSystem.node_state_changed.disconnect(_on_node_state_changed)
	LootSystem.inventory_changed.disconnect(_on_inventory_changed)
	SessionSystem.fishtiary_entry_unlocked.disconnect(_on_entry_unlocked)

#endregion


#region event handlers

func _on_icon_selected(id: StringName) -> void:

	if !_unlocked_ids.get(id, false):
		return

	var node_id = _node_ids.get(id, null)
	if node_id == null:
		return

	_navigation.switch_to(
		"BattleScreen",
		BattleScreen.Context.new(_navigation, _config, node_id)
	)


func _on_node_state_changed(snapshot: LevelTree.LevelNode.Snapshot) -> void:
	var id = ViewDataFactory.node_id(snapshot)
	_roadmap_ui.set_level_node_state(id, ViewDataFactory.node_state(snapshot.state))
	_unlocked_ids[id] = snapshot.state == LevelTree.NodeStates.UNLOCKED


func _on_inventory_changed(snapshot: Inventory.Snapshot) -> void:
	_render_inventory(snapshot)


func _on_entry_unlocked(snapshot: Fishtiary.Entry.Snapshot) -> void:
	_fishtiary_ui.set_entry_unlocked(&"%d" % snapshot.entry_id, snapshot.name)

#endregion


#region private (teardown)

func _free_views() -> void:

	if _roadmap_ui:
		_roadmap_ui.queue_free()
		_roadmap_ui = null

	if _player_info_ui:
		_player_info_ui.queue_free()
		_player_info_ui = null

	_inventory_ui = null
	_fishtiary_ui = null
	_node_ids.clear()
	_unlocked_ids.clear()

#endregion


#region inner classes

class Context extends Screen.Context:

	var level_node_id: int

	func _init(
			navigation: NavigationManager = null,
			config: GameConfig = null,
			level_node_id: int = -1
	) -> void:
		super(navigation, config)
		self.level_node_id = level_node_id

#endregion
