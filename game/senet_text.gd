class_name SenetText
extends RefCounted
## Longer text shown in the game.

const HOW_TO_PLAY := """[b]Goal[/b]
Be first to bring all five of your pieces around the board and off.

[b]The board[/b]
Thirty squares, in three rows of ten. Follow them like a snake: the top row \
left to right, the middle row right to left, the bottom row left to right. \
Both players move the same way. Each side starts with pieces alternating on \
the first ten squares.

[b]Turns[/b]
Throw four sticks. The marked sides showing are your throw (1 to 4), and none \
showing counts as 5. Move one piece that many squares. If no piece can move, \
the turn passes. A throw of [color=yellow]1, 4 or 5[/color] gives you another \
turn.

[b]Swapping[/b]
Land on a single enemy piece and the two swap places. Pieces side by side are \
protected and cannot be swapped. Three enemy pieces side by side form a wall \
that cannot be passed.

[b]The last squares[/b]
26 is the House of Happiness: every piece must stop there, and it is safe. 27 \
is the Water: land there and fall back to 15, the House of Rebirth. 28, 29 and \
30 are safe too.

[b]Going off[/b]
You must throw exactly: 5 from square 26, 3 from 28, 2 from 29, 1 from 30. The \
dots on those squares show the throw.

[b]Controls[/b]
Enter, A or click: throw, or move the highlighted piece.
Arrows or D-pad: choose a piece. The mouse can point at one.
Esc or B: pause menu.

These are Kendall's rules, a reconstruction. Nobody knows how it was really \
played."""
