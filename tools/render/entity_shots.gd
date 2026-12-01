extends Node3D
## Tripo görünüşlü nesneleri bir sırada dizip ekran görüntüsü alır (pencereli çalıştır):
##   godot --path . tools/render/entity_shots.tscn  → user://entity_shots/*.png

const ROWS := [
	["items", [
		["res://scripts/entities/battery.gd", {}],
		["res://scripts/entities/golden_screw.gd", {}],
		["res://scripts/entities/core_cell.gd", {}],
		["res://scripts/entities/checkpoint.gd", {}],
		["res://scripts/entities/crate.gd", {}],
		["res://scripts/entities/trampoline.gd", {}],
		["res://scripts/entities/heavy_button.gd", {}],
		["res://scripts/entities/metal_block.gd", {}],
		["res://scripts/setpiece/cannon.gd", {"offset": Vector3(0, 0, -10)}],
	]],
	["enemies", [
		["res://scripts/entities/enemy.gd", {"kind": "vidabocek"}],
		["res://scripts/entities/enemy.gd", {"kind": "zipzip"}],
		["res://scripts/entities/enemy.gd", {"kind": "hurdaci"}],
		["res://scripts/entities/enemy.gd", {"kind": "atici"}],
		["res://scripts/entities/enemy.gd", {"kind": "dikenli"}],
		["res://scripts/entities/lost_robot.gd", {}],
		["res://scripts/abilities/copy_source.gd", {"ability": "yay"}],
		["res://scripts/abilities/copy_source.gd", {"ability": "balon"}],
		["res://scripts/abilities/copy_source.gd", {"ability": "kaya"}],
		["res://scripts/abilities/copy_source.gd", {"ability": "pervane"}],
		["res://scripts/abilities/copy_source.gd", {"ability": "buz"}],
	]],
	["misc", [
		["res://scripts/entities/gate.gd", {}],
		["res://scripts/entities/hazard.gd", {"size": Vector2(4, 2)}],
		["res://scripts/entities/platforms.gd", {"size": Vector3(3, 0.5, 3), "position": Vector3(0, 1.5, 0)}],
		["res://scripts/npc/piril.gd", {}],
	]],
]


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute("user://entity_shots")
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
	var floor := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(200, 200)
	floor.mesh = pm
	add_child(floor)
	var fb := StaticBody3D.new()
	var fcs := CollisionShape3D.new()
	fcs.shape = WorldBoundaryShape3D.new()
	fb.add_child(fcs)
	add_child(fb)
	var cam := Camera3D.new()
	add_child(cam)
	cam.current = true
	for row in ROWS:
		var holder := Node3D.new()
		add_child(holder)
		var list: Array = row[1]
		var gap := 2.6
		for i in list.size():
			var e = list[i]
			var scr: Script = load(e[0])
			var n: Node3D = ClassDB.instantiate(scr.get_instance_base_type())
			n.set_script(scr)
			for k in e[1]:
				n.set(k, e[1][k])
			n.position.x = (i - (list.size() - 1) / 2.0) * gap
			holder.add_child(n)
		var w := list.size() * gap
		cam.fov = 40
		cam.position = Vector3(0, w * 0.22, w * 1.25)
		cam.look_at(Vector3(0, 0.9, 0))
		for i in 30:
			await get_tree().process_frame
		var img := get_viewport().get_texture().get_image()
		img.save_png("user://entity_shots/%s.png" % row[0])
		print("SHOT ", ProjectSettings.globalize_path("user://entity_shots/%s.png" % row[0]))
		holder.queue_free()
		await get_tree().process_frame
	get_tree().quit()
