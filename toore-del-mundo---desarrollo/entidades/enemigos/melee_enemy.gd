class_name MeleeEnemy
extends Enemy

@export var hit_start_frame: int = 2   # primer cuadro con daño activo
@export var hit_end_frame: int = 4     # último cuadro con daño activo
@export var eight_directions: bool = true   # false: solo izquierda y derecha

@onready var attack_pivot: Node2D = $PuntoDeAtaque
@onready var hitbox: HitBox = $PuntoDeAtaque/HitBox


func _ready() -> void:
	super()
	if data == null:
		return
	hitbox.damage = data.get_attack_damage()
	hitbox.set_deferred("monitoring", false)


func _start_attack() -> void:
	var target := _get_player()
	if target == null:
		return
	var to_player := target.global_position - global_position
	var index := _direction_index(to_player, eight_directions)

	attack_pivot.rotation = index * PI / 4.0   # la hitbox apunta hacia donde se ataca
	is_attacking = true

	var anim := "%s_%s" % [ANIM_ATTACK, DIR_NAMES[index]]
	if not sprite.sprite_frames.has_animation(anim):
		anim = "%s_%s" % [ANIM_ATTACK, facing]   # sin versión diagonal, usa izquierda o derecha
	sprite.play(anim)


func _on_attack_frame(frame: int) -> void:
	hitbox.set_deferred("monitoring", frame >= hit_start_frame and frame <= hit_end_frame)


func _cancel_attack() -> void:
	hitbox.set_deferred("monitoring", false)
