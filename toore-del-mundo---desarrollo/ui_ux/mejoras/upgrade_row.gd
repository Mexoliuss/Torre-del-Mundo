class_name UpgradeRow
extends PanelContainer

signal upgrade_pressed(weapon: WeaponData)

const COLOR_ENOUGH := Color("6fd16f")
const COLOR_MISSING := Color("e0605e")

@onready var icon_rect: TextureRect = %Icono
@onready var name_label: Label = %Nombre
@onready var costs_box: HFlowContainer = %Costos
@onready var upgrade_button: Button = %Comprar

var weapon: WeaponData


func _ready() -> void:
	upgrade_button.pressed.connect(func(): upgrade_pressed.emit(weapon))


func setup(new_weapon: WeaponData) -> void:
	weapon = new_weapon
	icon_rect.texture = weapon.icon
	tooltip_text = weapon.descripcion
	refresh()


func refresh() -> void:
	if weapon == null:
		return
	for child in costs_box.get_children():
		costs_box.remove_child(child)
		child.queue_free()

	var level := GameState.get_weapon_level(weapon)
	var title := weapon.display_name
	if GameState.is_equipped(weapon):
		title += " (equipada)"

	if level >= weapon.max_level():
		name_label.text = "%s  ·  Nv %d (máximo)  ·  Daño %d" % [title, level, weapon.get_damage(level)]
		upgrade_button.text = "Máximo"
		upgrade_button.disabled = true
		return

	name_label.text = "%s  ·  Nv %d → %d  ·  Daño %d → %d" % [
		title, level, level + 1, weapon.get_damage(level), weapon.get_damage(level + 1)]
	for cost in weapon.get_upgrade_costs(level):
		var have := GameState.inventory.count(cost.item)
		var label := Label.new()
		label.text = "%s %d/%d" % [cost.item.display_name, have, cost.amount]
		label.add_theme_color_override("font_color",
				COLOR_ENOUGH if have >= cost.amount else COLOR_MISSING)
		costs_box.add_child(label)
	var locked := not GameState.is_upgrade_unlocked(weapon)
	if locked:
		var required := Label.new()
		required.text = "Requiere nivel de mundo %d" % weapon.get_upgrade_min_world_level(level)
		required.add_theme_color_override("font_color", COLOR_MISSING)
		costs_box.add_child(required)
	upgrade_button.text = "Bloqueado" if locked else "Mejorar"
	upgrade_button.disabled = not GameState.can_upgrade_weapon(weapon)
