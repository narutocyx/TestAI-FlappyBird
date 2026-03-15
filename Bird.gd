extends RigidBody2D

@export var flap_impulse: float = 600.0
@export var max_fall_speed: float = 240.0
@export var max_rise_speed: float = 300.0

var _game: Node = null


func _ready() -> void:
	_game = get_parent()
	if _game:
		# 设置碰撞层和掩码
		collision_layer = 1  # 小鸟在第1层
		collision_mask = 1  # 检测第1层的碰撞
		# 启用接触监控，提高碰撞检测准确性
		contact_monitor = true
		max_contacts_reported = 10
		# 启用连续碰撞检测，避免快速移动的物体穿透碰撞体
		continuous_cd = 2  # 2表示使用cast ray方法进行连续碰撞检测
		body_entered.connect(_on_body_entered)


func _unhandled_input(event: InputEvent) -> void:
	if _game and _game.has_method("is_input_enabled") and not _game.is_input_enabled():
		return

	if event.is_action_pressed("ui_accept") or (event is InputEventMouseButton and event.pressed) or (event is InputEventScreenTouch and event.pressed):
		# 每次点击时向上拍一下翅膀
		linear_velocity.y = 0.0
		apply_central_impulse(Vector2(0.0, -flap_impulse))


func _integrate_forces(state: PhysicsDirectBodyState2D) -> void:
	# 限制下落最大速度，避免速度过快穿透碰撞体
	var v := state.linear_velocity
	if v.y > max_fall_speed:
		v.y = max_fall_speed
	elif v.y < -max_rise_speed:
		v.y = -max_rise_speed
	state.linear_velocity = v

	# 锁定旋转，让小鸟保持水平
	state.angular_velocity = 0.0
	rotation = 0.0


func _on_body_entered(body: Node) -> void:
	# 碰到标记为 pipe 组的绿色水管，触发游戏结束
	if body.is_in_group("pipe"):
		if _game and _game.has_method("game_over"):
			_game.game_over()
