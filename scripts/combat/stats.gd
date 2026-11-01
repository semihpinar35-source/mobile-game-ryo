class_name CharacterStats
extends Node

signal hp_changed(current_hp: float, max_hp: float)
signal mp_changed(current_mp: float, max_mp: float)
signal exp_changed(current_exp: int, max_exp: int)
signal leveled_up(new_level: int)
signal died()

@export_group("Temel Özellikler")
@export var character_name: String = "Hero"
@export var max_hp: float = 100.0
@export var max_mp: float = 50.0
@export var attack_power: float = 20.0
@export var defense: float = 5.0

@export_group("Gelişim (Progression)")
@export var level: int = 1
@export var current_exp: int = 0
@export var exp_to_next_level: int = 100

var current_hp: float
var current_mp: float
var is_dead: bool = false

func _ready() -> void:
	current_hp = max_hp
	current_mp = max_mp
	hp_changed.emit(current_hp, max_hp)
	mp_changed.emit(current_mp, max_mp)
	exp_changed.emit(current_exp, exp_to_next_level)

func take_damage(raw_damage: float) -> float:
	if is_dead:
		return 0.0
	
	# Basit savunma formülü
	var actual_damage: float = max(1.0, raw_damage - defense)
	current_hp = max(0.0, current_hp - actual_damage)
	hp_changed.emit(current_hp, max_hp)
	
	if current_hp <= 0.0:
		is_dead = true
		died.emit()
	
	return actual_damage

func heal(amount: float) -> void:
	if is_dead:
		return
	current_hp = min(max_hp, current_hp + amount)
	hp_changed.emit(current_hp, max_hp)

func gain_exp(amount: int) -> void:
	if is_dead:
		return
	current_exp += amount
	while current_exp >= exp_to_next_level:
		current_exp -= exp_to_next_level
		level_up()
	exp_changed.emit(current_exp, exp_to_next_level)

func level_up() -> void:
	level += 1
	exp_to_next_level = int(exp_to_next_level * 1.5)
	max_hp += 20.0
	current_hp = max_hp
	max_mp += 10.0
	current_mp = max_mp
	attack_power += 5.0
	defense += 2.0
	leveled_up.emit(level)
	hp_changed.emit(current_hp, max_hp)
	mp_changed.emit(current_mp, max_mp)
