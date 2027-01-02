extends CanvasLayer

const COLOR_HIGH := Color("6fd16f")
const COLOR_MID := Color("e0c050")
const COLOR_LOW := Color("e0605e")
const COLOR_MANA := Color("4a90e0")   # azul
const MID_THRESHOLD := 0.5
const LOW_THRESHOLD := 0.25
const TWEEN_TIME := 0.2
const FLASH_TIME := 0.3               # duración del parpadeo por falta de maná

@onready var root_control: Control = %Raiz
@onready var bar: ProgressBar = %BarraVida
@onready var value_label: Label = %Texto
@onready var mana_bar: ProgressBar = %BarraMana
@onready var mana_label: Label = %TextoMana

var fill_style := StyleBoxFlat.new()
var mana_fill_style := StyleBoxFlat.new()
var tween: Tween
var mana_tween: Tween
var flash_tween: Tween


func _ready() -> void:
	root_control.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_setup_styles()

	# Se espera un cuadro para que el jugador ya tenga sus componentes inicializados.
	await get_tree().process_frame
	var player := get_tree().get_first_node_in_group("jugador")
	if player == null:
		return

	var health := player.get("health") as HealthComponent
	if health:
		health.health_changed.connect(_on_health_changed)
		_update(health.current_health, health.max_health, false)

	var mana := player.get("mana") as ManaComponent
	if mana:
		mana.mana_changed.connect(_on_mana_changed)
		mana.spend_failed.connect(_flash_mana)
		_update_mana(mana.current_mana, mana.max_mana)


func _make_background() -> StyleBoxFlat:
	var background := StyleBoxFlat.new()
	background.bg_color = Color(0, 0, 0, 0.6)
	background.set_corner_radius_all(4)
	return background


func _setup_styles() -> void:
	fill_style.set_corner_radius_all(4)
	bar.add_theme_stylebox_override("background", _make_background())
	bar.add_theme_stylebox_override("fill", fill_style)

	mana_fill_style.bg_color = COLOR_MANA
	mana_fill_style.set_corner_radius_all(4)
	mana_bar.add_theme_stylebox_override("background", _make_background())
	mana_bar.add_theme_stylebox_override("fill", mana_fill_style)


# --- Vida ---------------------------------------------------------------------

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


# --- Maná ---------------------------------------------------------------------

func _on_mana_changed(current: float, maximum: float) -> void:
	_update_mana(current, maximum)


func _update_mana(current: float, maximum: float) -> void:
	mana_bar.max_value = maximum
	mana_label.text = "%d / %d" % [roundi(current), roundi(maximum)]

	# Al gastar (salto grande) la barra se desliza; al regenerar se mueve directo.
	if mana_tween:
		mana_tween.kill()
	if current < mana_bar.value - 1.0:
		mana_tween = create_tween()
		mana_tween.tween_property(mana_bar, "value", current, 0.15)
	else:
		mana_bar.value = current


func _flash_mana() -> void:
	if flash_tween:
		flash_tween.kill()
	mana_bar.modulate = Color(1.0, 0.45, 0.45)
	flash_tween = create_tween()
	flash_tween.tween_property(mana_bar, "modulate", Color.WHITE, FLASH_TIME)
