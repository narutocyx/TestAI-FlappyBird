extends Node2D

@export var spawn_interval: float = 2.0
@export var pipe_scene: PackedScene = preload("res://PipePair.tscn")
@export var pipe_speed: float = -200.0
@export var spawn_x: float = 800.0
@export var gap_y_min: float = -120.0
@export var gap_y_max: float = 120.0
@export var max_pipes: int = 10
@export var difficulty_increase_rate: float = 0.01

var _timer: float = 0.0
var _game: Node = null
var _pipe_count: int = 0


func _ready() -> void:
	_game = get_parent()
	_pipe_count = 0


func _process(delta: float) -> void:
	if _game and _game.has_method("is_game_running") and not _game.is_game_running():
		return

	_timer -= delta
	if _timer <= 0.0:
		_timer = spawn_interval
		
		# 随着游戏进行，逐渐增加难度
		spawn_interval = max(0.8, spawn_interval - difficulty_increase_rate)
		pipe_speed = min(-350.0, pipe_speed - 0.5)
		
		_spawn_pipe_pair()


func _spawn_pipe_pair() -> void:
	# 检查管道场景是否正确加载
	if not pipe_scene:
		return
	
	# 限制管道数量，避免性能问题
	if _pipe_count >= max_pipes:
		return
	
	var pair := pipe_scene.instantiate()
	if not pair:
		return
	
	pair.position = Vector2(spawn_x, randf_range(gap_y_min, gap_y_max))
	pair.speed = pipe_speed
	get_parent().add_child(pair)
	_pipe_count += 1
	
	# 监听管道销毁信号，减少计数
	pair.tree_exited.connect(_on_pipe_exited)


func _on_pipe_exited() -> void:
	if _pipe_count > 0:
		_pipe_count -= 1
