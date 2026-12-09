extends Area2D

@export var display_name = "Object"
@export_multiline var description = ""
@export_enum("examine", "clue", "door") var interaction_type = "examine"
@export var clue_id = ""
@export_file("*.tscn") var target_room = ""
@export var target_spawn = Vector2(200, 400)


func _ready():
	add_to_group("interactables")
	if interaction_type == "clue" and GameState.clues.has(clue_id):
		hide()


func interact(room, changing_rooms=false):
	if interaction_type == "door" and changing_rooms:
		if await GameState.change_room(room, target_room, target_spawn) != OK:
			room.show_message("That room could not be opened.")
	elif interaction_type != "door":
		if interaction_type == "clue":
			if GameState.clues.has(clue_id):
				return
			GameState.clues[clue_id] = display_name
			hide()
			room.update_inventory()
			room.show_message(description)
		else:
			room.show_message(description)
