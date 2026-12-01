extends Node3D
## Tripo modellerini ızgarada dizip tek ekran görüntüsü alır (pencereli çalıştır):
##   GLBS="enemies/a.glb,items/b.glb" OUT=grid godot --path . tools/render/glb_grid.tscn
## → user://glb_grid/<OUT>.png. Her model 1 m'lik kutuya sığdırılır, kameraya önden bakar.


func _ready() -> void:
	var files := OS.get_environment("GLBS").split(",", false)
	var out := OS.get_environment("OUT")
	if out == "":
		out = "grid"
	var cols := int(ceil(sqrt(files.size())))
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.55, 0.7, 0.85)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.8, 0.8, 0.85)
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-45, 30, 0)
	add_child(sun)
	for i in files.size():
		var m := BossSkin.fit(files[i], Vector3.ONE, Vector3.ZERO, BossSkin.FACE_PZ)
		if m == null:
			push_error("yüklenemedi: " + files[i])
			continue
		add_child(m)
		@warning_ignore("integer_division")
		m.position = Vector3((i % cols) * 1.5, -(i / cols) * 1.5, 0)
		var l := Label3D.new()
		l.text = files[i].get_file().get_basename()
		l.font_size = 24
		l.position = m.position + Vector3(0, -0.2, 0.6)
		add_child(l)
	var cam := Camera3D.new()
	var rows := int(ceil(files.size() / float(cols)))
	cam.position = Vector3((cols - 1) * 0.75, -(rows - 1) * 0.75 + 0.6, max(cols, rows) * 1.15 + 0.6)
	cam.rotation_degrees = Vector3(-12, 0, 0)
	add_child(cam)
	cam.make_current()
	for _i in 8:
		await get_tree().process_frame
	DirAccess.make_dir_recursive_absolute("user://glb_grid")
	get_viewport().get_texture().get_image().save_png("user://glb_grid/" + out + ".png")
	print("KAYIT ", ProjectSettings.globalize_path("user://glb_grid/" + out + ".png"))
	get_tree().quit()
