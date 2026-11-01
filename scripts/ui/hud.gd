class_name MobileHUD
extends CanvasLayer

signal attack_pressed()
signal dodge_pressed()

@onready var health_bar: ProgressBar = $SafeArea/TopLeft/VBox/HealthBar
@onready var mana_bar: ProgressBar = $SafeArea/TopLeft/VBox/ManaBar
@onready var level_label: Label = $SafeArea/TopLeft/VBox/LevelLabel
@onready var joystick: MobileJoystick = $SafeArea/BottomLeft/VirtualJoystick
@onready var attack_btn: Button = $SafeArea/BottomRight/ActionButtons/AttackButton
@onready var dodge_btn: Button = $SafeArea/BottomRight/ActionButtons/DodgeButton

func _ready() -> void:
	if attack_btn:
		attack_btn.pressed.connect(func(): attack_pressed.emit())
	if dodge_btn:
		dodge_btn.pressed.connect(func(): dodge_pressed.emit())

func connect_player_stats(stats: CharacterStats) -> void:
	if not stats:
		return
	stats.hp_changed.connect(_on_hp_changed)
	stats.mp_changed.connect(_on_mp_changed)
	stats.leveled_up.connect(_on_leveled_up)
	_on_hp_changed(stats.current_hp, stats.max_hp)
	_on_mp_changed(stats.current_mp, stats.max_mp)
	_on_leveled_up(stats.level)

func _on_hp_changed(current: float, maximum: float) -> void:
	if health_bar:
		health_bar.max_value = maximum
		health_bar.value = current

func _on_mp_changed(current: float, maximum: float) -> void:
	if mana_bar:
		mana_bar.max_value = maximum
		mana_bar.value = current

func _on_leveled_up(lvl: int) -> void:
	if level_label:
		level_label.text = "Lv. " + str(lvl)

func get_movement_vector() -> Vector2:
	if joystick:
		return joystick.get_vector()
	return Vector2.ZERO
