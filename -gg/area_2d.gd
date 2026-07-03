extends Area2D

func _ready() -> void:
	# Автоматически подключаем сигнал касания к монетке
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	# Проверяем, что монетку задел именно живой игрок
	if body.is_in_group("player"):
		# Если у игрока есть флаг смерти, и он мертв — не даем собрать монетку
		if "is_dead" in body and body.is_dead:
			return
			
		print("Монетка подобрана!")
		
		# Вызываем функцию добавления монетки у игрока
		if body.has_method("add_coin"):
			body.add_coin()
		
		# Удаляем узел Coin (родительский для Area2D), чтобы исчезла вся монетка полностью
		get_parent().queue_free()
