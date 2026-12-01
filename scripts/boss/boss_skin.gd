class_name BossSkin
## Patronlara Tripo ile üretilmiş görünüş modelleri takar (assets/models/tripo/bosses).
## Model dosyası yoksa null döner; patron o zaman eski basit şekilleriyle kurulur.
## Modeller yalnızca görünüştür: çarpışma ve oynanış patron betiğinde kalır.

const DIR := "res://assets/models/tripo/bosses/"
## Diğer klasörler: `fit("items/battery.glb", ...)` gibi klasörlü ad verilirse buradan aranır.
const ROOT := "res://assets/models/tripo/"


## Tripo modellerinin yüzü +X'e bakar. `face` yüzün bakacağı yön: +Z ya da -Z.
const FACE_PZ := -PI / 2
const FACE_NZ := PI / 2


## `file` modelini yükler, Y ekseninde `yaw` radyan döndürür (FACE_PZ / FACE_NZ),
## `size` kutusuna oranını bozmadan sığdırır, tabanını `bottom` noktasına (yerel) oturtur.
## `stretch` doğruysa her eksen ayrı ölçeklenir (kutuyu tam doldurur; kule gibi uzun parçalar için).
## Ölçek döndürmeden sonra uygulanır: `stretch` her yaw ile doğru çalışır.
static func fit(file: String, size: Vector3, bottom := Vector3.ZERO, yaw := FACE_PZ, stretch := false) -> Node3D:
	var path := (ROOT + file) if "/" in file else (DIR + file)
	if not ResourceLoader.exists(path):
		return null
	var scene := load(path) as PackedScene
	if scene == null:
		return null
	var model := scene.instantiate() as Node3D
	var holder := Node3D.new()
	holder.name = file.get_file().get_basename()
	# holder (taban noktası) → mid (ölçek, eksen başına olabilir) → model (yaw)
	var mid := Node3D.new()
	holder.add_child(mid)
	mid.add_child(model)
	model.rotation.y = yaw
	var box := _aabb(model, Transform3D.IDENTITY)
	holder.position = bottom
	if box.size == Vector3.ZERO:
		return holder
	var k := size / box.size
	if not stretch:
		var m: float = min(k.x, min(k.y, k.z))
		k = Vector3.ONE * m
	mid.scale = k
	var c := box.get_center()
	mid.position = Vector3(-c.x, -box.position.y, -c.z) * k
	return holder


## Vuruş parlaması: `root` altındaki bütün görünür parçalara kısa süre yarı saydam
## renk kaplaması (overlay) koyar ve söndürür. Tripo modellerinin dokusu bozulmaz.
static func flash(root: Node, c := Color(1, 1, 1, 0.8), t := 0.35) -> void:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = c
	var meshes := root.find_children("*", "MeshInstance3D", true, false)
	for n in meshes:
		(n as MeshInstance3D).material_overlay = m
	var tw := root.create_tween()
	tw.tween_property(m, "albedo_color:a", 0.0, t)
	tw.tween_callback(func() -> void:
		for n in meshes:
			if is_instance_valid(n) and (n as MeshInstance3D).material_overlay == m:
				(n as MeshInstance3D).material_overlay = null)


static func _aabb(n: Node, xf: Transform3D) -> AABB:
	var out := AABB()
	var first := true
	var t := xf
	if n is Node3D:
		t = xf * (n as Node3D).transform
	if n is MeshInstance3D and (n as MeshInstance3D).mesh:
		var b := t * (n as MeshInstance3D).mesh.get_aabb()
		out = b
		first = false
	for ch in n.get_children():
		var cb := _aabb(ch, t)
		if cb.size == Vector3.ZERO:
			continue
		out = cb if first else out.merge(cb)
		first = false
	return out


## Yarı saydam "zaten alındı" görünüşü (pil, vida): malzemeye dokunmadan bütün parçaları soldurur.
static func ghost(root: Node, amount := 0.65) -> void:
	for n in root.find_children("*", "GeometryInstance3D", true, false):
		(n as GeometryInstance3D).transparency = amount


## Gölge atmasın (küçük, çok sayıda nesne: telefon için ucuz) ve `far` metreden uzakta çizilmesin.
static func cheap(root: Node, far := 0.0) -> void:
	for n in root.find_children("*", "GeometryInstance3D", true, false):
		var g := n as GeometryInstance3D
		g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if far > 0.0:
			g.visibility_range_end = far


static var _anim_cache := {}
static var _src_hips := {}   ## animasyon dosyası → kaynak iskeletin kalça dinlenme yüksekliği


## İskeletli (Mixamo düzeni) Tripo karakteri: `fit` gibi yerleştirir, `anims` sözlüğündeki
## (ad → "rigged/anims/x.glb") animasyonları bir AnimationPlayer'a takar. "hurt" dışındakiler döngülü.
## Kalça kemiğinin yatay kayması silinir (yerinde koşu): hareketi oyun kodu yapar.
static func rigged(file: String, anims: Dictionary, size: Vector3, bottom := Vector3.ZERO, yaw := FACE_PZ) -> Node3D:
	var h := fit(file, size, bottom, yaw)
	if h == null:
		return null
	var skel := h.find_child("Skeleton3D", true, false)
	if skel == null:
		return h
	var lib := AnimationLibrary.new()
	for k in anims:
		var a := _clip(String(anims[k]))
		if a:
			var c := a.duplicate() as Animation
			c.loop_mode = Animation.LOOP_NONE if String(k).to_lower().contains("hurt") else Animation.LOOP_LINEAR
			_fit_hips(c, skel as Skeleton3D, _src_hips.get(String(anims[k]), 0.0))
			lib.add_animation(k, c)
	var ap := AnimationPlayer.new()
	ap.name = "AnimationPlayer"
	skel.get_parent().add_child(ap)
	ap.root_node = NodePath("..")
	ap.add_animation_library("", lib)
	return h


## Başka bir iskeletten gelen animasyonun kalça konumunu bu iskeletin boyuna ölçekler: hedef iskeletin
## kalça dinlenme yüksekliği / animasyon dosyasındaki kaynak iskeletinki (aynı Mixamo kemik adları, farklı boy:
## ör. Hurda Goblin animasyonları bölüm goblinlerinde). Kendi iskeletinde oran 1'dir, hiçbir şey değişmez.
static func _fit_hips(a: Animation, skel: Skeleton3D, src_rest_y: float) -> void:
	if src_rest_y <= 1e-5:
		return
	for t in a.get_track_count():
		if a.track_get_type(t) != Animation.TYPE_POSITION_3D or a.track_get_key_count(t) == 0:
			continue
		var bone := skel.find_bone(String(a.track_get_path(t).get_concatenated_subnames()))
		if bone < 0 or not skel.get_bone_name(bone).ends_with("Hips"):
			continue
		var r := skel.get_bone_rest(bone).origin.y / src_rest_y
		if absf(r - 1.0) < 0.03:
			continue
		for i in a.track_get_key_count(t):
			a.track_set_key_value(t, i, a.track_get_key_value(t, i) * r)


## Animasyon dosyasındaki kaynak iskeletin kalça dinlenme yüksekliği (yoksa 0).
static func _hips_rest(root: Node) -> float:
	var sk := root.find_child("Skeleton3D", true, false) as Skeleton3D
	if sk == null:
		return 0.0
	for b in sk.get_bone_count():
		if sk.get_bone_name(b).ends_with("Hips"):
			return sk.get_bone_rest(b).origin.y
	return 0.0


static func _clip(file: String) -> Animation:
	if _anim_cache.has(file):
		return _anim_cache[file]
	var out: Animation = null
	var path := ROOT + file
	if ResourceLoader.exists(path):
		var src: Node = (load(path) as PackedScene).instantiate()
		var sap := src.find_child("AnimationPlayer", true, false) as AnimationPlayer
		if sap and not sap.get_animation_list().is_empty():
			out = sap.get_animation(sap.get_animation_list()[0]).duplicate() as Animation
			for t in out.get_track_count():
				if out.track_get_type(t) == Animation.TYPE_POSITION_3D and String(out.track_get_path(t)).ends_with("Hips") \
						and out.track_get_key_count(t) > 0:
					var first: Vector3 = out.track_get_key_value(t, 0)
					for i in out.track_get_key_count(t):
						var v: Vector3 = out.track_get_key_value(t, i)
						out.track_set_key_value(t, i, Vector3(first.x, v.y, first.z))
		_src_hips[file] = _hips_rest(src)
		src.free()
	_anim_cache[file] = out
	return out
