class_name LootDropper
extends Node

@export var loot_table: LootTable
@export var drop_scene: PackedScene


func drop(from: Vector2) -> void:
	# Diferido: puede llamarse desde un callback de física, donde no se
	# pueden agregar áreas de colisión sin que Godot se queje.
	_spawn.call_deferred(from)


func _spawn(from: Vector2) -> void:
	if loot_table == null or drop_scene == null:
		return
	var rolled := loot_table.roll()
	for item in rolled:
		var loot := drop_scene.instantiate() as LootDrop
		get_tree().current_scene.add_child(loot)
		loot.setup(item, rolled[item])
		loot.launch(from)
