class_name InventorySlot
extends Button

signal slot_pressed(item: ItemData)

@onready var amount_label: Label = %Cantidad

var item: ItemData

func _ready() -> void:
	pressed.connect(_on_pressed)
	
	
func set_item(new_item: ItemData, amount: int = 0) -> void:
	item = new_item
	if item == null:
		icon = null
		text = ""
		tooltip_text = ""
		amount_label.text = ""
		return
	icon = item.icon
	text = "" if item.icon else item.display_name
	var tip := "%s\n%s" % [item.display_name, item.descripcion]
	var weapon := item as WeaponData
	if weapon:
		var level := GameState.get_weapon_level(weapon)
		var mana_line := "\nManá: %d" % weapon.mana_cost if weapon.mana_cost > 0 else ""
		tip = "%s (Nv %d)\nDaño: %d%s\n%s" % [item.display_name, level, weapon.get_damage(level), mana_line, item.descripcion]
	tooltip_text = tip
	amount_label.text = "x%d" % amount if amount > 1 else ""

func _on_pressed() -> void:
	if item:
		slot_pressed.emit(item)
