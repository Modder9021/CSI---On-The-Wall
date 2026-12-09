extends Node2D

@export var room_name = "Hospital ward"
var nearby_object = null
@onready var fade: ColorRect = $UI/Fade

func _ready():
	fade.color = Color(0.0, 0.0, 0.0, 1.0)
	if GameState.current_room == scene_file_path and GameState.has_position:
		$Player.position = GameState.player_position
	GameState.remember_player($Player)
	update_inventory()
	for area in get_children():
		if area is Area2D and area.interaction_type == "door":
			area.body_entered.connect(_on_exit_body_entered.bind(area))
	$UI/Controls.text = "Interact: " + GameState.key_text("interact") + "   Sprint: " + GameState.key_text("sprint") + "   Menu: " + GameState.key_text("menu") + "   Restart: " + GameState.key_text("restart")
	show_message("Walk close to an object to examine it.")
	
	await fade_screen(0.0)


func _process(_delta):
	find_nearby_object()
	if Input.is_action_just_pressed("restart"):
		# Restart only this room. Clues from other rooms stay collected.
		for object in get_tree().get_nodes_in_group("interactables"):
			if object.interaction_type == "clue":
				GameState.clues.erase(object.clue_id)
		GameState.has_position = false
		get_tree().reload_current_scene()
		return
	if Input.is_action_just_pressed("interact") and nearby_object != null:
		nearby_object.interact(self)


func find_nearby_object():
	nearby_object = null
	var closest_distance = INF
	for object in get_tree().get_nodes_in_group("interactables"):
		if object.is_visible_in_tree() and object.overlaps_body($Player):
			var distance = $Player.position.distance_to(object.global_position)
			if distance < closest_distance:
				closest_distance = distance
				nearby_object = object
	$UI/Objective.text = room_name
	if nearby_object != null:
		$UI/Objective.text += " - " + GameState.key_text("interact") + ": " + nearby_object.display_name


func update_inventory():
	if GameState.clues.is_empty():
		$UI/Inventory.text = "Clues: none"
	else:
		$UI/Inventory.text = "Clues: " + ", ".join(GameState.clues.values())


func show_message(text):
	$UI/Message.text = text

func _on_exit_body_entered(body: Node2D, object) -> void:
	if body.name == "Player":
		object.interact(self, true)

func fade_screen(to_alpha):
	var fade_tween := create_tween()
	fade_tween.tween_property(fade, "color:a", to_alpha, 0.3)
	await fade_tween.finished
	# print("Finished fading...")
