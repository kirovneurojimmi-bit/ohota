extends Area2D

func _ready() -> void:
	# Автоматически подключаем сигнал касания к капкану
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	# Если объект, наступивший на капкан, входит в группу "player"
	if body.is_in_group("player"):
		print("Игрок попался в капкан!")
		
		# Проверяем, есть ли у игрока функция смерти с анимацией, и вызываем её
		if body.has_method("die"):
			body.die()
