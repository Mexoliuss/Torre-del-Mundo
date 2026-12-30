extends Node2D

@export var starter_items: Array[ItemData]
@export var test_poison: StatusEffectData


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_F3:
		var player := get_tree().get_first_node_in_group("jugador")
		player.get_node("StatusComponent").apply(test_poison)
#func _unhandled_input(event: InputEvent) -> void:
	#if event is InputEventKey and event.pressed and event.keycode == KEY_F2:
		#GameState.complete_floor()
		#print("Nivel de mundo: ", GameState.world_level)

func _ready() -> void:
	GameState.inventory.changed.connect(_on_inventory_changed)
	GameState.world_level_changed.connect(func(lvl): print("Nivel de mundo: ", lvl))

	GameState.complete_floor()
	print("Vida base 100 → ", GameState.scale_stat(100.0))
	
	for item in starter_items:
		GameState.inventory.add(item, 1 if item is WeaponData else 3)

func _on_inventory_changed(item: ItemData, amount: int) -> void:
	print(item.display_name, ": ", amount)
