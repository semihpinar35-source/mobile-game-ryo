class_name BattleManager
extends Node3D

enum BattleState { TICKING, PLAYER_INPUT, EXECUTING, GAME_OVER }

@export var heroes_container_path: NodePath
@export var enemies_container_path: NodePath
@export var hud_path: NodePath

var heroes: Array[BattleUnit] = []
var enemies: Array[BattleUnit] = []
var all_units: Array[BattleUnit] = []

var active_unit: BattleUnit = null
var selected_target: BattleUnit = null
var current_state: BattleState = BattleState.TICKING
var is_auto: bool = false

var hud: BattleHUD

func _ready() -> void:
	if hud_path:
		hud = get_node_or_null(hud_path) as BattleHUD
		if hud:
			hud.skill_selected.connect(_on_skill_selected)
			hud.auto_toggled.connect(func(auto_val): is_auto = auto_val; _check_auto_turn())
			hud.restart_requested.connect(_restart_battle)
	
	_gather_units()
	_select_default_target()
	
	# Kısa bir açılış molasından sonra savaşı başlat
	var timer := get_tree().create_timer(0.6)
	timer.timeout.connect(start_turn_tick)

func _gather_units() -> void:
	heroes.clear()
	enemies.clear()
	all_units.clear()
	
	if heroes_container_path:
		var hero_node = get_node_or_null(heroes_container_path)
		if hero_node:
			for child in hero_node.get_children():
				if child is BattleUnit:
					heroes.append(child)
					all_units.append(child)
					child.unit_clicked.connect(_on_unit_clicked)
					child.died.connect(_on_unit_died)
	
	if enemies_container_path:
		var enemy_node = get_node_or_null(enemies_container_path)
		if enemy_node:
			for child in enemy_node.get_children():
				if child is BattleUnit:
					enemies.append(child)
					all_units.append(child)
					child.unit_clicked.connect(_on_unit_clicked)
					child.died.connect(_on_unit_died)

func _select_default_target() -> void:
	for enemy in enemies:
		if not enemy.is_dead:
			_set_selected_target(enemy)
			break

func _set_selected_target(target: BattleUnit) -> void:
	if selected_target:
		selected_target.set_selected(false)
	
	selected_target = target
	if selected_target:
		selected_target.set_selected(true)
	
	if hud:
		hud.set_target_info(selected_target)

func _on_unit_clicked(clicked_unit: BattleUnit) -> void:
	# Yalnızca düşmanlar hedef olarak seçilebilir
	if not clicked_unit.is_hero and not clicked_unit.is_dead:
		_set_selected_target(clicked_unit)

func _on_unit_died(unit: BattleUnit) -> void:
	if unit == selected_target:
		_select_default_target()
	_check_battle_end()

# --- SIRA (TURN METER) DÖNGÜSÜ ---

func start_turn_tick() -> void:
	if current_state == BattleState.GAME_OVER:
		return
	
	current_state = BattleState.TICKING
	if hud:
		hud.set_active_hero(null)
	
	# Sırası gelen birim var mı kontrol et
	var ready_units: Array[BattleUnit] = []
	for unit in all_units:
		if not unit.is_dead and unit.turn_meter >= 100.0:
			ready_units.append(unit)
	
	# Eğer sırası gelen yoksa tüm birimlerin turn meter'ını hızları oranında artır
	while ready_units.is_empty():
		for unit in all_units:
			if not unit.is_dead:
				unit.advance_turn_meter()
				if unit.turn_meter >= 100.0:
					ready_units.append(unit)
	
	# Turn meter'ı en yüksek olan veya eşitlikte en hızlı olan birimi seç
	ready_units.sort_custom(func(a, b): 
		if is_equal_approx(a.turn_meter, b.turn_meter):
			return a.speed > b.speed
		return a.turn_meter > b.turn_meter
	)
	
	active_unit = ready_units[0]
	active_unit.start_turn()
	
	if active_unit.is_hero:
		_start_hero_turn()
	else:
		_start_enemy_turn()

func _start_hero_turn() -> void:
	current_state = BattleState.PLAYER_INPUT
	if hud:
		hud.set_active_hero(active_unit)
		hud.show_banner("%s Hamle Yapıyor!" % active_unit.unit_name, 0.8)
	
	_check_auto_turn()

func _check_auto_turn() -> void:
	if is_auto and current_state == BattleState.PLAYER_INPUT and active_unit and active_unit.is_hero:
		var timer := get_tree().create_timer(0.4)
		timer.timeout.connect(func():
			if current_state == BattleState.PLAYER_INPUT:
				# En güçlü hazır yeteneği seç (Skill 3 > Skill 2 > Skill 1)
				var chosen_skill := 0
				if active_unit.skill_current_cooldowns[2] == 0:
					chosen_skill = 2
				elif active_unit.skill_current_cooldowns[1] == 0:
					chosen_skill = 1
				_on_skill_selected(chosen_skill)
		)

func _start_enemy_turn() -> void:
	current_state = BattleState.EXECUTING
	if hud:
		hud.set_active_hero(null)
		hud.show_banner("%s Saldırıyor..." % active_unit.unit_name, 0.8)
	
	# Düşman düşünme süresi
	var timer := get_tree().create_timer(0.6)
	timer.timeout.connect(_execute_enemy_action)

# --- YETENEK VE SALDIRI ÇALIŞTIRMA ---

func _on_skill_selected(skill_index: int) -> void:
	if current_state != BattleState.PLAYER_INPUT or not active_unit or not active_unit.is_hero:
		return
	
	if active_unit.skill_current_cooldowns[skill_index] > 0:
		return
		
	# Eğer hedef ölmüşse veya seçilmemişse yeni bir canlı hedef seç
	if not selected_target or selected_target.is_dead:
		_select_default_target()
	
	if not selected_target:
		return
	
	current_state = BattleState.EXECUTING
	if hud:
		hud.set_skills_enabled(false)
	
	match skill_index:
		0: # A1: Temel Saldırı
			_execute_melee_attack(active_unit, selected_target, 1.0)
		1: # A2: Güçlü Vuruş
			active_unit.skill_current_cooldowns[1] = active_unit.skill_max_cooldowns[1]
			_execute_melee_attack(active_unit, selected_target, 1.8)
		2: # A3: Takım Desteği / Alan Vuruşu
			active_unit.skill_current_cooldowns[2] = active_unit.skill_max_cooldowns[2]
			_execute_team_skill(active_unit)

func _execute_enemy_action() -> void:
	if not active_unit or active_unit.is_dead:
		_end_current_turn()
		return
	
	# Yaşayan bir kahraman hedef seç
	var living_heroes: Array[BattleUnit] = []
	for h in heroes:
		if not h.is_dead:
			living_heroes.append(h)
	
	if living_heroes.is_empty():
		_check_battle_end()
		return
	
	# En az canı kalan kahramana odaklan (Akıllı AI)
	living_heroes.sort_custom(func(a, b): return a.current_hp < b.current_hp)
	var target_hero := living_heroes[0]
	
	# Yetenek seç (Hazırsa Skill 2, değilse Skill 1)
	var multiplier := 1.0
	if active_unit.skill_current_cooldowns[1] == 0:
		active_unit.skill_current_cooldowns[1] = active_unit.skill_max_cooldowns[1]
		multiplier = 1.6
	
	_execute_melee_attack(active_unit, target_hero, multiplier)

func _execute_melee_attack(attacker: BattleUnit, target: BattleUnit, damage_multiplier: float) -> void:
	attacker.play_melee_attack(
		target,
		func(): # Vuruş Anı
			var is_crit = randf() < attacker.crit_chance
			var damage = attacker.attack_power * damage_multiplier * (attacker.crit_multiplier if is_crit else 1.0)
			target.take_damage(damage, is_crit),
		func(): # Geri Dönüş Tamamlandı
			_end_current_turn()
	)

func _execute_team_skill(caster: BattleUnit) -> void:
	caster.play_aoe_attack(
		func(): # Ortada Efekt Anı
			# Takımdaki herkese can bas ve karşıdaki tüm düşmanlara alan hasarı vur
			for h in heroes:
				if not h.is_dead:
					h.heal(caster.attack_power * 1.2)
			for e in enemies:
				if not e.is_dead:
					e.take_damage(caster.attack_power * 0.8, false),
		func(): # Yerine Dönüş
			_end_current_turn()
	)

func _end_current_turn() -> void:
	if active_unit:
		active_unit.end_turn()
		active_unit = null
	
	if not _check_battle_end():
		var delay := get_tree().create_timer(0.3)
		delay.timeout.connect(start_turn_tick)

func _check_battle_end() -> bool:
	var living_heroes_count := 0
	for h in heroes:
		if not h.is_dead:
			living_heroes_count += 1
	
	var living_enemies_count := 0
	for e in enemies:
		if not e.is_dead:
			living_enemies_count += 1
	
	if living_enemies_count == 0:
		current_state = BattleState.GAME_OVER
		if hud:
			hud.show_game_over(true)
		return true
	elif living_heroes_count == 0:
		current_state = BattleState.GAME_OVER
		if hud:
			hud.show_game_over(false)
		return true
	
	return false

func _restart_battle() -> void:
	get_tree().reload_current_scene()
