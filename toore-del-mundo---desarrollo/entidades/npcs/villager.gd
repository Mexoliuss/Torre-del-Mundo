class_name Villager
extends StaticBody2D

@onready var zone: Area2D = $ZonaInteraccion
@onready var prompt: Label = $Aviso

var player_in_range := false


func _ready() -> void:
	prompt.visible = false
	zone.area_entered.connect(_on_zone_entered)
	zone.area_exited.connect(_on_zone_exited)


func _unhandled_input(event: InputEvent) -> void:
	if player_in_range and event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		_interact()


# Cada rol (vendedor, reforjador...) lo reemplaza.
func _interact() -> void:
	pass


func _on_zone_entered(area: Area2D) -> void:
	if area.get_parent().is_in_group("jugador"):
		player_in_range = true
		prompt.text = "Presiona [%s] para interactuar" % _get_key_text()
		prompt.reset_size()
		prompt.position.x = -prompt.size.x / 2.0
		prompt.visible = true


func _on_zone_exited(area: Area2D) -> void:
	if area.get_parent().is_in_group("jugador"):
		player_in_range = false
		prompt.visible = false


func _get_key_text() -> String:
	for event in InputMap.action_get_events("interact"):
		if event is InputEventKey:
			return event.as_text().get_slice(" (", 0)
	return "?"
