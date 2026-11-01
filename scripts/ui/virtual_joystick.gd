class_name MobileJoystick
extends Control

signal joystick_vector_changed(vector: Vector2)

@export var max_radius: float = 80.0
@export var deadzone: float = 0.15
@export var base_color: Color = Color(0.2, 0.2, 0.2, 0.4)
@export var tip_color: Color = Color(0.3, 0.6, 0.9, 0.7)
@export var border_color: Color = Color(1.0, 1.0, 1.0, 0.3)

var output_vector: Vector2 = Vector2.ZERO
var is_active: bool = false
var touch_index: int = -1
var tip_position: Vector2 = Vector2.ZERO

func _ready() -> void:
	custom_minimum_size = Vector2(max_radius * 2.5, max_radius * 2.5)

func _draw() -> void:
	var center: Vector2 = size / 2.0
	
	# Dış çerçeve ve temel daire
	draw_circle(center, max_radius, base_color)
	draw_arc(center, max_radius, 0.0, TAU, 32, border_color, 2.0, true)
	
	# İç tutamaç (Tip)
	var handle_pos: Vector2 = center + tip_position
	draw_circle(handle_pos, max_radius * 0.4, tip_color)
	draw_arc(handle_pos, max_radius * 0.4, 0.0, TAU, 24, Color.WHITE, 1.5, true)

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			if not is_active:
				is_active = true
				touch_index = event.index
				_update_joystick(event.position)
		elif event.index == touch_index:
			_reset_joystick()
	
	elif event is InputEventScreenDrag and event.index == touch_index:
		_update_joystick(event.position)
	
	# Fare ile PC üzerinde test desteği
	elif event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				is_active = true
				touch_index = 0
				_update_joystick(event.position)
			else:
				_reset_joystick()
				
	elif event is InputEventMouseMotion and is_active:
		_update_joystick(event.position)

func _update_joystick(touch_pos: Vector2) -> void:
	var center: Vector2 = size / 2.0
	var offset: Vector2 = touch_pos - center
	var distance: float = offset.length()
	
	if distance > max_radius:
		offset = offset.normalized() * max_radius
	
	tip_position = offset
	
	var normalized_dist: float = offset.length() / max_radius
	if normalized_dist < deadzone:
		output_vector = Vector2.ZERO
	else:
		output_vector = offset.normalized() * ((normalized_dist - deadzone) / (1.0 - deadzone))
	
	joystick_vector_changed.emit(output_vector)
	queue_redraw()

func _reset_joystick() -> void:
	is_active = false
	touch_index = -1
	tip_position = Vector2.ZERO
	output_vector = Vector2.ZERO
	joystick_vector_changed.emit(output_vector)
	queue_redraw()

func get_vector() -> Vector2:
	return output_vector
