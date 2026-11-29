extends Node
## Swap only resident texture data. Sprite frames, physics and map geometry keep their references.
const FILES := preload("res://data/pixel_art_files.json")
var originals := false
var swapped := {}
var compare_held := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func _process(_delta: float) -> void:
	var pressed := Input.is_action_pressed("compare_art") or Input.is_action_pressed("btn_r2")
	var changed := pressed and not compare_held
	compare_held = pressed
	if changed:
		originals = not originals
		RenderingServer.global_shader_parameter_set("original_art", originals)
		if not originals:
			for entry in swapped.values():
				var texture: CompressedTexture2D = entry.ref.get_ref()
				if texture != null:
					texture.load(entry.cleaned)
			swapped.clear()
	if not originals:
		return
	for file in FILES.data:
		var path := "res://" + str(file)
		var texture := ResourceLoader.get_cached_ref(path) as CompressedTexture2D
		if texture == null or (swapped.has(path) and swapped[path].ref.get_ref() == texture):
			continue
		var backup_path := path.replace("res://assets/", "res://assets/art_originals/")
		var backup := load(backup_path) as CompressedTexture2D
		if backup != null:
			var cleaned := texture.load_path
			if texture.load(backup.load_path) == OK:
				swapped[path] = {"ref": weakref(texture), "cleaned": cleaned}
