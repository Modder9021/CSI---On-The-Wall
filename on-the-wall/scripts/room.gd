extends Node2D

@export var room_name = "Hospital ward"
var nearby_object = null


func _ready():
	if GameState.current_room == scene_file_path and GameState.has_position:
		$Player.position = GameState.player_position
	GameState.remember_player($Player)
	update_inventory()
	$UI/Controls.text = "Interact: " + GameState.key_text("interact") + "   Sprint: " + GameState.key_text("sprint") + "   Menu: " + GameState.key_text("menu") + "   Restart: " + GameState.key_text("restart")
	show_message("Walk close to an object to examine it.")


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
