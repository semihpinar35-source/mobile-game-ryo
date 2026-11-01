extends Node

var username: String = "Komutan 123"
var level: int = 1
var energy: int = 50
var max_energy: int = 50
var gold: int = 2500
var gems: int = 120
var is_logged_in: bool = false

func login(user: String) -> void:
	username = user
	is_logged_in = true

func logout() -> void:
	is_logged_in = false
