extends Control


func _ready():
	for button in $Options.get_children():
		button.focus_entered.connect(_move_arrow.bind(button))
		button.mouse_entered.connect(button.grab_focus)
	$Options/Continue.grab_focus.call_deferred()


func _move_arrow(button):
	$Arrow.position = button.global_position - global_position + Vector2(-42, 1)


func _on_continue_pressed():
	get_tree().change_scene_to_file(GameState.current_room)


func _on_new_game_pressed():
	GameState.new_game()


func _on_settings_pressed():
	get_tree().change_scene_to_file("res://scenes/ui/settings.tscn")


func _on_exit_pressed():
	get_tree().quit()
