extends Sprite2D
## R2/V switches a background between its original and alternate finish.
signal art_changed

@export var lightly_pixelated := true
@export var alternate_texture: Texture2D
static var _session_modes: Dictionary = {}
var _original_texture: Texture2D
var _original_scale: Vector2
var _pixel_material: Material
var _preferences: ConfigFile
var _settings_path := "user://art_preferences.cfg"
var _compare_held := false

func _ready() -> void:
	set_process(false) # PixelReview handles V/R2 for the whole scene.
	_original_texture = texture
	_original_scale = scale
	_pixel_material = material
	var key := _original_texture.resource_path.get_file().get_basename()
	if alternate_texture != null:
		_preferences = ConfigFile.new()
		_preferences.load(_settings_path)
		lightly_pixelated = _preferences.get_value("backgrounds", key, lightly_pixelated)
	else:
		lightly_pixelated = _session_modes.get(key, lightly_pixelated)
	_compare_held = _compare_pressed()
	_apply_mode()

func _process(_delta: float) -> void:
	var pressed := _compare_pressed()
	if pressed and not _compare_held:
		lightly_pixelated = not lightly_pixelated
		var key := _original_texture.resource_path.get_file().get_basename()
		if _preferences != null:
			_preferences.set_value("backgrounds", key, lightly_pixelated)
			var result := _preferences.save(_settings_path)
			if result != OK:
				push_warning("Could not save background preference: " + error_string(result))
		else:
			_session_modes[key] = lightly_pixelated
		_apply_mode()
	_compare_held = pressed

func _compare_pressed() -> bool:
	return Input.is_action_pressed("compare_art") or Input.is_action_pressed("btn_r2")

func _apply_mode() -> void:
	if alternate_texture == null:
		material = _pixel_material if lightly_pixelated else null
		art_changed.emit()
		return
	texture = alternate_texture if lightly_pixelated else _original_texture
	material = null if lightly_pixelated else _pixel_material
	# Keep the same world-space art footprint regardless of texture resolution.
	scale = _original_scale * _original_texture.get_size() / texture.get_size()
	art_changed.emit()

func reference_texture_size() -> Vector2:
	return _original_texture.get_size()
