# Development guide

## Project layout

```text
on-the-wall/
  project.godot
  assets/
    characters/player.png
    ui/settings_icon.png
  scenes/
    rooms/ward.tscn
    rooms/hallway.tscn
    ui/main_menu.tscn
    ui/settings.tscn
  scripts/
    game_state.gd
    interactable.gd
    player.gd
    room.gd
    ui/main_menu.gd
    ui/settings.gd
tests/
  integration_test.gd
  run_tests.py
```

Scenes contain the editable layout. Scripts contain the behavior. Assets contain
only images currently used by those scenes. Practice scripts, screen recordings,
backups, and Godot's `.godot` cache are not part of the game upload.

## Script responsibilities

- `player.gd`: movement, facing direction, sprinting, and returning to the menu.
- `room.gd`: nearby-object selection, interaction prompts, inventory text, and room restart.
- `interactable.gd`: examining objects, collecting clues, and entering another room.
- `game_state.gd`: shared clues, the current room and position, and keyboard preferences.
- `ui/main_menu.gd`: focus, the selection arrow, and menu buttons.
- `ui/settings.gd`: capturing replacement keys, resetting controls, and volume.

`GameState` is registered as an Autoload in the project settings. It survives room
changes. Keybind preferences save to `user://controls.cfg`; gameplay progress
currently stays in memory only.

## Add an object

1. Add an `Area2D` to a room, with a `CollisionShape2D` large enough to interact nearby.
2. Attach `scripts/interactable.gd` to the area.
3. Set **Display Name**, **Description**, and **Interaction Type** in the Inspector.
4. For a collectible, set a unique **Clue Id**.
5. For a door, choose **Target Room** and a safe **Target Spawn** inside that room.
6. Add the object's sprite or visual as a child. Keep room walls outside collectibles.

The script registers the area in the `interactables` group automatically. The
room finds a visible overlapping object when the player presses Interact.

## Room transitions

The ward's right-hand door opens the hallway. The hallway's left-hand door
returns to the ward. The hallway inherits the ward scene to reuse its player,
interface, and walls, with overrides for its layout, objects, and door destination.
Changes to the base ward scene can affect both rooms, so test both after editing.

Clues remain collected across room changes. Continue returns to the current room
and position during the same application session. New Game clears all clues and
starts in the ward. Restart Room resets that room's clues and spawn, retaining
clues from other rooms. Closing the application clears gameplay progress.

## Keybinds

Settings lists eight gameplay actions. Select an action and press a replacement
key. This replaces all keys currently assigned to that action. Duplicate gameplay
keys are rejected. Escape cancels rebinding and always provides a route to the
main menu. Enter, Space, and Tab are reserved for UI navigation.

Menu navigation uses Godot's separate `ui_*` actions. Reset Controls restores the
project defaults. Volume applies to the Master bus for the current session; it is
not saved between launches. No music or sound effects are included yet.

## Automated checks

With Python 3 and Godot available, run this from the repository root:

```sh
python tests/run_tests.py --godot godot
```

If Godot is not on PATH, replace the final `godot` with the full executable path,
in quotes. On Windows, use the console executable when available. The runner
imports assets before testing, detects script failures, and requires a completion
marker rather than relying on the engine's exit code alone.

Checks cover rebinding, preference save/load, conflicts, cancellation, defaults,
physical-key interaction, examining objects, inventory updates, room transitions,
spawn positions, clue persistence, Continue, New Game, room restart, and volume.
Test preferences and logs go into ignored `.test-output` files, not the player's
real preferences file.

## Team workflow

Pull before starting. Use a feature branch, make small commits, and push at the
end of the session. Coordinate edits to the same scene. Review the diff before
committing and do not commit generated caches or local test data. For script UID
and image-import files that Godot creates alongside source files, keep them with
their source files so resource references remain stable.

`merge-test.txt` at the repository root is retained from the team's earlier Git
exercise and is not a runtime game dependency.
