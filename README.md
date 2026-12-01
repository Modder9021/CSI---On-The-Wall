# On the Wall

On the Wall is a top-down psychological mystery RPG where players explore a choice-driven story about accountability, guilt, and consequences.

## Audience

On the Wall is designed for Gen Z players ages 13-30 who enjoy short narrative mysteries, RPG exploration, and choice-based stories.

## Planned gameplay

- Explore a top-down map and interact with NPCs and objects.
- Collect clues and review them in an inventory.
- Make dialogue choices that affect flashbacks and endings.
- Solve clue-based puzzles to unlock new story areas.

## UI/UX Plan

- Incorporate the team's assets into functional screens.
- Plan how the player views and navigates the game.
- Develop menus, buttons, screens, and readable text.
- Evaluate additional interface needs as gameplay is developed.

## Current playable prototype

- Top-down movement, directional character sprites, wall collisions, and sprinting.
- Main menu with keyboard navigation, a selection arrow, and mouse support.
- Settings with volume and editable keybinds, including conflict checks and reset defaults.
- Object examination, clue collection, and a basic inventory readout.
- Two connected rooms with door interactions and defined arrival positions.
- Clues retained when moving between rooms during the current session.

The room art and dialogue are placeholders. Dialogue choices, puzzles, flashbacks,
endings, and a full save-game system are planned, not completed features.

## Run the game

1. Use Godot 4.7.2, the version used to test this project.
2. Clone or download this repository.
3. In Godot's Project Manager, import `on-the-wall/project.godot`.
4. Open the project and press **F5** to start at the main menu.

Use **New Game** or **Continue** to enter the ward. Explore and collect the patient
note, then use the right-hand door to enter the hallway. Inspect the reception
desk and collect the visitor pass. The left-hand door returns to the ward.

**Continue** resumes the current room and position only while the application is
running. After closing and reopening the game, it starts from the ward again.
**New Game** clears collected clues and starts from the beginning.

## Default controls

| Action | Keys |
| --- | --- |
| Move | Arrow keys or WASD |
| Interact | E or Z |
| Sprint | Shift |
| Return to menu | X or Escape |
| Restart current room | R |
| Navigate menu | Up/Down |
| Confirm menu selection | Z or Enter, or click |

Change gameplay keys in **Settings** by selecting an action and pressing its new
key. Keybinds save between launches; gameplay progress and volume currently do
not. Escape remains available to cancel rebinding and return to the menu.

## Development and testing

See [the development guide](docs/DEVELOPMENT.md) for the folder layout, script
responsibilities, adding objects and doors, and test coverage.

From the repository root, with Python 3 and Godot on PATH:

```sh
python tests/run_tests.py --godot godot
```

You can also pass a full Godot executable path to `--godot`. The runner imports
the project and tests keybinds, interactions, room transitions, and session state.

