extends CanvasLayer

const SLOT_COUNT := 10

@export var slot_scene: PackedScene

@onready var grid: GridContainer = %Grid
@onready var equipped_slot: InventorySlot = %EquippedSlot
@onready var root_control: Control = %Raiz

var slots: Array[InventorySlot] = []


func _ready() -> void:
	root_control.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	visible = false
	for i in SLOT_COUNT:
		var slot := slot_scene.instantiate() as InventorySlot
		grid.add_child(slot)
		slot.slot_pressed.connect(_on_slot_pressed)
		slots.append(slot)

	GameState.inventory.changed.connect(_refresh.unbind(2))
	GameState.weapon_equipped.connect(_refresh.unbind(1))
	_refresh()


func _unhandled_input(event: InputEvent) -> void:
	var wants_toggle := event.is_action_pressed("consultar_inventario") \
			and (visible or not get_tree().paused)
	if wants_toggle or (visible and event.is_action_pressed("ui_cancel")):
		_toggle()
		get_viewport().set_input_as_handled()


func _toggle() -> void:
	visible = not visible
	get_tree().paused = visible
	if visible:
		_refresh()


func _refresh() -> void:
	equipped_slot.set_item(GameState.equipped_weapon)
	var items := GameState.inventory.get_all().keys()
	for i in SLOT_COUNT:
		if i < items.size():
			var item: ItemData = items[i]
			slots[i].set_item(item, GameState.inventory.count(item))
		else:
			slots[i].set_item(null)


func _on_slot_pressed(item: ItemData) -> void:
	if item is WeaponData:
		GameState.equip_from_inventory(item)
