class_name BattleHUD
extends CanvasLayer

signal skill_selected(skill_index: int)
signal auto_toggled(is_auto: bool)
signal speed_toggled(is_double_speed: bool)
signal restart_requested()
signal surrender_requested()

@onready var hero_name_label: Label = $BottomPanel/Margin/HBox/ActiveHeroBox/HeroName
@onready var target_info_label: Label = $TopPanel/TargetInfoLabel
@onready var state_banner: Label = $CenterBanner/StateLabel

@onready var skill_btn_1: Button = $BottomPanel/Margin/HBox/SkillButtons/Skill1
@onready var skill_btn_2: Button = $BottomPanel/Margin/HBox/SkillButtons/Skill2
@onready var skill_btn_3: Button = $BottomPanel/Margin/HBox/SkillButtons/Skill3

@onready var auto_btn: Button = $TopPanel/RightControls/AutoButton
@onready var speed_btn: Button = $TopPanel/RightControls/SpeedButton
@onready var surrender_btn: Button = $TopPanel/RightControls/SurrenderButton

@onready var surrender_modal: Control = $SurrenderModal
@onready var confirm_surrender_btn: Button = $SurrenderModal/Panel/VBox/Buttons/ConfirmButton
@onready var cancel_surrender_btn: Button = $SurrenderModal/Panel/VBox/Buttons/CancelButton

@onready var end_screen: Control = $EndScreen
@onready var end_title: Label = $EndScreen/VBox/ResultTitle
@onready var end_subtitle: Label = $EndScreen/VBox/ResultSubtitle
@onready var restart_btn: Button = $EndScreen/VBox/RestartButton
@onready var menu_btn: Button = $EndScreen/VBox/MenuButton

var is_auto: bool = false
var is_double_speed: bool = false

func _ready() -> void:
	skill_btn_1.pressed.connect(func(): skill_selected.emit(0))
	skill_btn_2.pressed.connect(func(): skill_selected.emit(1))
	skill_btn_3.pressed.connect(func(): skill_selected.emit(2))
	
	auto_btn.pressed.connect(_on_auto_pressed)
	speed_btn.pressed.connect(_on_speed_pressed)
	restart_btn.pressed.connect(func(): restart_requested.emit())
	if menu_btn:
		menu_btn.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/menu/main_menu.tscn"))
	
	if surrender_btn:
		surrender_btn.pressed.connect(func(): surrender_modal.visible = true)
	if confirm_surrender_btn:
		confirm_surrender_btn.pressed.connect(func(): 
			surrender_modal.visible = false
			surrender_requested.emit()
		)
	if cancel_surrender_btn:
		cancel_surrender_btn.pressed.connect(func(): surrender_modal.visible = false)
	
	surrender_modal.visible = false
	end_screen.visible = false

func set_active_hero(hero: BattleUnit) -> void:
	if not hero:
		$BottomPanel.visible = false
		return
	$BottomPanel.visible = true
	hero_name_label.text = hero.unit_name
	
	_update_skill_button(skill_btn_1, hero.skill_names[0], hero.skill_current_cooldowns[0])
	_update_skill_button(skill_btn_2, hero.skill_names[1], hero.skill_current_cooldowns[1])
	_update_skill_button(skill_btn_3, hero.skill_names[2], hero.skill_current_cooldowns[2])

func _update_skill_button(btn: Button, skill_name: String, cooldown: int) -> void:
	if cooldown > 0:
		btn.text = "%s\n(%d Tur)" % [skill_name, cooldown]
		btn.disabled = true
	else:
		btn.text = "%s\n(HAZIR)" % skill_name
		btn.disabled = false

func set_skills_enabled(enabled: bool) -> void:
	skill_btn_1.disabled = not enabled
	skill_btn_2.disabled = not enabled
	skill_btn_3.disabled = not enabled

func set_target_info(target: BattleUnit) -> void:
	if target and not target.is_dead:
		target_info_label.text = "🎯 HEDEF: %s (Can: %d / %d)" % [target.unit_name, int(target.current_hp), int(target.max_hp)]
		target_info_label.modulate = Color(1.0, 0.4, 0.4)
	else:
		target_info_label.text = "🎯 Bir Düşmana Dokunup Hedef Seçin"
		target_info_label.modulate = Color.WHITE

func show_banner(msg: String, duration: float = 1.0) -> void:
	state_banner.text = msg
	state_banner.visible = true
	var tween: Tween = create_tween()
	tween.tween_interval(duration)
	tween.tween_callback(func(): state_banner.visible = false)

func show_game_over(won: bool, subtitle_text: String = "") -> void:
	end_screen.visible = true
	if won:
		end_title.text = "🏆 ZAFER!"
		end_title.modulate = Color(0.2, 1.0, 0.3)
		if end_subtitle:
			end_subtitle.text = "Tüm düşmanlar mağlup edildi!" if subtitle_text.is_empty() else subtitle_text
	else:
		end_title.text = "💀 YENİLGİ..."
		end_title.modulate = Color(1.0, 0.2, 0.2)
		if end_subtitle:
			end_subtitle.text = "Takımınız mağlup oldu!" if subtitle_text.is_empty() else subtitle_text

func _on_auto_pressed() -> void:
	is_auto = not is_auto
	auto_btn.text = "AUTO: AÇIK" if is_auto else "AUTO: KAPALI"
	auto_btn.modulate = Color.GOLD if is_auto else Color.WHITE
	auto_toggled.emit(is_auto)

func _on_speed_pressed() -> void:
	is_double_speed = not is_double_speed
	speed_btn.text = "2X HIZ" if is_double_speed else "1X HIZ"
	Engine.time_scale = 2.0 if is_double_speed else 1.0
	speed_toggled.emit(is_double_speed)
