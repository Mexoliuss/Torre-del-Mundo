class_name Vendor
extends Villager

@export var shop_title: String = "Tienda"
@export var trades: Array[TradeData] = []


func _interact() -> void:
	var shop := get_tree().get_first_node_in_group("tienda_ui") as ShopUI
	if shop:
		shop.open(shop_title, trades)
