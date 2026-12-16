class_name CbKit
extends RefCounted
## Stand-in for the shell's widget kit (scripts/touch-test.sh): plain controls, no look.
const ACC := Color(0.9, 0.6, 0.2)
const TX := Color(0.9, 0.9, 0.9)
const DIM := Color(0.6, 0.6, 0.6)
const AM := Color(0.9, 0.7, 0.2)
const RD := Color(0.9, 0.3, 0.3)
const GR := Color(0.3, 0.8, 0.5)
const LINE := Color(0.3, 0.3, 0.3)
const DEEP := Color(0.05, 0.05, 0.08)
const PANEL_EDGE := Color(0.3, 0.3, 0.3)
const PANEL_FILL := Color(0.1, 0.1, 0.1)
static var pad_mode := false
static var app: CbApp = null
static func fs(n: int) -> int: return n
static func focus_mode() -> Control.FocusMode: return Control.FOCUS_ALL
static func num(x: float, d := 0) -> String: return String.num(x, d)
static func font_regular() -> Font: return ThemeDB.fallback_font
static func font_bold() -> Font: return ThemeDB.fallback_font
static func header(_b, _t, _s) -> void: pass
static func panel(_t, _f, _b) -> Array: return [PanelContainer.new(), VBoxContainer.new()]
static func label(t = "", _s := 16, _c := TX, _w := false) -> Label: var l := Label.new(); l.text = str(t); return l
static func btn(t = "", _cb = null, _k := "", _s := 16) -> Button: var b := Button.new(); b.text = str(t); return b
static func bar(_v := 0.0, _m := 1.0, _bad := false) -> ProgressBar: return ProgressBar.new()
static func card_sb(_e := Color.WHITE, _f := Color.BLACK, _w := 1) -> StyleBoxFlat: return StyleBoxFlat.new()
static func check(_t = "", _on := false, _cb = null) -> CheckBox: return CheckBox.new()
static func cols_row(_n := 0) -> HBoxContainer: return HBoxContainer.new()
static func option(_o = null, _k = null, _cb = null) -> OptionButton: return OptionButton.new()
static func slider(_v := 0.0, _a := 0.0, _b := 1.0, _s := 1.0, _cb = null) -> HSlider: return HSlider.new()
static func spin(_v := 0.0, _a := 0.0, _b := 1.0, _s := 1.0, _cb = null) -> SpinBox: return SpinBox.new()
static func stats(_a = null, _b = null) -> Control: return Control.new()
