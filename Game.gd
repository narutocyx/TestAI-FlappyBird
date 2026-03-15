extends Node2D

@onready var bird: RigidBody2D = $Bird
@onready var game_over_label: Label = $UI/GameOverLabel
@onready var back_button: Button = $UI/BackButton
@onready var retry_button: Button = $UI/RetryButton
@onready var countdown_label: Label = $UI/CountdownLabel

var _is_game_over: bool = false
var _in_countdown: bool = true
var _countdown_time: float = 3.0
var _bird_original_gravity: float = 0.0


func _ready() -> void:
	randomize()
	# 确保进入游戏场景时不会处于暂停状态
	get_tree().paused = false

	_is_game_over = false
	_in_countdown = true
	_countdown_time = 3.0

	# 检查bird是否存在
	if bird:
		_bird_original_gravity = bird.gravity_scale
		bird.gravity_scale = 0.0

	game_over_label.visible = false
	back_button.visible = false
	retry_button.visible = false

	countdown_label.visible = true
	countdown_label.text = str(int(ceil(_countdown_time)))

	back_button.pressed.connect(_on_back_button_pressed)
	retry_button.pressed.connect(_on_retry_button_pressed)


func _process(delta: float) -> void:
	if not _in_countdown:
		return

	_countdown_time -= delta
	if _countdown_time > 0.0:
		countdown_label.text = str(int(ceil(_countdown_time)))
	else:
		_in_countdown = false
		countdown_label.visible = false
		if bird:
			bird.gravity_scale = _bird_original_gravity


func _physics_process(_delta: float) -> void:
	if _is_game_over or _in_countdown or not bird:
		return

	var viewport_size: Vector2 = get_viewport().size
	var cam := $Camera2D
	var cam_pos: Vector2 = cam.global_position
	var margin := 50.0

	var half_w := viewport_size.x * 0.5
	var half_h := viewport_size.y * 0.5

	var left := cam_pos.x - half_w - margin
	var top := cam_pos.y - half_h - margin
	var bottom := cam_pos.y + half_h + margin

	# 掉出左边、上边或下边屏幕都算失败（使用摄像机为基准的世界坐标）
	if bird.global_position.x < left \
		or bird.global_position.y < top \
		or bird.global_position.y > bottom:
		game_over()


func is_game_running() -> bool:
	return (not _in_countdown) and (not _is_game_over)


func is_input_enabled() -> bool:
	return is_game_running()


func game_over() -> void:
	if _is_game_over:
		return
	_is_game_over = true
	game_over_label.visible = true
	back_button.visible = true
	retry_button.visible = true
	get_tree().paused = true


func _on_back_button_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://MainMenu.tscn")


func _on_retry_button_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()
