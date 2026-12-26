class_name Reforger
extends Villager

@export var shop_title: String = "Herrería"


func _interact() -> void:
	var ui := get_tree().get_first_node_in_group("mejoras_ui") as UpgradeUI
	if ui:
		ui.open(shop_title)
