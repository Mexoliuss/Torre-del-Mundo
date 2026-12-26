class_name ShopUI
extends CanvasLayer

@export var row_scene: PackedScene

@onready var root_control: Control = %Raiz
@onready var title_label: Label = %Titulo
@onready var list: VBoxContainer = %Lista
@onready var close_button: Button = %Cerrar

var rows: Array[TradeRow] = []


func _ready() -> void:
	add_to_group("tienda_ui")
	root_control.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	close_button.pressed.connect(close)
	GameState.inventory.changed.connect(_on_inventory_changed.unbind(2))
	visible = false


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		close()
		get_viewport().set_input_as_handled()


func open(title: String, trades: Array[TradeData]) -> void:
	title_label.text = title
	for row in rows:
		row.queue_free()
	rows.clear()
	for trade in trades:
		var row := row_scene.instantiate() as TradeRow
		list.add_child(row)
		row.setup(trade)
		row.buy_pressed.connect(_on_buy_pressed)
		rows.append(row)
	visible = true
	get_tree().paused = true


func close() -> void:
	visible = false
	get_tree().paused = false


func _on_buy_pressed(trade: TradeData) -> void:
	if trade.execute(GameState.inventory):
		print("Compraste: ", trade.result.display_name)


func _on_inventory_changed() -> void:
	if visible:
		for row in rows:
			row.refresh()
