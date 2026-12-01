extends Control

var waiting_for_action = ""


func _ready():
	$Volume.value = AudioServer.get_bus_volume_linear(0) * 100
	_on_volume_value_changed($Volume.value)
	$Back.grab_focus.call_deferred()
	for action in GameState.ACTION_NAMES:
		$Keybinds.get_node(action).pressed.connect(_choose_action.bind(action))
	update_key_buttons()


func update_key_buttons():
	for action in GameState.ACTION_NAMES:
		$Keybinds.get_node(action).text = GameState.ACTION_NAMES[action] + ": " + GameState.key_text(action)


func _choose_action(action):
	waiting_for_action = action
	$Help.text = "Press a key for " + GameState.ACTION_NAMES[action] + ". Esc cancels."


func _input(event):
	if waiting_for_action.is_empty() or not event is InputEventKey or not event.pressed or event.echo:
		return
	get_viewport().set_input_as_handled()
	var action = waiting_for_action
	if event.physical_keycode == KEY_ESCAPE or event.keycode == KEY_ESCAPE:
		waiting_for_action = ""
		$Help.text = "Key change cancelled."
		return
	var key = event.physical_keycode if event.physical_keycode != 0 else event.keycode
	var error = GameState.rebind(action, key)
	if error.is_empty():
		waiting_for_action = ""
		update_key_buttons()
		$Help.text = "Controls saved. Select another action to change it."
	else:
		$Help.text = error
		# A write failure still changes this session's keys.
		update_key_buttons()


func _on_reset_pressed():
	waiting_for_action = ""
	var error = GameState.reset_controls()
	update_key_buttons()
	$Help.text = "Default controls restored." if error.is_empty() else error


func _on_volume_value_changed(value):
	AudioServer.set_bus_volume_linear(0, value / 100.0)
	$VolumeText.text = "Volume: " + str(int(value)) + "%"


func _on_back_pressed():
	get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")


func _unhandled_input(event):
	if event.is_action_pressed("ui_cancel"):
		_on_back_pressed()
