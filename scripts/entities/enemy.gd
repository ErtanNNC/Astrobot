extends CharacterBody3D
## Düşmanlar. Üstüne zıplanınca ya da Kaya ile ezilince yenilir; yandan değerse Bip hasar alır.
## Türler:
##  vidabocek – Vidaböcek: bir çizgide ileri geri yürür, kenarda döner.
##  zipzip    – Zıpzıp: yerinde zıplar, Bip yaklaşınca ona doğru seker.
##  hurdaci   – Hurda Goblin: Bip'i görünce kovalar, uzaklaşınca evine döner.
##  atici     – Atıcı: havada süzülür, Bip yaklaşınca nişan alıp yavaş bir enerji topu atar (önce şişer).
##  dikenli   – Dikenli: Vidaböcek gibi yürür ama sırtı dikenlidir; üstüne zıplanamaz (Vuruş ya da Kaya ile).
## Görünüş bölüme göre değişir (CHAPTER_SKINS): yengeç/kurukafa → kurbağa, örümcek, sıçan, eşek arısı.

@export_enum("vidabocek", "zipzip", "hurdaci", "atici", "dikenli") var kind := "vidabocek"
@export var patrol := 3.0        ## m, başlangıçtan her iki yöne
@export var speed := 1.6         ## m/s
@export var batteries := 3       ## yenilince saçılan pil
@export_enum("auto", "crab", "skull", "goblin", "frog", "spider", "rat", "wasp") var skin := "auto"   ## auto: bölüme göre seçilir

## Görünüş (davranış türden gelir). Bölümlere göre çeşit: her bölümün kendi yaratıkları olsun.
const SKINS := {
	"crab": ["res://assets/models/quaternius/enemies/Crab.gltf", 0.42],
	"skull": ["res://assets/models/quaternius/enemies/Skull.gltf", 0.38],
	"goblin": ["res://assets/models/quaternius/enemies/Enemy.gltf", 0.38],
	"frog": ["res://assets/models/quaternius/easy_enemies/Frog.fbx", 0.3],
	"spider": ["res://assets/models/quaternius/easy_enemies/Spider.fbx", 0.26],
	"rat": ["res://assets/models/quaternius/easy_enemies/Rat.fbx", 0.34],
	"wasp": ["res://assets/models/quaternius/easy_enemies/Wasp.fbx", 0.28],
}
## Tripo Studio görünüşleri (assets/models/tripo/enemies): tür → bölüm → dosya. Dosya yoksa eski SKINS kullanılır.
const TRIPO := {
	"vidabocek": {"chapter1": "vidabocek", "chapter2": "vidabocek_ch2", "chapter3": "vidabocek_ch3", "chapter4": "vidabocek_ch4",
		"chapter5": "vidabocek_ch5"},
	"zipzip": {"chapter1": "zipzip", "chapter2": "zipzip_ch2", "chapter3": "zipzip_ch3", "chapter4": "zipzip_ch4",
		"chapter5": "zipzip_ch5"},
	"atici": {"chapter1": "atici", "chapter2": "atici_ch2", "chapter3": "atici_ch3", "chapter4": "atici_ch4",
		"chapter5": "atici_ch5"},
	"dikenli": {"chapter1": "dikenli", "chapter2": "dikenli_ch2", "chapter3": "dikenli_ch3", "chapter4": "dikenli_ch4",
		"chapter5": "dikenli_ch5"},
}
## Hurda Goblin iskeleti bölüme göre (hepsi Mixamo düzeni; animasyonlar ortak)
const HURDACI_RIG := {"chapter1": "hurdaci_rig_lite", "chapter2": "hurdaci_ch2_rig_lite", "chapter3": "hurdaci_ch3_rig_lite",
	"chapter4": "hurdaci_ch4_rig_lite", "chapter5": "hurdaci_ch5_rig_lite"}
## Görünüş kutusu (m): genişlik, yükseklik
const TRIPO_SIZE := {"vidabocek": Vector2(1.25, 1.0), "zipzip": Vector2(1.1, 1.25), "atici": Vector2(1.3, 1.0),
	"dikenli": Vector2(1.3, 1.15), "hurdaci": Vector2(1.6, 1.45)}

## Bölüm → [vidabocek, zipzip, hurdaci] görünüşü
const CHAPTER_SKINS := {
	"chapter1": ["crab", "skull", "goblin"],
	"chapter2": ["crab", "frog", "goblin"],
	"chapter3": ["spider", "frog", "goblin"],
	"chapter4": ["rat", "wasp", "goblin"],
}


var _home := Vector3.ZERO
var _dir := 1.0
var _dead := false
var _model: Node3D
var _anim: AnimationPlayer
var _hop_timer := 1.0
var _gravity := 30.0
var _hurt_area: Area3D
var _axis := Vector3.RIGHT
var _frozen := 0.0
var _ice: StaticBody3D
var _base_scale := 0.4
var _shot_timer := 2.0
var _aiming := 0.0
var _bob: Node3D        ## Tripo modelleri animasyonsuz: yürürken sallanma/zıplama bu düğümle
var _bob_t := 0.0
var _death := "pop"     ## "stomp" (ezildi: yassılır), "spin" (vuruldu: dönerek fırlar), "pop"
var _gloat := 0.0       ## Bip'e vurunca sevinç zıplaması (s)

const HOVER_HEIGHT := 1.3        ## m (atıcı)
const SHOT_RANGE := 13.0         ## m
const SHOT_PERIOD := 2.6         ## s, iki atış arası
const SHOT_WARN := 0.55          ## s, atıştan önce şişme (oyuncuya haber)
const SHOT_SPEED := 6.5          ## m/s


func _ready() -> void:
	add_to_group("enemy")
	add_to_group("stompable")
	add_to_group("poundable")
	_home = global_position
	_axis = global_basis.x.normalized()
	rotation = Vector3.ZERO
	collision_layer = 4
	collision_mask = 1 | 2
	var cs := CollisionShape3D.new()
	var sh := CapsuleShape3D.new()
	sh.radius = 0.45
	sh.height = 1.0
	cs.shape = sh
	cs.position.y = 0.5
	add_child(cs)
	_model = _tripo_model() if skin == "auto" else null
	if _model:
		_base_scale = 1.0
	else:
		var sk := skin if skin != "auto" else _chapter_skin()
		_model = load(SKINS[sk][0]).instantiate()
		_base_scale = float(SKINS[sk][1])
		_model.scale = Vector3.ONE * _base_scale
	add_child(_model)
	_anim = _model.find_child("AnimationPlayer", true, false)
	if _anim:
		for n in _anim.get_animation_list():
			if n.ends_with("Walk") or n.ends_with("Idle") or n.ends_with("Flying"):
				_anim.get_animation(n).loop_mode = Animation.LOOP_LINEAR
		_play("Walk" if kind != "zipzip" else "Idle")
		_play_fallback()
	# Bip'e değme alanı (yandan hasar)
	_hurt_area = Area3D.new()
	_hurt_area.collision_layer = 0
	_hurt_area.collision_mask = 1
	var hs := CollisionShape3D.new()
	var hsh := SphereShape3D.new()
	hsh.radius = 0.62
	hs.shape = hsh
	hs.position.y = 0.45
	_hurt_area.add_child(hs)
	add_child(_hurt_area)
	_hurt_area.body_entered.connect(_on_touch)
	_hop_timer = randf_range(0.5, 1.5)
	if kind == "atici":
		# Havada süzülür: gövde 1,3 m yukarıda, yerçekimi yok
		_gravity = 0.0
		global_position.y += HOVER_HEIGHT
		_home = global_position
		_shot_timer = randf_range(1.0, SHOT_PERIOD)
	elif kind == "dikenli" and _bob == null:
		# Sırtta kırmızı dikenler: "üstüne basma" işareti (sanat yönü: tehlike kırmızı ve sivri)
		var spike_mat := AbilityModels.mat(Color(0.95, 0.25, 0.2), 0.4, 0.4)
		for k in 5:
			var cone := CylinderMesh.new()
			cone.top_radius = 0.0
			cone.bottom_radius = 0.13
			cone.height = 0.42
			cone.radial_segments = 8
			var a := TAU * k / 5.0
			var off := Vector3(cos(a) * 0.26, 0.98, sin(a) * 0.26) if k < 4 else Vector3(0, 1.08, 0)
			var sp := AbilityModels.mesh_node(cone, spike_mat, off)
			sp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(sp)


func _chapter_name() -> String:
	var n: Node = self
	while n:
		if n.scene_file_path != "" and "/chapter" in n.scene_file_path:
			var i := n.scene_file_path.find("/chapter")
			return n.scene_file_path.substr(i + 1, 8)
		n = n.get_parent()
	return "chapter1"


## Tripo görünüşü: dış düğüm (dönme/ölçek oyun kodunda) → _bob (sallanma) → model.
## Hurda Goblin iskeletli: koşu/bekleme animasyonu oynatır.
func _tripo_model() -> Node3D:
	var sz: Vector2 = TRIPO_SIZE.get(kind, Vector2(1.2, 1.1))
	var box := Vector3(sz.x, sz.y, sz.x)
	var m: Node3D = null
	if kind == "hurdaci":
		var rig: String = HURDACI_RIG.get(_chapter_name(), "hurdaci_rig_lite")
		m = BossSkin.rigged("rigged/" + rig + ".glb", {"Walk": "rigged/anims/hurdaci_run.glb",
			"Idle": "rigged/anims/hurdaci_idle.glb"}, Vector3(sz.y * 1.4, sz.y, sz.y * 1.4))
		if m == null:
			m = BossSkin.fit("enemies/hurdaci.glb", Vector3(sz.y * 1.4, sz.y, sz.y * 1.4))
	else:
		var table: Dictionary = TRIPO.get(kind, {})
		var ch := _chapter_name()
		var f: String = table.get(ch, table.get("chapter1", ""))
		if f == "":
			return null
		m = BossSkin.fit("enemies/" + f + ".glb", box)
	if m == null:
		return null
	var outer := Node3D.new()
	_bob = Node3D.new()
	outer.add_child(_bob)
	_bob.add_child(m)
	if kind == "atici":
		m.position.y = -0.1
	return outer


## Animasyonsuz Tripo modellerine canlılık: yürürken paytak sallanma, zıplarken esneme, uçarken süzülme.
func _animate_bob(delta: float) -> void:
	if _bob == null:
		return
	if _gloat > 0.0:
		# Bip'e vurdu: sevinçle iki kez zıplar ve kendi çevresinde döner
		_gloat -= delta
		var g := 1.0 - _gloat / 0.5
		_bob.position.y = absf(sin(g * TAU)) * 0.35
		_bob.rotation.y = g * TAU
		return
	_bob.rotation.y = 0.0
	if _anim != null:
		return
	_bob_t += delta
	var hv := Vector2(velocity.x, velocity.z).length()
	match kind:
		"atici":
			_bob.position.y = sin(_bob_t * 3.0) * 0.06
			_bob.rotation.z = sin(_bob_t * 2.2) * 0.08
		"zipzip":
			var sy := 1.0
			if is_on_floor():
				sy = 1.0 - 0.12 * absf(sin(_bob_t * 6.0))
			else:
				sy = clampf(1.0 + velocity.y * 0.03, 0.85, 1.2)
			var sx := 1.0 / sqrt(sy)
			_bob.scale = _bob.scale.lerp(Vector3(sx, sy, sx), 12 * delta)
		_:
			var f := clampf(hv / maxf(speed, 0.1), 0.0, 1.0)
			_bob.position.y = absf(sin(_bob_t * 10.0)) * 0.07 * f
			_bob.rotation.z = sin(_bob_t * 10.0) * 0.1 * f


## Dönerken küçük bir sıçrama ve şaşırma (Tripo modelleri).
func _turn_hop() -> void:
	if _bob == null or _gloat > 0.0:
		return
	var tw := create_tween()
	tw.tween_property(_bob, "scale", Vector3(1.15, 0.8, 1.15), 0.06)
	tw.tween_property(_bob, "scale", Vector3(0.9, 1.15, 0.9), 0.08)
	tw.tween_property(_bob, "scale", Vector3.ONE, 0.15).set_trans(Tween.TRANS_BACK)


func _chapter_skin() -> String:
	var path := ""
	var n: Node = self
	while n:
		if n.scene_file_path != "" and "/chapter" in n.scene_file_path:
			path = n.scene_file_path
			break
		n = n.get_parent()
	if kind == "atici":
		return "wasp"
	var i := ["vidabocek", "zipzip", "hurdaci"].find(kind if kind != "dikenli" else "vidabocek")
	for ch in CHAPTER_SKINS:
		if "/" + ch + "/" in path:
			return CHAPTER_SKINS[ch][i]
	return CHAPTER_SKINS["chapter1"][i]


## Yürüme/bekleme animasyonu olmayan modeller (eşek arısı) uçma animasyonunu oynatır.
func _play_fallback() -> void:
	if _anim and _anim.current_animation == "":
		for a in _anim.get_animation_list():
			if a.ends_with("Flying") or a.ends_with("Idle"):
				_anim.play(a)
				return


func _play(n: String) -> void:
	if not _anim:
		return
	for a in _anim.get_animation_list():
		if a.ends_with(n):
			if _anim.current_animation != a:
				_anim.play(a, 0.15)
			return


func _physics_process(delta: float) -> void:
	if _dead:
		return
	if _frozen > 0.0:
		_frozen -= delta
		if _frozen <= 0.0:
			_unfreeze()
		return
	_animate_bob(delta)
	var bip := get_tree().get_first_node_in_group("player") as Node3D
	match kind:
		"atici":
			_process_shooter(delta, bip)
		"vidabocek", "dikenli":
			var off := (global_position - _home).dot(_axis)
			if (off > patrol and _dir > 0) or (off < -patrol and _dir < 0) or is_on_wall() or (is_on_floor() and not _ground_ahead()):
				_dir = -_dir
				_turn_hop()
			var v := _axis * _dir * speed
			velocity.x = v.x
			velocity.z = v.z
			_model.rotation.y = lerp_angle(_model.rotation.y, atan2(v.x, v.z), 8 * delta)
		"zipzip":
			velocity.x = move_toward(velocity.x, 0, 4 * delta)
			velocity.z = move_toward(velocity.z, 0, 4 * delta)
			if is_on_floor():
				_hop_timer -= delta
				if _hop_timer <= 0.0:
					_hop_timer = randf_range(0.9, 1.4)
					velocity.y = 8.0
					if bip and bip.global_position.distance_to(global_position) < 7.0:
						var to := (bip.global_position - global_position)
						to.y = 0
						velocity += to.normalized() * 3.0
						_model.rotation.y = atan2(to.x, to.z)
					_play("Jump")
			elif velocity.y < 0 and _anim:
				_play("Idle")
		"hurdaci":
			var target := _home
			if bip and bip.global_position.distance_to(global_position) < 8.0 and absf(bip.global_position.y - global_position.y) < 2.0:
				target = bip.global_position
			var to := target - global_position
			to.y = 0
			if to.length() > 0.3 and (target != _home or to.length() > 0.5):
				var v := to.normalized() * speed * (1.6 if target != _home else 1.0)
				if is_on_floor() and not _ground_ahead_dir(v.normalized()):
					v = Vector3.ZERO
				velocity.x = v.x
				velocity.z = v.z
				_model.rotation.y = lerp_angle(_model.rotation.y, atan2(to.x, to.z), 8 * delta)
				_play("Walk")
			else:
				velocity.x = 0
				velocity.z = 0
				_play("Idle")
	if not is_on_floor():
		velocity.y -= _gravity * delta
	move_and_slide()
	if global_position.y < _home.y - 20:
		queue_free()


## Atıcı: yerinde süzülür, menzildeki Bip'e döner; atıştan önce şişerek haber verir, sonra mermi yollar.
func _process_shooter(delta: float, bip: Node3D) -> void:
	velocity = Vector3.ZERO
	global_position.y = _home.y + sin(Time.get_ticks_msec() * 0.003 + _home.x) * 0.15
	if bip == null:
		return
	var to := bip.global_position + Vector3.UP * 0.5 - global_position
	if to.length() > SHOT_RANGE:
		_aiming = 0.0
		_model.scale = _model.scale.lerp(Vector3.ONE * _base_scale, 6 * delta)
		return
	_model.rotation.y = lerp_angle(_model.rotation.y, atan2(to.x, to.z), 6 * delta)
	_shot_timer -= delta
	if _shot_timer <= SHOT_WARN:
		_aiming = 1.0 - clampf(_shot_timer / SHOT_WARN, 0.0, 1.0)
		_model.scale = Vector3.ONE * _base_scale * (1.0 + 0.35 * _aiming)
	if _shot_timer <= 0.0:
		_shot_timer = SHOT_PERIOD
		_aiming = 0.0
		_model.scale = Vector3.ONE * _base_scale
		var shot := Area3D.new()
		shot.set_script(load("res://scripts/entities/enemy_shot.gd"))
		get_parent().add_child(shot)
		shot.global_position = global_position + Vector3.UP * 0.3 + to.normalized() * 0.6
		shot.velocity = to.normalized() * SHOT_SPEED
		Sfx.play("magnet", -8.0, 1.6)


func _ground_ahead() -> bool:
	return _ground_ahead_dir(_axis * _dir)


func _ground_ahead_dir(d: Vector3) -> bool:
	var space := get_world_3d().direct_space_state
	var from := global_position + d * 0.6 + Vector3.UP * 0.4
	var q := PhysicsRayQueryParameters3D.create(from, from + Vector3.DOWN * 1.4, 1, [get_rid()])
	return not space.intersect_ray(q).is_empty()


## Buz yeteneği: düşman buz kütlesine dönüşür; üstüne çıkılabilir, zarar vermez.
func freeze(t: float) -> void:
	_frozen = t
	velocity = Vector3.ZERO
	if _anim:
		_anim.pause()
	if _ice == null:
		_ice = StaticBody3D.new()
		var cs := CollisionShape3D.new()
		var b := BoxShape3D.new()
		b.size = Vector3(1.5, 1.3, 1.5)
		cs.shape = b
		cs.position.y = 0.65
		_ice.add_child(cs)
		var m := BoxMesh.new()
		m.size = Vector3(1.55, 1.35, 1.55)
		var mat := AbilityModels.mat(Color(0.65, 0.9, 1.0, 0.55), 0.05, 0.4)
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_ice.add_child(AbilityModels.mesh_node(m, mat, Vector3(0, 0.65, 0)))
		add_child(_ice)
	_ice.scale = Vector3.ZERO
	create_tween().tween_property(_ice, "scale", Vector3.ONE, 0.2).set_trans(Tween.TRANS_BACK)


func _unfreeze() -> void:
	if _anim:
		_anim.play()
	if _bob:
		# Buzdan çıkınca silkinir
		var tw := create_tween()
		for i in 4:
			tw.tween_property(_bob, "rotation:z", 0.25 * (1 if i % 2 == 0 else -1), 0.05)
		tw.tween_property(_bob, "rotation:z", 0.0, 0.05)
	if _ice:
		_ice.queue_free()
		_ice = null
	Sfx.play("glass", -6.0, 0.7)


func _on_touch(b: Node) -> void:
	if _dead or not (b is Bip) or _frozen > 0.0:
		return
	var bip: Bip = b
	if bip.spin_left > 0.0:
		on_spin(bip)
		return
	if kind == "dikenli" and not bip.pounding and bip.global_position.y > global_position.y + 0.55:
		# Dikenlerin üstüne basılmaz: Bip sekip hasar alır (Kaya çakılması dikenleri ezer)
		bip.take_hit(global_position + Vector3.DOWN)
		_gloat = 0.5
		return
	if bip.pounding or (bip.global_position.y > global_position.y + 0.55 and bip.velocity.y < 1.0):
		on_stomp(bip)
	else:
		bip.take_hit(global_position)
		_gloat = 0.5


func on_stomp(bip: Node) -> void:
	if _dead:
		return
	if kind == "dikenli" and not (bip is Bip and (bip as Bip).pounding):
		if bip.has_method("take_hit"):
			bip.take_hit(global_position + Vector3.DOWN)
		return
	if bip.has_method("bounce"):
		bip.bounce(11.0)
	_death = "stomp"
	PlayLog.first("stomp")
	die()


func on_pound(_bip: Node) -> void:
	_death = "stomp"
	die()


## Bip'in dönme saldırısı.
func on_spin(_bip: Node) -> void:
	if _dead or _frozen > 0.0:
		return
	_death = "spin"
	die()


func die() -> void:
	if _dead:
		return
	_dead = true
	collision_layer = 0
	_hurt_area.set_deferred("monitoring", false)
	Sfx.play("pop")
	Haptics.vibrate(40)
	Daily.add("dusman")
	Fx.burst(global_position + Vector3.UP * 0.5, Color(1, 0.9, 0.4), 16, 4.0)
	Fx.ring(global_position, Color(1, 0.9, 0.4), 1.6, 0.3)
	Fx.hitstop(0.06)
	var cam := get_tree().get_first_node_in_group("follow_camera")
	if cam and cam.has_method("shake"):
		cam.shake(0.15)
	Battery.burst(get_parent(), global_position, batteries, String(name))
	BossSkin.flash(_model, Color(1, 1, 1, 0.85), 0.3)
	var tw := create_tween()
	if _death == "spin":
		# Vuruşla fırlar: dönerek yükselir, küçülerek kaybolur
		var away := Vector3.ZERO
		var b := get_tree().get_first_node_in_group("player") as Node3D
		if b:
			away = global_position - b.global_position
			away.y = 0.0
			away = away.normalized() * 2.2
		tw.set_parallel(true)
		tw.tween_property(_model, "position", _model.position + away + Vector3.UP * 1.6, 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(_model, "rotation:y", _model.rotation.y + TAU * 2.0, 0.45)
		tw.tween_property(_model, "rotation:z", 1.2, 0.45)
		tw.tween_property(_model, "scale", Vector3.ZERO, 0.25).set_delay(0.3)
		tw.chain().tween_callback(queue_free)
	elif _death == "stomp":
		# Ezildi: yamyassı olur, bir an bekler, sonra söner
		tw.tween_property(_model, "scale", _model.scale * Vector3(1.6, 0.12, 1.6), 0.08)
		tw.tween_interval(0.25)
		tw.tween_property(_model, "scale", Vector3.ZERO, 0.18)
		tw.tween_callback(queue_free)
	else:
		tw.tween_property(_model, "scale", _model.scale * Vector3(1.5, 0.2, 1.5), 0.1)
		tw.tween_property(_model, "scale", Vector3.ZERO, 0.25)
		tw.tween_callback(queue_free)
