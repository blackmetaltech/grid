class_name CbSettings
extends RefCounted
static var persist := false
static var reduced_motion := false
static var last_mode := ""
static var music_mode := ""
static var music_volume := 1.0
static var sfx_volume := 1.0
static var tutorial := "on"
static func apply() -> void: pass
static func save_all() -> void: pass
