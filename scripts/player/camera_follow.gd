class_name CameraFollow
extends Node3D

@export var target_node: NodePath
@export var offset: Vector3 = Vector3(0, 7.5, 9.0)
@export var look_target_offset: Vector3 = Vector3(0, 1.0, 0)
@export var smooth_speed: float = 6.0

var target: Node3D

func _ready() -> void:
	if target_node:
		target = get_node_or_null(target_node) as Node3D

func _physics_process(delta: float) -> void:
	if not target:
		return
	
	var desired_position = target.global_position + offset
	global_position = global_position.lerp(desired_position, smooth_speed * delta)
	
	var look_pos = target.global_position + look_target_offset
	look_at(look_pos, Vector3.UP)
