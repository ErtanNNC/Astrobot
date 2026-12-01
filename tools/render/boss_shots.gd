extends Node3D
## Patron görünüşlerini kontrol için ekran görüntüsü alır (pencereli çalıştır, headless değil):
##   godot --path . tools/render/boss_shots.tscn
## Çıktı: user://boss_shots/<patron>.png

const BOSSES := [
	["crane", "res://scripts/boss/crane_boss.gd", Vector3(-12, 12, -20), Vector3(0, 9, 0)],
	["snow_giant", "res://scripts/boss/snow_giant_boss.gd", Vector3(6, 8, 18), Vector3(1, 5, 0)],
	["static", "res://scripts/boss/static_boss.gd", Vector3(0, 8, 14), Vector3(0, 6.5, 0)],
]


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute("user://boss_shots")
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.55, 0.75, 0.95)
	env.environment.ambient_light_color = Color(0.8, 0.8, 0.9)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, 30, 0)
	add_child(sun)
	var cam := Camera3D.new()
	add_child(cam)
	cam.current = true
	for b in BOSSES:
		var boss := Node3D.new()
		boss.set_script(load(b[1]))
		add_child(boss)
		cam.position = b[2]
		cam.look_at(b[3])
		for i in 20:
			await get_tree().process_frame
		var img := get_viewport().get_texture().get_image()
		img.save_png("user://boss_shots/%s.png" % b[0])
		print("SHOT ", ProjectSettings.globalize_path("user://boss_shots/%s.png" % b[0]))
		boss.queue_free()
		await get_tree().process_frame
	get_tree().quit()
