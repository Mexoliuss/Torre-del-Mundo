extends CharacterBody2D

@export var speed: float = 100.0
@export var starting_weapon: WeaponData

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var health: HealthComponent = $HealthComponent
@onready var weapon_slot: Node2D = $slotArma
@onready var hurtbox: HurtBox = $HurtBox
@onready var status: StatusComponent = $StatusComponent
@onready var mana: ManaComponent = $ManaComponent

const HIT_START_FRAME := 2 #primer cuadro con daño activo
const HIT_END_FRAME := 3 # Ultimo cuadro con daño activo
const ATTACK_MOVE_FACTOR := 0.0 # 0 = quieto al atacar, 0.3 = se mueve lento
const HURT_ANIM := "Hurt"
const DEATH_ANIM := "Death"
const KNOCKBACK_SPEED := 140.0
const KNOCKBACK_DECAY := 600.0

var facing: String = "right"
var is_attacking := false
var weapon: Weapon
var is_hurt := false
var is_dead := false
var knockback := Vector2.ZERO
var hit_direction := Vector2.ZERO

func _ready() -> void:
	hurtbox.hit_received.connect(_on_hit_received)
	health.damaged.connect(_on_damaged)
	health.died.connect(_on_died)
	sprite.animation_changed.connect(_sync_weapon)
	sprite.frame_changed.connect(_sync_weapon)
	sprite.animation_finished.connect(_on_animation_finished)
	GameState.weapon_equipped.connect(equip)
	status.effect_started.connect(func(effect): modulate = effect.tint)
	status.effect_ended.connect(func(_effect): modulate = Color.WHITE)
	
	if GameState.equipped_weapon == null:
		GameState.equipped_weapon = starting_weapon
	equip(GameState.equipped_weapon)

func equip(data: WeaponData) -> void:
	if weapon:
		weapon.queue_free()
		weapon = null
	if data == null or data.weapon_scene == null:
		return
	weapon = data.weapon_scene.instantiate() as Weapon
	weapon_slot.add_child(weapon)
	weapon.setup(data)
	_sync_weapon()

func _unhandled_input(event: InputEvent) -> void:
	if is_hurt or is_dead:
		return
	
	if event.is_action_pressed("attack") and not is_attacking:
		_attack()
		
func _attack() -> void:
	if weapon == null:
		return
	var mouse_position := get_global_mouse_position()
	if absf(mouse_position.x - global_position.x) > 2.0:
		facing = "left" if mouse_position.x < global_position.x else "right"

	weapon.aim_at(mouse_position)
	var anim := weapon.get_attack_animation(global_position)
	if not sprite.sprite_frames.has_animation(anim):
		anim = "%s_%s" % [weapon.attack_type, facing]   # sin versión diagonal, usa izquierda o derecha
	if not sprite.sprite_frames.has_animation(anim):
		return
	if not mana.spend(weapon.data.mana_cost):
		return
	is_attacking = true
	sprite.play(anim)
	is_attacking = true
	sprite.play(anim)
	
func _sync_weapon() -> void:
	if weapon:
		weapon.sync(sprite.animation, sprite.frame)
	
func _on_frame_changed() -> void:
	if not is_attacking:
		return

func _on_animation_finished() -> void:
	if is_dead:
		return
	if is_hurt:
		is_hurt = false
		hurtbox.invulnerable = false
	is_attacking = false

func _physics_process(_delta: float) -> void:
	if is_hurt or is_dead:
		velocity = knockback
		knockback = knockback.move_toward(Vector2.ZERO, KNOCKBACK_DECAY * _delta)
		move_and_slide()
		return
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var factor := ATTACK_MOVE_FACTOR if is_attacking else 1.0
	velocity = direction * speed * factor
	move_and_slide()
	
	if not is_attacking:
		_update_animation(direction)


func _update_animation(direction: Vector2) -> void:
	var moving := direction != Vector2.ZERO

	if moving:
		if direction.x > 0.0:
			facing = "right" 
		else:
			if direction.x < 0.0:
				facing = "left"

	var prefix := "Walk_" if moving else "Idle_"
	_play(prefix + facing)

func _on_hit_received(hitbox: HitBox) -> void:
	hit_direction = (global_position - hitbox.get_source_position()).normalized()
	if hit_direction == Vector2.ZERO:
		hit_direction = Vector2.LEFT if facing == "right" else Vector2.RIGHT


func _on_damaged(_amount: int) -> void:
	if health.is_dead():
		return   # si el golpe mata, se encarga _on_died
	is_hurt = true
	is_attacking = false
	hurtbox.invulnerable = true
	knockback = hit_direction * KNOCKBACK_SPEED
	sprite.play("%s_%s" % [HURT_ANIM, facing])


func _on_died() -> void:
	is_dead = true
	is_hurt = false
	is_attacking = false
	hurtbox.invulnerable = true
	knockback = hit_direction * KNOCKBACK_SPEED
	sprite.play("%s_%s" % [DEATH_ANIM, facing])

func _play(anim: String) -> void:
	if sprite.animation != anim:
		sprite.play(anim)
