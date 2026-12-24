extends Node2D

@export var item_a: ItemData
@export var item_b: ItemData
@export var starter_items: Array[ItemData]

func _ready() -> void:
	GameState.inventory.changed.connect(_on_inventory_changed)
	GameState.world_level_changed.connect(func(lvl): print("Nivel de mundo: ", lvl))

	GameState.inventory.add(item_a, 5)
	GameState.inventory.add(item_b, 2)
	print("¿Puedo gastar 3 de A? ", GameState.inventory.remove(item_a, 3))
	print("¿Puedo gastar 9 de B? ", GameState.inventory.remove(item_b, 9))

	GameState.complete_floor()
	print("Vida base 100 → ", GameState.scale_stat(100.0))
	
	for item in starter_items:
		GameState.inventory.add(item, 1 if item is WeaponData else 3)

func _on_inventory_changed(item: ItemData, amount: int) -> void:
	print(item.display_name, ": ", amount)
