class_name BossSkin
## Patronlara Tripo ile üretilmiş görünüş modelleri takar (assets/models/tripo/bosses).
## Model dosyası yoksa null döner; patron o zaman eski basit şekilleriyle kurulur.
## Modeller yalnızca görünüştür: çarpışma ve oynanış patron betiğinde kalır.

const DIR := "res://assets/models/tripo/bosses/"


## Tripo modellerinin yüzü +X'e bakar. `face` yüzün bakacağı yön: +Z ya da -Z.
const FACE_PZ := -PI / 2
const FACE_NZ := PI / 2


## `file` modelini yükler, Y ekseninde `yaw` radyan döndürür (FACE_PZ / FACE_NZ),
## `size` kutusuna oranını bozmadan sığdırır, tabanını `bottom` noktasına (yerel) oturtur.
## `stretch` doğruysa her eksen ayrı ölçeklenir (kutuyu tam doldurur; kule gibi uzun parçalar için).
## `stretch` yalnızca yaw = 0 ile doğru çalışır (ölçek modelin kendi eksenlerinde uygulanır).
static func fit(file: String, size: Vector3, bottom := Vector3.ZERO, yaw := FACE_PZ, stretch := false) -> Node3D:
	var path := DIR + file
	if not ResourceLoader.exists(path):
		return null
	var scene := load(path) as PackedScene
	if scene == null:
		return null
	var model := scene.instantiate() as Node3D
	var holder := Node3D.new()
	holder.name = file.get_basename()
	holder.add_child(model)
	model.rotation.y = yaw
	var box := _aabb(model, Transform3D.IDENTITY)
	if box.size == Vector3.ZERO:
		return holder
	var k := size / box.size
	if not stretch:
		var m: float = min(k.x, min(k.y, k.z))
		k = Vector3.ONE * m
	model.scale = k
	var c := box.get_center()
	model.position = Vector3(-c.x, -box.position.y, -c.z) * k
	holder.position = bottom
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
