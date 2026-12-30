class_name HitBox
extends Area2D

@export var effect: StatusEffectData
@export var damage: int = 10

func _ready() -> void:
	area_entered.connect(_on_area_entered)
	##print("HitBox, lista!")

func _on_area_entered(area: Area2D) -> void:
	##print("2. toqué: ", area.name, " | es Hurtbox: ", area is HurtBox)
	if area is HurtBox:
		area.receive_hit(self)

func get_source_position() -> Vector2:
	var node := get_parent()
	while node and not (node is CharacterBody2D):
		node = node.get_parent()
	return node.global_position if node else global_position
