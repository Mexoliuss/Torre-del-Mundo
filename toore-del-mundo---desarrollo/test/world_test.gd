extends Node2D

@export var item_a: ItemData
@export var item_b: ItemData


func _ready() -> void:
	GameState.inventario.changed.connect(_on_inventory_changed)
	GameState.world_level_changed.connect(func(lvl): print("Nivel de mundo: ", lvl))

	GameState.inventario.add(item_a, 5)
	GameState.inventario.add(item_b, 2)
	print("¿Puedo gastar 3 de A? ", GameState.inventario.remove(item_a, 3))
	print("¿Puedo gastar 9 de B? ", GameState.inventario.remove(item_b, 9))

	GameState.complete_floor()
	print("Vida base 100 → ", GameState.scale_stat(100.0))


func _on_inventory_changed(item: ItemData, amount: int) -> void:
	print(item.display_name, ": ", amount)
