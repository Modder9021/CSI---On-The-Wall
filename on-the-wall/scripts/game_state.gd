extends Node

const ACTION_NAMES = {
	"move_left": "Move left", "move_right": "Move right",
	"move_up": "Move up", "move_down": "Move down",
	"interact": "Interact", "sprint": "Sprint",
	"restart": "Restart room", "menu": "Back to menu"
}

var settings_path = "user://controls.cfg"
var default_keys = {}
var clues = {}
var current_room = "res://scenes/rooms/ward.tscn"
var player_position = Vector2.ZERO
var has_position = false
var transitioning = false

func _ready():
	# UI navigation stays separate from the player's controls.
	if not InputMap.has_action("menu"):
		InputMap.add_action("menu")
		for event in InputMap.action_get_events("ui_cancel"):
			InputMap.action_add_event("menu", event.duplicate())
	for action in ACTION_NAMES:
		default_keys[action] = keys_for(action)
	load_controls()


func keys_for(action):
	var keys = []
	for event in InputMap.action_get_events(action):
		if event is InputEventKey:
			var key = event.physical_keycode if event.physical_keycode != 0 else event.keycode
			keys.append(key)
	return keys


func key_text(action):
	var names = PackedStringArray()
	for key in keys_for(action):
		names.append(OS.get_keycode_string(key))
	return " / ".join(names)


func set_keys(action, keys):
	InputMap.action_erase_events(action)
	for key in keys:
		var event = InputEventKey.new()
		event.physical_keycode = key
		InputMap.action_add_event(action, event)


func rebind(action, key):
	if not ACTION_NAMES.has(action):
		return "Unknown action."
	if key in [KEY_ESCAPE, KEY_ENTER, KEY_KP_ENTER, KEY_TAB, KEY_SPACE] or key <= 0:
		return "That key is reserved for navigating menus."
	for other in ACTION_NAMES:
		if other != action and key in keys_for(other):
			return "Already used by " + ACTION_NAMES[other] + ". Choose another key."
	set_keys(action, [key])
	return save_controls()


func save_controls():
	var config = ConfigFile.new()
	for action in ACTION_NAMES:
		config.set_value("keys", action, keys_for(action))
	if config.save(settings_path) != OK:
		return "Changed for this session, but could not save the controls file."
	return ""


func load_controls():
	var config = ConfigFile.new()
	if config.load(settings_path) != OK:
		return
	for action in ACTION_NAMES:
		var keys = config.get_value("keys", action, default_keys[action])
		if not keys is Array or keys.is_empty():
			continue
		var valid = true
		for key in keys:
			if not key is int or key <= 0:
				valid = false
		if valid:
			set_keys(action, keys)


func reset_controls():
	for action in ACTION_NAMES:
		set_keys(action, default_keys[action])
	return save_controls()


func new_game():
	clues.clear()
	current_room = "res://scenes/rooms/ward.tscn"
	has_position = false
	return get_tree().change_scene_to_file(current_room)


func change_room(prev_room, path, spawn):
	if not ResourceLoader.exists(path):
		return ERR_FILE_NOT_FOUND
	transitioning = true
	# assuming there's no need for var error since the previous if statement should stop it from being OK anyways
	# correct me if i'm wrong - JustCoding8790
	await prev_room.fade_screen(1.0)
	get_tree().change_scene_to_file.call_deferred(path)
	current_room = path
	player_position = spawn
	has_position = true
	transitioning = false
	return OK

func remember_player(player):
	current_room = get_tree().current_scene.scene_file_path
	player_position = player.position
	has_position = true
