class_name MainMenu
extends Control

@onready var player_name_label: Label = $TopBar/Left/ProfileInfo/PlayerName
@onready var player_level_label: Label = $TopBar/Left/ProfileInfo/PlayerLevel
@onready var energy_label: Label = $TopBar/Right/EnergyBox/Label
@onready var gold_label: Label = $TopBar/Right/GoldBox/Label
@onready var gems_label: Label = $TopBar/Right/GemsBox/Label

@onready var battle_button: Button = $BottomActions/HBox/BattleButton
@onready var heroes_button: Button = $BottomActions/HBox/HeroesButton
@onready var logout_button: Button = $TopBar/Left/LogoutButton

@onready var heroes_modal: Control = $HeroesModal
@onready var close_heroes_button: Button = $HeroesModal/Panel/VBox/CloseButton

func _ready() -> void:
	_update_player_info()
	
	battle_button.pressed.connect(_on_battle_pressed)
	heroes_button.pressed.connect(_on_heroes_pressed)
	logout_button.pressed.connect(_on_logout_pressed)
	close_heroes_button.pressed.connect(func(): heroes_modal.visible = false)
	
	heroes_modal.visible = false

func _update_player_info() -> void:
	var player_data: Node = get_node_or_null("/root/PlayerData")
	if player_data:
		player_name_label.text = str(player_data.get("username"))
		player_level_label.text = "Lv. " + str(player_data.get("level"))
		energy_label.text = "%d/%d" % [player_data.get("energy"), player_data.get("max_energy")]
		gold_label.text = str(player_data.get("gold"))
		gems_label.text = str(player_data.get("gems"))

func _on_battle_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/battle/main_battle.tscn")

func _on_heroes_pressed() -> void:
	heroes_modal.visible = true

func _on_logout_pressed() -> void:
	var player_data: Node = get_node_or_null("/root/PlayerData")
	if player_data and player_data.has_method("logout"):
		player_data.logout()
	get_tree().change_scene_to_file("res://scenes/menu/login_screen.tscn")
