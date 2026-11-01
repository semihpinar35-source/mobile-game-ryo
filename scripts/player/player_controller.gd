class_name PlayerController
extends CharacterBody3D

@export_group("Hareket Ayarları")
@export var speed: float = 6.0
@export var rotation_speed: float = 12.0
@export var dash_speed: float = 16.0
@export var dash_duration: float = 0.25

@export_group("Referanslar")
@export var hud_path: NodePath
@export var camera_pivot_path: NodePath

@onready var stats: CharacterStats = $Stats
@onready var visual_model: Node3D = $VisualModel
@onready var weapon_pivot: Node3D = $VisualModel/WeaponPivot
@onready var attack_timer: Timer = $AttackTimer
@onready var dash_timer: Timer = $DashTimer

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity", 9.8)
var hud: MobileHUD
var camera_pivot: Node3D

var is_attacking: bool = false
var is_dashing: bool = false
var dash_direction: Vector3 = Vector3.FORWARD
var can_attack: bool = true

func _ready() -> void:
	if attack_timer:
		attack_timer.timeout.connect(_on_attack_timer_timeout)
	if dash_timer:
		dash_timer.timeout.connect(_on_dash_timer_timeout)

	if hud_path:
		hud = get_node_or_null(hud_path) as MobileHUD
		if hud:
			hud.connect_player_stats(stats)
			hud.attack_pressed.connect(attack)
			hud.dodge_pressed.connect(dash)
	
	if camera_pivot_path:
		camera_pivot = get_node_or_null(camera_pivot_path)

func _physics_process(delta: float) -> void:
	# Yerçekimi uygula
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = 0.0

	# Dash durumu
	if is_dashing:
		velocity.x = dash_direction.x * dash_speed
		velocity.z = dash_direction.z * dash_speed
		move_and_slide()
		return

	# Girdi al (Mobil Joystick veya PC Klavye tuşları)
	var input_dir := Vector2.ZERO
	if hud:
		input_dir = hud.get_movement_vector()

	# Eğer joystick kullanılmıyorsa klavyeden WASD / Ok tuşlarını kontrol et (PC testi için)
	if input_dir.length_squared() < 0.01:
		input_dir = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")

	var move_direction := Vector3.ZERO
	
	if input_dir.length_squared() > 0.01:
		# Kamera yönüne göre hareket hesapla
		var cam_basis := Basis.IDENTITY
		if camera_pivot:
			cam_basis = camera_pivot.global_transform.basis
		elif get_viewport().get_camera_3d():
			cam_basis = get_viewport().get_camera_3d().global_transform.basis

		var forward := -cam_basis.z
		var right := cam_basis.x
		forward.y = 0.0
		right.y = 0.0
		forward = forward.normalized()
		right = right.normalized()

		move_direction = (right * input_dir.x + forward * (-input_dir.y)).normalized()

	# Hız ve dönüş hesaplamaları
	if move_direction.length_squared() > 0.01:
		velocity.x = move_direction.x * speed
		velocity.z = move_direction.z * speed

		# Karakteri hareket yönüne doğru yumuşakça döndür
		var target_angle = atan2(move_direction.x, move_direction.z)
		visual_model.rotation.y = lerp_angle(visual_model.rotation.y, target_angle, rotation_speed * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, speed * 8.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, speed * 8.0 * delta)

	move_and_slide()

func attack() -> void:
	if not can_attack or is_dashing:
		return
	
	can_attack = false
	is_attacking = true
	
	# Silah savurma animasyonu (Procedural Tween)
	if weapon_pivot:
		var tween = create_tween()
		tween.tween_property(weapon_pivot, "rotation:y", deg_to_rad(90.0), 0.1)
		tween.parallel().tween_property(weapon_pivot, "rotation:z", deg_to_rad(-45.0), 0.1)
		tween.tween_property(weapon_pivot, "rotation:y", deg_to_rad(-60.0), 0.15)
		tween.parallel().tween_property(weapon_pivot, "rotation:z", deg_to_rad(20.0), 0.15)
		tween.tween_property(weapon_pivot, "rotation", Vector3.ZERO, 0.15)
	
	attack_timer.start(0.4)

func dash() -> void:
	if is_dashing:
		return
	
	is_dashing = true
	dash_direction = -visual_model.global_transform.basis.z.normalized()
	dash_timer.start(dash_duration)

func _on_attack_timer_timeout() -> void:
	can_attack = true
	is_attacking = false

func _on_dash_timer_timeout() -> void:
	is_dashing = false
