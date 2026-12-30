class_name LootDrop
extends Area2D

const FLIGHT_TIME := 0.45     # segundos en el aire
const ARC_HEIGHT := 28.0      # altura máxima del salto
const SCATTER_MIN := 18.0     # distancia mínima a la que cae
const SCATTER_MAX := 44.0     # distancia máxima a la que cae

@export var icon_size: float = 16.0   # tamaño en pantalla del ícono

@onready var visual: Node2D = $Visual
@onready var sprite: Sprite2D = $Visual/Sprite2D
@onready var amount_label: Label = $Visual/Cantidad

var item: ItemData
var amount := 1
var collected := false


func _ready() -> void:
	area_entered.connect(_on_area_entered)


func setup(new_item: ItemData, new_amount: int) -> void:
	item = new_item
	amount = new_amount
	if item.icon:
		sprite.texture = item.icon
		sprite.scale = Vector2.ONE * (icon_size / maxf(item.icon.get_width(), item.icon.get_height()))
		amount_label.text = "x%d" % amount if amount > 1 else ""
	else:
		# sin ícono todavía: se muestra el nombre para poder probar
		amount_label.text = item.display_name + (" x%d" % amount if amount > 1 else "")
	amount_label.reset_size()
	amount_label.position = Vector2(-amount_label.size.x / 2.0, icon_size / 2.0)


func launch(from: Vector2) -> void:
	global_position = from
	sprite.scale *= 3.5
	var target := from + Vector2.from_angle(randf() * TAU) * randf_range(SCATTER_MIN, SCATTER_MAX)
	var tween := create_tween()
	tween.tween_method(_fly.bind(from, target), 0.0, 1.0, FLIGHT_TIME)
	tween.tween_callback(_land)


# t va de 0 a 1. El suelo avanza en línea recta y el visual sube y baja en parábola.
func _fly(t: float, from: Vector2, to: Vector2) -> void:
	global_position = from.lerp(to, t)
	visual.position.y = -4.0 * ARC_HEIGHT * t * (1.0 - t)


func _land() -> void:
	visual.position.y = 0.0
	set_deferred("monitoring", true)


func _on_area_entered(area: Area2D) -> void:
	if collected or not area.get_parent().is_in_group("jugador"):
		return
	collected = true
	GameState.inventory.add(item, amount)
	set_deferred("monitoring", false)
	var tween := create_tween().set_parallel()
	tween.tween_property(visual, "position:y", -10.0, 0.15)
	tween.tween_property(visual, "modulate:a", 0.0, 0.15)
	tween.chain().tween_callback(queue_free)
