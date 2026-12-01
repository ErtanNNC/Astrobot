class_name HeartPickup
extends Area3D
## Kalp pili: bir can geri verir. Bip'in canı eksikken kırılan sandıktan düşer (bkz. crate.gd).
## Kayda yazılmaz; alınmazsa 20 saniye sonra söner.

const LIFETIME := 20.0

var _t := 0.0
var _model: Node3D
var _taken := false


## Canı eksikse sandığın yerinde bir kalp bırakır.
static func maybe_drop(parent: Node, pos: Vector3) -> void:
	if GameState.safe_mode or GameState.lives >= GameState.MAX_LIVES:
		return
	var h := HeartPickup.new()
	parent.add_child(h)
	h.global_position = pos + Vector3.UP * 0.9


func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	var cs := CollisionShape3D.new()
	var sh := SphereShape3D.new()
	sh.radius = 0.6
	cs.shape = sh
	add_child(cs)
	_model = BossSkin.fit("items/heart_battery.glb", Vector3(0.8, 0.8, 0.5), Vector3(0, -0.4, 0))
	if _model == null:
		var m := SphereMesh.new()
		m.radius = 0.3
		m.height = 0.6
		_model = AbilityModels.mesh_node(m, AbilityModels.mat(Color(1, 0.25, 0.35), 0.3, 0.6))
	add_child(_model)
	_model.scale = Vector3.ONE * 0.01
	create_tween().tween_property(_model, "scale", Vector3.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	body_entered.connect(_on_body)


func _process(delta: float) -> void:
	_t += delta
	_model.rotation.y = _t * 2.0
	_model.position.y = sin(_t * 3.0) * 0.1
	if _t > LIFETIME - 3.0:
		_model.visible = int(_t * 8.0) % 2 == 0   # sönmeden önce yanıp söner
	if _t > LIFETIME and not _taken:
		queue_free()


func _on_body(b: Node) -> void:
	if _taken or not (b is Bip):
		return
	_taken = true
	GameState.gain_life()
	Sfx.play("charge")
	Haptics.vibrate(20)
	Fx.burst(global_position, Color(1, 0.35, 0.45), 12, 2.5)
	var tw := create_tween()
	tw.tween_property(_model, "scale", Vector3.ONE * 1.4, 0.12)
	tw.tween_property(_model, "scale", Vector3.ZERO, 0.15)
	tw.tween_callback(queue_free)
