extends Area2D

@export var speed: float = 100.0
@export var distance: float = 200.0
@export var chase_distance: float = 200.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var player: Node2D
var state: String = "PATROL"

var direction: int = 1
var start_x: float
var target_x: float
var current_velocity_x: float = 0.0

func _ready() -> void:
	start_x = global_position.x
	target_x = start_x + distance

	if sprite:
		sprite.play("default")

	# Ищем игрока на сцене
	player = get_parent().get_node_or_null("Player")
	if not player:
		player = get_tree().get_first_node_in_group("player")

	# Подключаем встроенный сигнал самого Area2D к функции смерти игрока
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)

func _physics_process(delta: float) -> void:
	check_player_distance()

	if state == "CHASE":
		chase_player()
	else:
		patrol()

	# Перемещение для Area2D делается через изменение позиции напрямую
	position.x += current_velocity_x * delta

	if sprite and current_velocity_x != 0:
		sprite.flip_h = current_velocity_x < 0

func patrol() -> void:
	current_velocity_x = speed * direction

	if direction == 1 and global_position.x >= target_x:
		direction = -1
	elif direction == -1 and global_position.x <= start_x:
		direction = 1

func chase_player() -> void:
	if player == null:
		return

	# Вычисляем направление к игроку по горизонтали
	var dir_to_player = (player.global_position - global_position).normalized()
	current_velocity_x = dir_to_player.x * speed * 1.5

func check_player_distance() -> void:
	if player == null:
		return

	var current_dist = global_position.distance_to(player.global_position)

	if current_dist < chase_distance:
		state = "CHASE"
	else:
		state = "PATROL"

# Функция срабатывает, когда любой физический объект (например, Player) касается медведя
func _on_body_entered(body: Node2D) -> void:
	print("Медведь задел объект: ", body.name)

	# Проверяем, находится ли вошедшее тело в группе "player"
	if body.is_in_group("player"):
		kill_player()

func kill_player() -> void:
	print("Медведь убил игрока!")
	# Перезагружаем текущую сцену (рестарт уровня)
	get_tree().reload_current_scene()
