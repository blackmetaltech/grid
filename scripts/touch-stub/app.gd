class_name CbApp
extends Node
## Stand-in for the shell's app (core/godot/addons/cobanana), for scripts/touch-test.sh: the names the game's scripts are compiled against, nothing behind them.
var b = null
var root: Control = null
var inset := Vector4.ZERO
var cfg := {}
var started := false
var speed := 0
var cur := ""
var home := "home"
var menu_ui = null
var menus = null
var audio = null
var drawer_hidden := true
func modal(): return menu_ui
func sfx(_c: String) -> void: pass
func toast(_t: String, _l := "") -> void: pass
func game_on_changed() -> void: pass
func vw() -> float: return get_viewport().get_visible_rect().size.x
func vs_h() -> float: return get_viewport().get_visible_rect().size.y
