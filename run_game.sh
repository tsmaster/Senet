#! /bin/sh
# Runs the game. Extra arguments go to Godot, for example: ./run_game.sh --editor
# Set GODOT to use another binary.

cd "$(dirname "$0")" || exit 1

GODOT=${GODOT:-godot}

# A fresh checkout has no .godot/ folder, so the class_name globals are not
# registered yet.
if [ ! -d .godot ]; then
	echo "First run: importing the project..."
	"$GODOT" --headless --path . --import
fi

"$GODOT" --path . "$@"
