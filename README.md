# Senet

A playable version of the ancient Egyptian race game, made with Godot 4.7,
using Kendall's reconstructed rules. Play against the computer, against another
person at the same screen, or watch the computer play itself.

## Running

```
./run_game.sh              # play
./run_game.sh --editor     # open the editor
```

Set `GODOT` if the binary is not called `godot`.

## Controls

| Action | Keyboard | Gamepad | Mouse |
|---|---|---|---|
| Throw, or move the highlighted piece | Enter | A | Click |
| Choose a piece | Arrows | D-pad | Hover |
| Pause menu, back | Esc | B | Right-click |

## Rules used

- 30 squares in three rows of ten, followed as a snake. Five pieces each, set
  alternately on squares 1 to 10.
- Four throwing sticks: marked sides showing are the throw, none showing is 5.
  Throws of 1, 4 and 5 give another turn. With no legal move the turn passes.
- Landing on a lone enemy piece swaps places with it. Pieces side by side are
  protected, as are pieces on 26, 28, 29 and 30. Three enemy pieces side by
  side cannot be passed.
- Every piece must stop on 26. Landing on 27 (water) sends a piece to 15, or
  the nearest empty square before it.
- Leaving needs the exact throw: 5 from 26, 3 from 28, 2 from 29, 1 from 30.

Senet's rules are a reconstruction and vary between sources. The ones above
live in `game/rules/senet_state.gd`.

## Layout

| Folder | Contents |
|---|---|
| `game/rules/` | Position, moves and sticks. No scene tree. |
| `game/ai/` | Computer players. Easy is random; Normal scores one move ahead; Hard searches three decisions ahead with expectiminimax. |
| `tools/` | Strength measurement for the computer players. |
| `game/match/` | Turn sequence, match screen and board drawing. |
| `game/screens/` | Main menu, settings and results. |
| `game/senet_root.gd` | Root context that switches between screens. |
| `addons/` | `bdg_context`, `bdg_retro_menu` (from [BDG-Godot-Addons](https://github.com/tsmaster/BDG-Godot-Addons)), `bdg_board_game_ai` (from [BDGBoardGameAI](https://github.com/tsmaster/BDGBoardGameAI)) and gdUnit4. |

## Tests and lint

```
godot --headless --path . --import                      # once on a fresh checkout
GODOT_BIN="$(which godot)" bash addons/gdUnit4/runtest.sh -a res://test
gdformat --line-length 80 game test tools
gdlint game test tools
```

## Computer strength

To play Hard (here at depth 3) against Normal over 100 games with seed 1:

```
godot --headless --path . -s tools/senet_tournament.gd -- 3 100 1
```

## Credits

- Rules as reconstructed by R. C. Bell and Timothy Kendall.
- Retro menu design inspired by OneLoneCoder (javidx9).
- Scoped contexts pattern by Hovering Skull.
- Font: Press Start 2P, SIL Open Font License (`fonts/OFL-PressStart2P.txt`).
