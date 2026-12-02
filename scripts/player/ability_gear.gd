class_name AbilityGear
extends Node3D
## Yeteneğin Bip'in gövdesinde görünmesi (kafa üstü simge yerine):
## - Yay: iki ayağın altında yay; şarjda sıkışır, zıplarken uzar.
## - Pervane: kafadan çubuklu pervane çıkar; yükselirken hızla döner.
## - Kaya: gövde, kol ve bacaklar kırık taşlarla kaplanır; Bip biraz büyür.
## - Balon: kafada küçük, sönük balon; süzülürken şişip yukarı çıkar ve Bip'i taşır.
## Parçalar iskelet kemiklerinin dünya konumunu her karede izler (top_level), bu yüzden
## kemik eksenleri farklı modellerde (Bip, Yedek Bip) aynı görünür. Bkz. docs/features/kostum/design.md

const GEAR := ["yay", "pervane", "kaya", "balon"]
const SPRING_LEN := 0.3          ## m, yayın dinlenme boyu (Bip bu kadar yükselir)
const ROCK := "sources/rock_chip.glb"   ## Tripo kayasının ~300 üçgenlik kopyası (src_rock'tan)
const ROCK_SIZE := 1.18          ## Kaya: Bip'in büyüme oranı
## Taş kabuğu: [kemik, kemik boyunca (0 = baş, 1 = çocuk kemik), boyut, dışa itme (m)]
const SHARDS := [
	["Spine1", 0.5, 0.17, 0.16], ["Spine2", 0.4, 0.19, 0.17], ["Spine2", 0.8, 0.15, 0.17], ["Hips", 0.3, 0.17, 0.14],
	["LeftArm", 0.5, 0.12, 0.07], ["RightArm", 0.5, 0.12, 0.07], ["LeftForeArm", 0.5, 0.1, 0.06], ["RightForeArm", 0.5, 0.1, 0.06],
	["LeftUpLeg", 0.45, 0.13, 0.08], ["RightUpLeg", 0.45, 0.13, 0.08], ["LeftLeg", 0.5, 0.11, 0.07], ["RightLeg", 0.5, 0.11, 0.07],
	["LeftShoulder", 0.6, 0.12, 0.1], ["RightShoulder", 0.6, 0.12, 0.1],
	["LeftFoot", 0.3, 0.1, 0.06], ["RightFoot", 0.3, 0.1, 0.06],
]
## Kafadaki taşlar: kafa merkezine göre (Bip'in yönünde; +Z yüz, yüzün önü boş kalır) [konum, boyut]
const HEAD_SHARDS := [
	[Vector3(0.27, 0.0, -0.02), 0.15], [Vector3(-0.27, 0.04, 0.0), 0.14], [Vector3(0.1, 0.25, -0.06), 0.16],
	[Vector3(-0.14, 0.23, 0.04), 0.13], [Vector3(0.0, 0.08, -0.25), 0.17], [Vector3(0.2, 0.18, 0.12), 0.1],
	[Vector3(-0.22, -0.14, -0.08), 0.12],
]

var bip: Bip
var skel: Skeleton3D
var ability := ""
var lift := 0.0            ## model bu kadar yukarı kaldırılır (yaylar yere değsin)
var size_mult := 1.0       ## model ölçeği çarpanı (Kaya)

var _parts: Array = []     ## [düğüm, kemik, çocuk kemik, t, itme, dönüş]
var _springs: Array[Node3D] = []
var _prop: Node3D
var _blades: Node3D
var _balloon: Node3D
var _balloon_s := 0.0
var _grow := 0.0           ## 0 → 1: parçaların çıkış animasyonu
var _t := 0.0
var _stretch := 1.0
var _stone: StandardMaterial3D
var head_top := 0.0        ## m, kafa kemiği ucundan kafanın tepesine (Tripo iskeletinde uç kafanın ortasında kalır)
var antenna_top := Vector3.ZERO   ## modelin en yüksek noktası (anten topu), kafa ucu kemiğinin uzayında


func setup(b: Bip, sk: Skeleton3D, model: Node3D) -> void:
	bip = b
	skel = sk
	_measure_head(model)
	if ability != "":
		var a := ability
		ability = ""
		set_ability(a)


static func has_gear(a: String) -> bool:
	return a in GEAR


func set_ability(a: String) -> void:
	if a == ability:
		return
	ability = a
	for c in get_children():
		c.queue_free()
	_parts.clear()
	_springs.clear()
	_prop = null
	_blades = null
	_balloon = null
	_balloon_s = 0.0
	_grow = 0.0
	if skel == null:
		return
	match a:
		"yay":
			for side in ["Left", "Right"]:
				var s := _make_spring()
				add_child(s)
				_springs.append(s)
				s.set_meta("bone", _bone(side + "Foot"))
		"pervane":
			_prop = _make_propeller()
			add_child(_prop)
		"balon":
			_balloon = _make_balloon()
			add_child(_balloon)
		"kaya":
			if bip and bip.is_inside_tree():
				Fx.burst(bip.global_position + Vector3(0, 0.7, 0), Color(0.56, 0.51, 0.46), 14, 2.5)
			var rng := RandomNumberGenerator.new()
			rng.seed = 7
			for sh in SHARDS:
				var b := _bone(sh[0])
				if b < 0:
					continue
				var kids := skel.get_bone_children(b)
				var holder := _chip(float(sh[2]) * 1.5 * rng.randf_range(0.85, 1.2), rng)
				_parts.append([holder, b, kids[0] if kids.size() > 0 else -1, float(sh[1]), float(sh[3])])
			var hb := _bone("HeadTop_End")
			if hb >= 0 and head_top > 0.0:
				for sh in HEAD_SHARDS:
					var holder := _chip(float(sh[1]) * 1.5 * rng.randf_range(0.9, 1.15), rng)
					_parts.append([holder, hb, -2, 0.0, 0.0, sh[0]])


## Dinlenme pozunda kafanın tepesini (kafa ucu kemiğinin hizasında) ve en yüksek noktayı ölçer.
func _measure_head(model: Node3D) -> void:
	head_top = 0.0
	antenna_top = Vector3.ZERO
	var hb := _bone("HeadTop_End")
	if hb < 0 or model == null:
		return
	var inv := skel.global_transform.affine_inverse()
	var bone_rest := skel.get_bone_global_rest(hb)
	var hp := bone_rest.origin                       # iskelet uzayı
	var unit := (skel.global_transform.basis.get_scale().x)
	var best := -INF
	var hi := -INF
	for mi in model.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		var xf := inv * m.global_transform
		for si in m.mesh.get_surface_count():
			for v in m.mesh.surface_get_arrays(si)[Mesh.ARRAY_VERTEX]:
				var p: Vector3 = xf * v
				if p.y > hi:
					hi = p.y
					antenna_top = p
				var d := Vector2(p.x - hp.x, p.z - hp.z).length() * unit
				if d < 0.09 and p.y > best:
					best = p.y
	if best > hp.y:
		head_top = (best - hp.y) * unit
	antenna_top = bone_rest.affine_inverse() * antenna_top


func _bone(n: String) -> int:
	if skel == null:
		return -1
	var i := skel.find_bone("mixamorig_" + n)
	if i < 0:
		i = skel.find_bone("mixamorig:" + n)
	return i


func _bone_pos(b: int) -> Vector3:
	return skel.global_transform * skel.get_bone_global_pose(b).origin


func _bone_basis(b: int) -> Basis:
	return (skel.global_transform.basis * skel.get_bone_global_pose(b).basis).orthonormalized()


func _yaw() -> Basis:
	return Basis(Vector3.UP, (get_parent() as Node3D).global_rotation.y)


func update(delta: float) -> void:
	if skel == null or ability == "" or not is_inside_tree():
		lift = lerpf(lift, 0.0, 12.0 * delta)
		size_mult = lerpf(size_mult, 1.0, 10.0 * delta)
		return
	_t += delta
	_grow = minf(_grow + delta * 3.0, 1.0)
	var pop := _ease_back(_grow)
	var on_floor := bip.is_on_floor()
	match ability:
		"yay":
			var cf: float = bip.charge_fraction()
			# Havada yükselirken uzar, düşerken toparlanır, şarjda sıkışır
			var target := 1.0 - cf * 0.55
			if not on_floor:
				target = 1.0 + clampf(bip.velocity.y * 0.05, -0.15, 0.4)
			_stretch = lerpf(_stretch, target, 18.0 * delta)
			var len := SPRING_LEN * _stretch * pop
			lift = len * 0.92 if on_floor else SPRING_LEN * 0.92 * pop
			for s in _springs:
				var b: int = s.get_meta("bone")
				if b < 0:
					continue
				var top := _bone_pos(b) + Vector3.DOWN * 0.05
				s.global_transform = Transform3D(_yaw().scaled(Vector3(pop, maxf(len / SPRING_LEN, 0.05), pop)), top)
		"pervane":
			var h := _bone("HeadTop_End")
			if h < 0:
				h = _bone("Head")
			if h >= 0:
				var bas := _bone_basis(h)
				_prop.global_transform = Transform3D(bas.scaled(Vector3.ONE * pop), _bone_pos(h) + bas.y * (head_top - 0.03))
				var fast: bool = bip.propelling or bip.dash_left > 0.0
				_blades.rotation.y += delta * (32.0 if fast else 4.0)
		"balon":
			var h := _bone("HeadTop_End")
			if h < 0:
				h = _bone("Head")
			if h >= 0:
				var want := 1.0 if bip.gliding else 0.32
				_balloon_s = lerpf(_balloon_s, want, (10.0 if bip.gliding else 5.0) * delta)
				var s := _balloon_s * pop
				var sway := Basis(Vector3.FORWARD, sin(_t * 2.3) * 0.12 * _balloon_s).rotated(Vector3.RIGHT, sin(_t * 1.7) * 0.08)
				_balloon.global_transform = Transform3D(_yaw() * sway, _bone_pos(h) + _bone_basis(h).y * (head_top - 0.02))
				_balloon.get_node("Ball").scale = Vector3(1, 1.12, 1) * s
				_balloon.get_node("Ball").position.y = 0.12 + 0.62 * s
				var rope := _balloon.get_node("Rope") as Node3D
				rope.scale = Vector3(1, maxf(0.12 + 0.62 * s, 0.01), 1)
		"kaya":
			for p in _parts:
				if p[2] == -2:
					# Kafa taşı: kafa merkezine göre sabit yerde, kafayla döner
					var hb: int = p[1]
					var bas := _bone_basis(hb)
					var center := _bone_pos(hb) + bas.y * (head_top * 0.33)
					var hy := _yaw()
					(p[0] as Node3D).global_transform = Transform3D(hy.scaled(Vector3.ONE * pop * size_mult), center + hy * (p[5] as Vector3) * size_mult)
					continue
				var a := _bone_pos(p[1])
				var c: Vector3 = _bone_pos(p[2]) if p[2] >= 0 else a
				var pos := a.lerp(c, p[3])
				# Gövdeden dışarı it: göğüs/kalça kemiklerinde öne-arkaya dönüşümlü, kollarda yatayda
				var hips := _bone_pos(_bone("Hips"))
				var out := pos - hips
				out.y = 0.0
				if out.length() < 0.06:
					var fwd := _yaw().z * (1.0 if _parts.find(p) % 2 == 0 else -1.0)   # göğüs/kalça: önde ve arkada sırayla
					out = fwd
				pos += out.normalized() * float(p[4]) * size_mult
				var h: Node3D = p[0]
				h.global_transform = Transform3D(_yaw().scaled(Vector3.ONE * pop * size_mult), pos)
	size_mult = lerpf(size_mult, ROCK_SIZE if ability == "kaya" else 1.0, 10.0 * delta)
	if ability != "yay":
		lift = lerpf(lift, 0.0, 12.0 * delta)


func _chip(size: float, rng: RandomNumberGenerator) -> Node3D:
	var holder := Node3D.new()
	holder.top_level = true
	var n := BossSkin.fit(ROCK, Vector3.ONE * size)
	if n:
		var piv := Node3D.new()
		piv.rotation = Vector3(rng.randf() * TAU, rng.randf() * TAU, rng.randf() * TAU)
		n.position.y = -size * 0.4
		piv.add_child(n)
		holder.add_child(piv)
		if _stone == null:
			# Sadeleştirilmiş kayanın dokusu bozuk: düz taş rengi, köşeli yüzler kırık taş gibi görünür
			_stone = StandardMaterial3D.new()
			_stone.albedo_color = Color(0.56, 0.51, 0.46)
			_stone.roughness = 0.85
		var tint := _stone.duplicate() as StandardMaterial3D
		tint.albedo_color = _stone.albedo_color * rng.randf_range(0.8, 1.1)
		for mi in n.find_children("*", "MeshInstance3D", true, false):
			(mi as MeshInstance3D).material_override = tint
			(mi as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(holder)
	return holder


static func _ease_back(x: float) -> float:
	var c := 1.70158
	return 1.0 + (c + 1.0) * pow(x - 1.0, 3) + c * pow(x - 1.0, 2)


# ---------- Parça modelleri (küçük, el yapımı) ----------

func _make_spring() -> Node3D:
	## Kök tepede (ayak), yay aşağı doğru uzanır; y ölçeği boyunu değiştirir.
	var root := Node3D.new()
	root.top_level = true
	var green := AbilityModels.mat(AbilityModels.color("yay"), 0.25)
	green.metallic = 0.5
	var coils := 6
	for i in coils:
		var t := TorusMesh.new()
		t.inner_radius = 0.045
		t.outer_radius = 0.075
		t.rings = 14
		t.ring_segments = 6
		var mi := AbilityModels.mesh_node(t, green, Vector3(0, -SPRING_LEN * (i + 0.5) / coils, 0), Vector3(0.18 * (1 if i % 2 == 0 else -1), 0, 0))
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(mi)
	var cap := CylinderMesh.new()
	cap.top_radius = 0.09
	cap.bottom_radius = 0.1
	cap.height = 0.035
	cap.radial_segments = 14
	cap.rings = 1
	var red := AbilityModels.mat(Color(0.95, 0.3, 0.25), 0.35)
	root.add_child(AbilityModels.mesh_node(cap, red, Vector3(0, -0.005, 0)))
	root.add_child(AbilityModels.mesh_node(cap, red, Vector3(0, -SPRING_LEN, 0)))
	return root


func _make_propeller() -> Node3D:
	var root := Node3D.new()
	root.top_level = true
	var stick := CylinderMesh.new()
	stick.top_radius = 0.018
	stick.bottom_radius = 0.026
	stick.height = 0.26
	stick.radial_segments = 10
	stick.rings = 1
	var steel := AbilityModels.mat(Color(0.75, 0.77, 0.82), 0.25)
	steel.metallic = 0.7
	root.add_child(AbilityModels.mesh_node(stick, steel, Vector3(0, 0.13, 0)))
	var hub := SphereMesh.new()
	hub.radius = 0.045
	hub.height = 0.09
	hub.radial_segments = 12
	hub.rings = 6
	root.add_child(AbilityModels.mesh_node(hub, AbilityModels.mat(AbilityModels.color("pervane"), 0.3), Vector3(0, 0.27, 0)))
	_blades = Node3D.new()
	_blades.position.y = 0.27
	root.add_child(_blades)
	var blade := BoxMesh.new()
	blade.size = Vector3(0.36, 0.02, 0.09)
	for i in 3:
		var col: Color = [Color(0.25, 0.6, 1.0), Color(1.0, 0.35, 0.35), Color(1.0, 0.82, 0.25)][i]
		var arm := Node3D.new()
		arm.rotation.y = i * TAU / 3.0
		_blades.add_child(arm)
		arm.add_child(AbilityModels.mesh_node(blade, AbilityModels.mat(col, 0.3), Vector3(0.2, 0, 0), Vector3(0.25, 0, 0)))
	return root


func _make_balloon() -> Node3D:
	var root := Node3D.new()
	root.top_level = true
	var ball := Node3D.new()
	ball.name = "Ball"
	root.add_child(ball)
	var sph := SphereMesh.new()
	sph.radius = 0.32
	sph.height = 0.64
	sph.radial_segments = 20
	sph.rings = 10
	var m := AbilityModels.mat(AbilityModels.color("balon"), 0.12)
	m.metallic_specular = 0.9
	m.rim_enabled = true
	m.rim = 0.4
	ball.add_child(AbilityModels.mesh_node(sph, m, Vector3(0, 0.3, 0)))
	var knot := CylinderMesh.new()
	knot.top_radius = 0.015
	knot.bottom_radius = 0.05
	knot.height = 0.07
	knot.radial_segments = 10
	knot.rings = 1
	ball.add_child(AbilityModels.mesh_node(knot, m, Vector3(0, -0.02, 0)))
	var shine := SphereMesh.new()
	shine.radius = 0.06
	shine.height = 0.12
	var wm := AbilityModels.mat(Color(1, 1, 1, 0.7), 0.0, 0.5)
	wm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ball.add_child(AbilityModels.mesh_node(shine, wm, Vector3(-0.12, 0.45, 0.22), Vector3.ZERO, Vector3(1, 1.6, 0.5)))
	# İp: kök kafada, birim boyda (y ölçeği boyunu verir)
	var rope_root := Node3D.new()
	rope_root.name = "Rope"
	root.add_child(rope_root)
	var rope := CylinderMesh.new()
	rope.top_radius = 0.008
	rope.bottom_radius = 0.008
	rope.height = 1.0
	rope.radial_segments = 6
	rope.rings = 1
	rope_root.add_child(AbilityModels.mesh_node(rope, AbilityModels.mat(Color(0.95, 0.95, 0.95)), Vector3(0, 0.5, 0)))
	return root
