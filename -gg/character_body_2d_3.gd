extends CharacterBody2D

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D

var coins = 0
var is_dead = false # Флаг, проверяющий, жив ли игрок

const SPEED = 300.0
const JUMP_FORCE = -600.0
const GRAVITY = 1000.0

func _physics_process(delta):
	# Если игрок мертв, применяем только гравитацию и ничего больше не делаем
	if is_dead:
		if not is_on_floor():
			velocity.y += GRAVITY * delta
		else:
			velocity.x = 0
		move_and_slide()
		return

	# гравитация
	if not is_on_floor():
		velocity.y += GRAVITY * delta

	# движение влево и вправо
	var direction = Input.get_axis("ui_left", "ui_right")

	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	# прыжок
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_FORCE

	# ПОВОРОТ ПЕРСОНАЖА
	if direction < 0:
		anim.flip_h = true
	elif direction > 0:
		anim.flip_h = false

	# АНИМАЦИИ (idle, run, jump)
	if not is_on_floor():
		# В воздухе - анимация прыжка
		if anim.sprite_frames.has_animation("jump"):
			if anim.animation != "jump":
				anim.play("jump")
		else:
			# Если нет анимации прыжка, используем run
			if anim.animation != "run":
				anim.play("run")
	else:
		# На земле
		if direction == 0:
			# Стоим
			if anim.animation != "idle":
				anim.play("idle")
		else:
			# Бежим
			if anim.animation != "run":
				anim.play("run")

	# применяем движение
	move_and_slide()

func add_coin():
	if is_dead: return # Мертвый игрок не собирает монеты
	coins += 1
	print("Монетки: ", coins)
	
	# Самый надежный поиск узла Label на текущей сцене
	var label = get_tree().current_scene.find_child("Label", true, false) as Label
	
	if label:
		label.text = "МОНЕТЫ: " + str(coins)
	else:
		print("ОШИБКА: Узел с именем 'Label' не найден на сцене!")

# ОБНОВЛЕННАЯ ФУНКЦИЯ: Смерть игрока с миганием
func die():
	if is_dead: 
		return # Если уже мертв, повторно не вызываем
	
	is_dead = true
	velocity = Vector2.ZERO # Останавливаем игрока
	
	print("Игрок умирает...")
	
	# Включаем анимацию смерти, если она есть
	if anim.sprite_frames.has_animation("death"):
		anim.play("death")
	
	# КРАСИВОЕ МИГАНИЕ: 5 раз окрашиваем в красный и возвращаем обратно
	for i in range(5):
		anim.modulate = Color(2, 0.3, 0.3, 1) # Яркий красный (с эффектом свечения)
		await get_tree().create_timer(0.12).timeout
		anim.modulate = Color.WHITE # Обычный цвет персонажа
		await get_tree().create_timer(0.12).timeout
	
	# Дополнительная небольшая задержка в самом конце, чтобы зафиксировать смерть
	await get_tree().create_timer(0.2).timeout
	
	# Перезапускаем сцену
	get_tree().reload_current_scene()
