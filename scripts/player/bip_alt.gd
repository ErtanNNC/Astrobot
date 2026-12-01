class_name BipAlt
## "Yedek Bip" kostümü: Tripo Studio ile üretilip iskeletlenen sarı robot (Mixamo düzeni).
## Kemik adları Pixabay Bip'inkilerle aynı olduğu için Bip'in bütün animasyonları (bip_anims.res)
## doğrudan oynar; yalnızca kalça konumu bu modelin ölçeğine çevrilir.
## Kullananlar: bip_visuals.gd (oyunda), skin_cards.gd (Kostüm Dolabı kartı). Bkz. docs/features/kostum/design.md

const RIG := "rigged/bip_alt_rig_lite.glb"
const ANIMS := "res://assets/models/pixabay/bip/bip_anims.res"
const HEIGHT := 1.15        ## m (Bip ~1,2 m antenlerle)
const BIP_HIPS_Y := 0.001971   ## Pixabay Bip iskeletinde kalça dinlenme yüksekliği (model birimi)

static var _lib_cache := {}


## Bip ölçüsünde, +Z'ye bakan model döndürür (kökü ölçeksiz). `aliases`: oyundaki ad → bip_anims.res adı.
## Dosya yoksa null.
static func make(aliases: Dictionary) -> Node3D:
	var h := BossSkin.fit(RIG, Vector3(1.6, HEIGHT, 1.6))
	if h == null:
		return null
	var sk := h.find_child("Skeleton3D", true, false) as Skeleton3D
	var ap := AnimationPlayer.new()
	ap.name = "AnimationPlayer"
	sk.get_parent().add_child(ap)
	ap.root_node = NodePath("..")
	ap.add_animation_library("", _library(aliases, sk.get_bone_rest(0).origin.y))
	return h


static func _library(aliases: Dictionary, hips_y: float) -> AnimationLibrary:
	var key := str(aliases.keys()) + str(snappedf(hips_y, 0.0001))
	if _lib_cache.has(key):
		return _lib_cache[key]
	var src: AnimationLibrary = load(ANIMS)
	var k := hips_y / BIP_HIPS_Y
	var conv := {}
	var lib := AnimationLibrary.new()
	for alias in aliases:
		var name: String = aliases[alias]
		if not conv.has(name):
			var a: Animation = src.get_animation(name).duplicate(true)
			for t in a.get_track_count():
				if a.track_get_type(t) == Animation.TYPE_POSITION_3D:
					for i in a.track_get_key_count(t):
						a.track_set_key_value(t, i, a.track_get_key_value(t, i) * k)
			conv[name] = a
		lib.add_animation(alias, conv[name])
	_lib_cache[key] = lib
	return lib


## Ara sahneler için Bip: oyuncunun seçtiği kostümün modeli (Pixabay Bip ya da Yedek Bip),
## eski Quaternius animasyon adlarıyla ("RobotArmature|Robot_Walking" ...) oynatılabilir.
static func story_bip() -> Node3D:
	var vis: Script = load("res://scripts/player/bip_visuals.gd")
	var aliases: Dictionary = vis.ALIASES
	var sk := GameState.skin_info(Settings.skin)
	if sk.get("model", "") == "bip_alt":
		var alt := make(aliases)
		if alt:
			return alt
	var m: Node3D = load(vis.NEW_DIR + "idle.fbx").instantiate()
	m.scale = Vector3.ONE * vis.NEW_SCALE
	var ap := m.get_node("AnimationPlayer") as AnimationPlayer
	var src: AnimationLibrary = load(ANIMS)
	var lib := AnimationLibrary.new()
	for alias in aliases:
		lib.add_animation(alias, src.get_animation(aliases[alias]))
	for l in ap.get_animation_library_list():
		ap.remove_animation_library(l)
	ap.add_animation_library("", lib)
	if ResourceLoader.exists(vis.LITE_MESH):
		for mi in m.find_children("*", "MeshInstance3D", true, false):
			(mi as MeshInstance3D).mesh = load(vis.LITE_MESH)
	# Kostüm rengi (renk kostümleri): Bip'in gölgelendiricisiyle
	for mi in m.find_children("*", "MeshInstance3D", true, false):
		var mesh_i := mi as MeshInstance3D
		for i in mesh_i.mesh.get_surface_count():
			var mat := mesh_i.get_active_material(i) as StandardMaterial3D
			if mat == null or mat.albedo_texture == null:
				continue
			var sm := ShaderMaterial.new()
			sm.shader = load("res://assets/shaders/bip_skin.gdshader")
			sm.set_shader_parameter("albedo_tex", mat.albedo_texture)
			sm.set_shader_parameter("hue_shift", float(sk.get("hue", 0.0)))
			sm.set_shader_parameter("sat_mul", float(sk.get("sat", 1.0)))
			sm.set_shader_parameter("val_mul", float(sk.get("val", 1.0)))
			sm.set_shader_parameter("glow", Vector3(1.0, 0.8, 0.3) * float(sk.get("glow", 0.0)))
			mesh_i.set_surface_override_material(i, sm)
	return m
