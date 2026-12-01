extends SceneTree

var state


func _initialize():
	call_deferred("run_tests")


func frames():
	for frame in range(4):
		await physics_frame
		await process_frame


func press_key(key):
	var event = InputEventKey.new()
	event.physical_keycode = key
	event.keycode = key
	event.pressed = true
	Input.parse_input_event(event)
	await frames()
	event = InputEventKey.new()
	event.physical_keycode = key
	event.keycode = key
	event.pressed = false
	Input.parse_input_event(event)
	await frames()


func stand_at(point):
	current_scene.get_node("Player").position = point
	await frames()


func run_tests():
	state = root.get_node("GameState")
	# Keep test settings separate from the player's real preferences.
	state.settings_path = ProjectSettings.globalize_path("res://.test-output/controls.cfg")
	DirAccess.make_dir_recursive_absolute(state.settings_path.get_base_dir())
	assert(state.reset_controls().is_empty())
	change_scene_to_file("res://scenes/ui/settings.tscn")
	await frames()
	var settings = current_scene
	settings.get_node("Keybinds/interact").pressed.emit()
	await press_key(KEY_F)
	assert(state.keys_for("interact") == [KEY_F])
	assert(settings.waiting_for_action.is_empty())
	assert("F" in settings.get_node("Keybinds/interact").text)
	var config = ConfigFile.new()
	assert(config.load(state.settings_path) == OK)
	assert(config.get_value("keys", "interact") == [KEY_F])
	state.set_keys("interact", [KEY_G])
	state.load_controls()
	assert(state.keys_for("interact") == [KEY_F], "Bindings did not reload from disk")
	settings.get_node("Keybinds/move_left").pressed.emit()
	await press_key(KEY_F)
	assert("Already used" in settings.get_node("Help").text)
	assert(state.keys_for("move_left") != [KEY_F])
	await press_key(KEY_ESCAPE)
	assert(settings.waiting_for_action.is_empty())
	assert(current_scene == settings, "Cancel binding should not leave settings")
	settings.get_node("Volume").value = 42
	assert(is_equal_approx(AudioServer.get_bus_volume_linear(0), 0.42))
	settings.get_node("Back").pressed.emit()
	await frames()
	current_scene.get_node("Options/NewGame").pressed.emit()
	await frames()
	assert(current_scene.scene_file_path == "res://scenes/rooms/ward.tscn")
	await stand_at(Vector2(168, 235))
	await press_key(KEY_E)
	assert(state.clues.is_empty(), "Old E binding still activates")
	assert("F:" in current_scene.get_node("UI/Objective").text)
	await press_key(KEY_F)
	assert(state.clues.has("patient_note"))
	assert(not current_scene.get_node("Clue").visible)
	assert(current_scene.get_node("Walls/TopVisual").is_visible_in_tree())
	assert("Patient note" in current_scene.get_node("UI/Inventory").text)
	await press_key(KEY_F)
	assert(state.clues.size() == 1)
	await stand_at(Vector2(220, 275))
	await press_key(KEY_F)
	assert("bed is empty" in current_scene.get_node("UI/Message").text)
	await stand_at(Vector2(660, 250))
	await press_key(KEY_F)
	assert("Nurse:" in current_scene.get_node("UI/Message").text)
	await stand_at(Vector2(870, 450))
	await press_key(KEY_F)
	assert(current_scene.scene_file_path == "res://scenes/rooms/hallway.tscn", "Door did not enter hallway")
	assert(current_scene.get_node("Player").position.is_equal_approx(Vector2(200, 400)))
	assert(current_scene.get_node("Clue").visible)
	assert(not current_scene.get_node("Walls/PartitionVisual").visible)
	await stand_at(Vector2(643, 230))
	await press_key(KEY_F)
	assert(state.clues.has("visitor_pass"))
	assert(state.clues.size() == 2)
	await stand_at(Vector2(640, 310))
	await press_key(KEY_F)
	assert("reception desk" in current_scene.get_node("UI/Message").text)
	await stand_at(Vector2(100, 400))
	await press_key(KEY_F)
	assert(current_scene.scene_file_path == "res://scenes/rooms/ward.tscn")
	assert(not current_scene.get_node("Clue").visible, "Clue respawned on return")
	assert(state.clues.size() == 2)
	assert(current_scene.get_node("Player").position.is_equal_approx(Vector2(750, 410)))
	await press_key(KEY_ESCAPE)
	assert(current_scene.scene_file_path == "res://scenes/ui/main_menu.tscn")
	current_scene.get_node("Options/Continue").pressed.emit()
	await frames()
	assert(current_scene.get_node("Player").position.is_equal_approx(Vector2(750, 410)))
	assert(state.clues.size() == 2)
	await press_key(KEY_R)
	assert(not state.clues.has("patient_note") and state.clues.has("visitor_pass"))
	assert(current_scene.get_node("Clue").visible)
	await press_key(KEY_ESCAPE)
	current_scene.get_node("Options/NewGame").pressed.emit()
	await frames()
	assert(state.clues.is_empty())
	await press_key(KEY_ESCAPE)
	current_scene.get_node("Options/Settings").pressed.emit()
	await frames()
	current_scene.get_node("ResetControls").pressed.emit()
	await frames()
	assert(KEY_E in state.keys_for("interact"))
	assert(KEY_F not in state.keys_for("interact"))
	print("PASS: remap, disk save/load, conflicts, cancel, reset, physical rebound interaction, objects, inventory, both room transitions, spawn points, clues across rooms, Continue, New Game, room restart, volume")
	quit()
