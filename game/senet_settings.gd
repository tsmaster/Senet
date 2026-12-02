class_name SenetSettings
extends RefCounted
## Choices the root context hands to the screens that need them. They last
## until the game is closed.

enum Level { EASY, NORMAL, HARD }
enum First { LIGHT, DARK, RANDOM }

var level := Level.NORMAL
var first := First.LIGHT
var fast := false
