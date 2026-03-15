extends Control

@onready var start_button: Button = $VBoxContainer/StartButton
@onready var continue_button: Button = $VBoxContainer/ContinueButton
@onready var exit_button: Button = $VBoxContainer/ExitButton

func _ready() -> void:
	start_button.pressed.connect(_on_start_button_pressed)
	continue_button.pressed.connect(_on_continue_button_pressed)
	exit_button.pressed.connect(_on_exit_button_pressed)


func _on_start_button_pressed() -> void:
	# 切换到 Flappy Bird 游戏场景
	get_tree().paused = false
	get_tree().change_scene_to_file("res://Game.tscn")


func _on_continue_button_pressed() -> void:
	get_tree().paused = false
	hide()


func _on_exit_button_pressed() -> void:
	get_tree().quit()
