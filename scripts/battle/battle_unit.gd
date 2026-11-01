class_name BattleUnit
extends Node3D

signal unit_clicked(unit: BattleUnit)
signal died(unit: BattleUnit)

@export_group("Birim Bilgileri")
@export var unit_name: String = "Savaşçı"
@export var is_hero: bool = true
@export var max_hp: float = 200.0
@export var attack_power: float = 40.0
@export var defense: float = 12.0
@export var speed: float = 22.0
@export var crit_chance: float = 0.25
@export var crit_multiplier: float = 1.5

@export_group("Görsel Renk")
@export var model_color: Color = Color(0.2, 0.5, 0.9, 1.0)

var current_hp: float
var turn_meter: float = 0.0
var is_dead: bool = false
var home_position: Vector3

# Yetenek Bekleme Süreleri [A1, A2, A3]
var skill_names: Array[String] = ["Temel Saldırı", "Güçlü Vuruş", "Takım Desteği"]
var skill_descriptions: Array[String] = [
	"Hedefe tekli kılıç darbesi vurur (Bekleme süresiz).",
	"Hedefe %170 ağır hasar vurur (3 tur bekleme).",
	"Tüm takımı %30 iyileştirir veya zırh artırır (4 tur bekleme)."
]
var skill_max_cooldowns: Array[int] = [0, 3, 4]
var skill_current_cooldowns: Array[int] = [0, 0, 0]

@onready var click_area: Area3D = $ClickArea
@onready var visual_model: Node3D = $VisualModel
@onready var body_mesh: MeshInstance3D = $VisualModel/Body
@onready var weapon_pivot: Node3D = $VisualModel/WeaponPivot
@onready var selection_ring: MeshInstance3D = $SelectionRing
@onready var turn_indicator: MeshInstance3D = $TurnIndicator
@onready var overhead_label: Label3D = $Overhead/Label3D
@onready var hp_bar_fill: MeshInstance3D = $Overhead/HpBar/Fill
@onready var meter_bar_fill: MeshInstance3D = $Overhead/MeterBar/Fill

var body_material: StandardMaterial3D

func _ready() -> void:
	home_position = global_position
	current_hp = max_hp
	
	if click_area:
		click_area.input_event.connect(_on_click_area_input_event)
	
	# Renk materyalini çoğalt ve uygula
	if body_mesh and body_mesh.get_surface_override_material(0):
		body_material = body_mesh.get_surface_override_material(0).duplicate()
	else:
		body_material = StandardMaterial3D.new()
	body_material.albedo_color = model_color
	body_mesh.set_surface_override_material(0, body_material)
	
	set_selected(false)
	set_active_turn(false)
	update_overhead_ui()

func _on_click_area_input_event(_camera: Camera3D, event: InputEvent, _position: Vector3, _normal: Vector3, _shape_idx: int) -> void:
	if is_dead:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		unit_clicked.emit(self)
	elif event is InputEventScreenTouch and event.pressed:
		unit_clicked.emit(self)

func set_selected(selected: bool) -> void:
	if selection_ring:
		selection_ring.visible = selected

func set_active_turn(active: bool) -> void:
	if turn_indicator:
		turn_indicator.visible = active

func update_overhead_ui() -> void:
	if overhead_label:
		overhead_label.text = "%s\n%d / %d" % [unit_name, int(current_hp), int(max_hp)]
	
	var hp_ratio: float = clampf(current_hp / max_hp, 0.0, 1.0)
	if hp_bar_fill:
		hp_bar_fill.scale.x = hp_ratio
		hp_bar_fill.position.x = -0.5 * (1.0 - hp_ratio)
		
	var meter_ratio: float = clampf(turn_meter / 100.0, 0.0, 1.0)
	if meter_bar_fill:
		meter_bar_fill.scale.x = meter_ratio
		meter_bar_fill.position.x = -0.5 * (1.0 - meter_ratio)

func advance_turn_meter() -> void:
	if is_dead:
		return
	turn_meter = minf(100.0, turn_meter + speed)
	update_overhead_ui()

func start_turn() -> void:
	set_active_turn(true)
	# Bekleme sürelerini 1 tur düşür
	for i in range(skill_current_cooldowns.size()):
		if skill_current_cooldowns[i] > 0:
			skill_current_cooldowns[i] -= 1

func end_turn() -> void:
	turn_meter = 0.0
	set_active_turn(false)
	update_overhead_ui()

# --- HASAR ALMA VE İYİLEŞTİRME ---

func take_damage(raw_damage: float, is_crit: bool = false) -> void:
	if is_dead:
		return
		
	var actual_damage: float = maxf(5.0, raw_damage - (defense * 0.4))
	current_hp = maxf(0.0, current_hp - actual_damage)
	
	# Uçan Hasar Yazısı Spawn Et
	_spawn_floating_text(str(int(actual_damage)), Color.YELLOW if is_crit else Color.WHITE, is_crit)
	
	# Hasar Alma Efekti (Kırmızı parlama ve sarsılma)
	_play_hit_reaction()
	update_overhead_ui()
	
	if current_hp <= 0.0:
		die()

func heal(amount: float) -> void:
	if is_dead:
		return
	var heal_amount: float = minf(max_hp - current_hp, amount)
	current_hp = minf(max_hp, current_hp + amount)
	_spawn_floating_text("+" + str(int(heal_amount)), Color(0.2, 0.9, 0.3), false)
	update_overhead_ui()

func die() -> void:
	is_dead = true
	turn_meter = 0.0
	set_selected(false)
	set_active_turn(false)
	update_overhead_ui()
	
	var tween: Tween = create_tween()
	tween.tween_property(visual_model, "rotation_degrees:x", 90.0, 0.4)
	tween.parallel().tween_property(visual_model, "position:y", -0.4, 0.4)
	tween.parallel().tween_property(self, "modulate:a", 0.3, 0.4)
	died.emit(self)

func _play_hit_reaction() -> void:
	var tween: Tween = create_tween()
	if body_material:
		tween.tween_property(body_material, "albedo_color", Color.RED, 0.08)
		tween.tween_property(body_material, "albedo_color", model_color, 0.15)
	
	# Geriye hafif sarsılma
	var knockback_dir: Vector3 = Vector3(0.3 if is_hero else -0.3, 0, 0)
	var jiggle: Tween = create_tween()
	jiggle.tween_property(visual_model, "position", knockback_dir, 0.08)
	jiggle.tween_property(visual_model, "position", Vector3.ZERO, 0.12)

func _spawn_floating_text(damage_text: String, text_color: Color, is_crit: bool) -> void:
	var float_scene: PackedScene = load("res://scenes/battle/floating_text.tscn")
	if float_scene:
		var float_obj: FloatingText = float_scene.instantiate() as FloatingText
		if float_obj:
			get_parent().add_child(float_obj)
			float_obj.global_position = global_position + Vector3(0, 2.2, 0)
			float_obj.start(damage_text, text_color, is_crit)

# --- RAID TARZI PROSEDÜREL SALDIRI ANİMASYONLARI ---

func play_melee_attack(target_unit: BattleUnit, on_hit: Callable, on_complete: Callable) -> void:
	var target_pos: Vector3 = target_unit.global_position
	var attack_stand_pos: Vector3 = target_pos + Vector3(-1.4 if is_hero else 1.4, 0, 0)
	
	var tween: Tween = create_tween()
	
	# 1. Hızlıca hedefe doğru atıl
	tween.tween_property(self, "global_position", attack_stand_pos, 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	
	# 2. Silahı savur
	tween.tween_callback(func():
		if weapon_pivot:
			var weapon_tween: Tween = create_tween()
			weapon_tween.tween_property(weapon_pivot, "rotation_degrees:y", 110.0, 0.08)
			weapon_tween.tween_property(weapon_pivot, "rotation_degrees:y", -30.0, 0.12)
			weapon_tween.tween_property(weapon_pivot, "rotation_degrees:y", 0.0, 0.1)
		on_hit.call()
	)
	
	# 3. Darbeden sonra azıcık bekle ve yerine geri dön
	tween.tween_interval(0.2)
	tween.tween_property(self, "global_position", home_position, 0.28).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	tween.tween_callback(on_complete)

func play_aoe_attack(on_hit: Callable, on_complete: Callable) -> void:
	var center_pos: Vector3 = Vector3.ZERO
	var tween: Tween = create_tween()
	
	# Ortaya zıpla
	tween.tween_property(self, "global_position", center_pos + Vector3(0, 1.2, 0), 0.25)
	tween.tween_property(self, "global_position", center_pos, 0.1)
	
	tween.tween_callback(func():
		if weapon_pivot:
			var weapon_tween: Tween = create_tween()
			weapon_tween.tween_property(weapon_pivot, "rotation_degrees:z", 360.0, 0.25)
			weapon_tween.tween_property(weapon_pivot, "rotation_degrees:z", 0.0, 0.05)
		on_hit.call()
	)
	
	tween.tween_interval(0.3)
	tween.tween_property(self, "global_position", home_position, 0.3)
	tween.tween_callback(on_complete)
