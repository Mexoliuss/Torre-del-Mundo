class_name TradeRow
extends PanelContainer

signal buy_pressed(trade: TradeData)

const COLOR_ENOUGH := Color("6fd16f")   # verde: alcanza
const COLOR_MISSING := Color("e0605e")  # rojo: falta

@onready var icon_rect: TextureRect = %Icono
@onready var name_label: Label = %Nombre
@onready var costs_box: HFlowContainer = %Costos
@onready var buy_button: Button = %Comprar

var trade: TradeData


func _ready() -> void:
	buy_button.pressed.connect(func(): buy_pressed.emit(trade))


func setup(new_trade: TradeData) -> void:
	trade = new_trade
	if trade == null or trade.result == null:
		return
	icon_rect.texture = trade.result.icon
	var title := trade.result.display_name
	if trade.result_amount > 1:
		title += " x%d" % trade.result_amount
	var weapon := trade.result as WeaponData
	if weapon:
		title += "  ·  Daño %d" % weapon.base_damage
	name_label.text = title
	tooltip_text = trade.result.descripcion
	refresh()


func refresh() -> void:
	if trade == null:
		return
	for child in costs_box.get_children():
		costs_box.remove_child(child)
		child.queue_free()
	for cost in trade.costs:
		var have := GameState.inventory.count(cost.item)
		var label := Label.new()
		label.text = "%s %d/%d" % [cost.item.display_name, have, cost.amount]
		label.add_theme_color_override("font_color",
				COLOR_ENOUGH if have >= cost.amount else COLOR_MISSING)
		costs_box.add_child(label)
	var owned := trade.is_owned_weapon()
	buy_button.text = "Comprado" if owned else "Comprar"
	buy_button.disabled = owned or not trade.can_afford(GameState.inventory)
