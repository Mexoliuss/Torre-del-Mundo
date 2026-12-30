extends CanvasLayer

const COLOR_HIGH := Color("6fd16f")   # más de la mitad de vida
const COLOR_MID := Color("e0c050")    # entre un cuarto y la mitad
const COLOR_LOW := Color("e0605e")    # menos de un cuarto
const MID_THRESHOLD := 0.5
const LOW_THRESHOLD := 0.25
const TWEEN_TIME := 0.2               # segundos que tarda la barra en moverse

@onready var root_control: Control = %Raiz
@onready var bar: ProgressBar = %BarraVida
@onready var value_label: Label = %Texto

var fill_style := StyleBoxFlat.new()
var tween: Tween


func _ready() -> void:
	root_control.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_setup_styles()

	# Se espera un cuadro para que el jugador y su vida ya estén inicializados.
	await get_tree().process_frame
	var player := get_tree().get_first_node_in_group("jugador")
	if player == null:
		return
	var health := player.get("health") as HealthComponent
	if health == null:
		return
	health.health_changed.connect(_on_health_changed)
	_update(health.current_health, health.max_health, false)


func _setup_styles() -> void:
	var background := StyleBoxFlat.new()
	background.bg_color = Color(0, 0, 0, 0.6)
	background.set_corner_radius_all(4)
	fill_style.set_corner_radius_all(4)
	bar.add_theme_stylebox_override("background", background)
	bar.add_theme_stylebox_override("fill", fill_style)


func _on_health_changed(current: int, maximum: int) -> void:
	_update(current, maximum, true)


func _update(current: int, maximum: int, animate: bool) -> void:
	bar.max_value = maximum
	value_label.text = "%d / %d" % [current, maximum]

	var ratio := float(current) / maximum if maximum > 0 else 0.0
	if ratio > MID_THRESHOLD:
		fill_style.bg_color = COLOR_HIGH
	elif ratio > LOW_THRESHOLD:
		fill_style.bg_color = COLOR_MID
	else:
		fill_style.bg_color = COLOR_LOW

	if tween:
		tween.kill()
	if animate:
		tween = create_tween()
		tween.tween_property(bar, "value", current, TWEEN_TIME)
	else:
		bar.value = current
