class_name LoginScreen
extends Control

@onready var username_input: LineEdit = $Center/Card/VBox/UsernameInput
@onready var password_input: LineEdit = $Center/Card/VBox/PasswordInput
@onready var login_button: Button = $Center/Card/VBox/LoginButton
@onready var auto_fill_button: Button = $Center/Card/VBox/AutoFillButton
@onready var error_label: Label = $Center/Card/VBox/ErrorLabel
@onready var card: PanelContainer = $Center/Card

func _ready() -> void:
	login_button.pressed.connect(_on_login_pressed)
	auto_fill_button.pressed.connect(_on_auto_fill_pressed)
	password_input.text_submitted.connect(func(_text: String): _on_login_pressed())
	username_input.text_submitted.connect(func(_text: String): password_input.grab_focus())
	error_label.visible = false

func _on_login_pressed() -> void:
	var user: String = username_input.text.strip_edges()
	var pass_text: String = password_input.text.strip_edges()
	
	if user == "123" and pass_text == "123":
		error_label.visible = false
		var player_data: Node = get_node("/root/PlayerData")
		if player_data and player_data.has_method("login"):
			player_data.login("Komutan 123")
		
		get_tree().change_scene_to_file("res://scenes/menu/main_menu.tscn")
	else:
		_show_error("Hatalı kullanıcı adı veya şifre! (İpucu: 123 / 123)")

func _on_auto_fill_pressed() -> void:
	username_input.text = "123"
	password_input.text = "123"
	error_label.visible = false

func _show_error(msg: String) -> void:
	error_label.text = msg
	error_label.visible = true
	
	# Kartı hafifçe sarsma efekti
	var original_pos: Vector2 = card.position
	var tween: Tween = create_tween()
	tween.tween_property(card, "position:x", original_pos.x - 12.0, 0.05)
	tween.tween_property(card, "position:x", original_pos.x + 12.0, 0.05)
	tween.tween_property(card, "position:x", original_pos.x - 8.0, 0.05)
	tween.tween_property(card, "position:x", original_pos.x, 0.05)
