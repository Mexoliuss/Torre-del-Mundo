class_name UpgradeUI
extends CanvasLayer

@export var row_scene: PackedScene

@onready var root_control: Control = %Raiz
@onready var title_label: Label = %Titulo
@onready var list: VBoxContainer = %Lista
@onready var close_button: Button = %Cerrar

var rows: Array[UpgradeRow] = []


func _ready() -> void:
	add_to_group("mejoras_ui")
	root_control.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	close_button.pressed.connect(close)
	GameState.inventory.changed.connect(_refresh_rows.unbind(2))
	GameState.weapon_upgraded.connect(_refresh_rows.unbind(2))
	visible = false


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		close()
		get_viewport().set_input_as_handled()


func open(title: String) -> void:
	title_label.text = title
	for row in rows:
		row.queue_free()
	rows.clear()
	for weapon in GameState.get_owned_weapons():
		var row := row_scene.instantiate() as UpgradeRow
		list.add_child(row)
		row.setup(weapon)
		row.upgrade_pressed.connect(_on_upgrade_pressed)
		rows.append(row)
	visible = true
	get_tree().paused = true


func close() -> void:
	visible = false
	get_tree().paused = false


func _on_upgrade_pressed(weapon: WeaponData) -> void:
	GameState.upgrade_weapon(weapon)


func _refresh_rows() -> void:
	if not visible:
		return
	for row in rows:
		row.refresh()
