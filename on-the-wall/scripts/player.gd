extends CharacterBody2D

@onready var animation = $AnimatedSprite2D


@export var speed = 200.0


const Directions = {
	Vector2.UP: 1,
	Vector2.DOWN: 0,
	Vector2.RIGHT: 3,
	Vector2.LEFT: 2
}


func _physics_process(_delta):
	if GameState.transitioning:
		return
	var direction = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = direction * speed
	if Input.is_action_pressed("sprint"):
		velocity *= 1.5
	if direction.length() != 0:
		var new_direction = direction.round()

		if new_direction.x != 0 and new_direction.y != 0:
			new_direction.y = 0

		if Directions.has(new_direction):
			animation.frame = Directions[new_direction]

	move_and_slide()


func _unhandled_input(event):
	if event.is_action_pressed("menu") or (event is InputEventKey and event.pressed and event.physical_keycode == KEY_ESCAPE):
		GameState.remember_player(self)
		get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")
