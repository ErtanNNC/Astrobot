class_name BipAlt
## Tripo Studio ile üretilip iskeletlenen Bip modelleri (Mixamo düzeni):
## - "bip_hero": oyunun asıl Bip'i (kendi karakterimiz; bütün renk kostümleri bunun üstüne boyanır)
## - "bip_alt": "Yedek Bip" kostümü
## Kemik adları Mixamo düzeninde olduğu için Bip'in bütün animasyonları (bip_anims.res)
## doğrudan oynar; yalnızca kalça konumu bu modelin ölçeğine çevrilir.
## Kullananlar: bip_visuals.gd (oyunda), skin_cards.gd (Kostüm Dolabı kartı). Bkz. docs/features/kostum/design.md

const RIG := "rigged/bip_alt_rig_lite.glb"
const RIGS := {"bip_alt": RIG, "bip_hero": "rigged/bip_hero_rig_lite.glb"}
const HEIGHTS := {"bip_alt": 1.15, "bip_hero": 1.2}
const ANIMS := "res://assets/models/bip/bip_anims.res"
const HEIGHT := 1.15        ## m (Bip ~1,2 m antenlerle)
const BIP_HIPS_Y := 0.001971   ## animasyonların kaydedildiği iskeletteki (eski Bip) kalça dinlenme yüksekliği

static var _lib_cache := {}


## Kostümün modeli: "bip_hero" (varsayılan), "bip_alt" ya da "" (model dosyası yoksa: sahnedeki Quaternius robotu).
static func kind_of(skin_id: String) -> String:
	var k := String(GameState.skin_info(skin_id).get("model", "bip_hero"))
	if not ResourceLoader.exists("res://assets/models/tripo/" + String(RIGS.get(k, ""))):
		return ""
	return k


## Bip ölçüsünde, +Z'ye bakan model döndürür (kökü ölçeksiz). `aliases`: oyundaki ad → bip_anims.res adı.
## Dosya yoksa null.
static func make(aliases: Dictionary, kind := "bip_alt") -> Node3D:
	var h := BossSkin.fit(RIGS.get(kind, RIG), Vector3(1.6, HEIGHTS.get(kind, HEIGHT), 1.6))
	if h == null:
		return null
	var sk := h.find_child("Skeleton3D", true, false) as Skeleton3D
	var ap := AnimationPlayer.new()
	ap.name = "AnimationPlayer"
	sk.get_parent().add_child(ap)
	ap.root_node = NodePath("..")
	ap.add_animation_library("", _library(aliases, sk, kind))
	return h


static func _library(aliases: Dictionary, sk: Skeleton3D, kind: String) -> AnimationLibrary:
	var hips_y := sk.get_bone_rest(0).origin.y
	var key := kind + str(aliases.keys()) + str(snappedf(hips_y, 0.0001))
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
			_retarget(a, sk)
			for t in a.get_track_count():
				if a.track_get_type(t) == Animation.TYPE_POSITION_3D:
					for i in a.track_get_key_count(t):
						a.track_set_key_value(t, i, a.track_get_key_value(t, i) * k)
			conv[name] = a
		lib.add_animation(alias, conv[name])
	_lib_cache[key] = lib
	return lib


## Animasyonlar eski iskeletin dinlenme duruşuna göre kaydedildi (BipSrcRest). Kemiklerin dinlenme açıları
## modelden modele çok farklı (ör. ön kol 6° / 119°), dönüşler olduğu gibi kopyalanınca bacaklar ve kollar
## yanlış yöne döner. Burada her kemiğin dinlenmesine göre dünya uzayındaki dönüşü (fark) hesaplanıp
## hedef iskeletin dinlenmesine uygulanır: G_hedef = (G_kaynak · Dinlenme_kaynak⁻¹) · Dinlenme_hedef.
static func _retarget(a: Animation, sk: Skeleton3D) -> void:
	var src: Dictionary = BipSrcRest.BONES
	# Kaynak ve hedef dinlenme dönüşleri (iskelet uzayında)
	var rs := {}
	for n in src:
		rs[n] = _src_global(n, src, rs)
	var rt := {}
	var tparent := {}
	for i in sk.get_bone_count():
		var n := sk.get_bone_name(i)
		var p := sk.get_bone_parent(i)
		tparent[n] = sk.get_bone_name(p) if p >= 0 else ""
		var lq := sk.get_bone_rest(i).basis.orthonormalized().get_rotation_quaternion()
		rt[n] = (rt[tparent[n]] * lq) if p >= 0 else lq
	# Dinlenme pozları farklı (eski iskelette kollar aşağıda, Tripo'da yana açık): hedefin dinlenmesini
	# her kemiğin yönü kaynağınkiyle aynı olacak şekilde döndür (Mixamo: kemiğin +Y ekseni çocuğa bakar).
	for i in sk.get_bone_count():
		var n := sk.get_bone_name(i)
		var kids := sk.get_bone_children(i)
		# Yalnızca kol ve bacak zincirleri (kalça/omurganın ilk çocuğu yan kemik olabilir)
		var limb := false
		for part in ["Shoulder", "Arm", "UpLeg", "Leg"]:
			if n.ends_with(part):
				limb = true
		if not limb or not rs.has(n) or kids.size() != 1:
			continue
		var dir_t := (sk.get_bone_global_rest(kids[0]).origin - sk.get_bone_global_rest(i).origin)
		if dir_t.length() < 1e-6:
			continue
		var dir_s := (rs[n] as Quaternion) * Vector3.UP
		var fix := Quaternion(dir_t.normalized(), dir_s.normalized())
		rt[n] = fix * (rt[n] as Quaternion)
	var tracks := {}
	for t in a.get_track_count():
		if a.track_get_type(t) == Animation.TYPE_ROTATION_3D:
			tracks[String(a.track_get_path(t).get_concatenated_subnames())] = t
	var out := {}
	for n in tracks:
		if not rt.has(n) or not rs.has(n):
			continue
		var t: int = tracks[n]
		var vals: Array[Quaternion] = []
		for i in a.track_get_key_count(t):
			var time := a.track_get_key_time(t, i)
			var memo := {}
			var g := _gt(n, time, a, tracks, src, rs, rt, memo)
			var pn: String = tparent[n]
			var gp := _gt(pn, time, a, tracks, src, rs, rt, memo) if pn != "" else Quaternion.IDENTITY
			vals.append((gp.inverse() * g).normalized())
		out[t] = vals
	for t in out:
		var vals: Array[Quaternion] = out[t]
		for i in vals.size():
			a.track_set_key_value(t, i, vals[i])


static func _src_global(n: String, src: Dictionary, cache: Dictionary) -> Quaternion:
	if cache.has(n):
		return cache[n]
	var p: String = src[n][0]
	var q: Quaternion = src[n][1]
	return (_src_global(p, src, cache) * q) if p != "" else q


## Kaynak iskelette kemiğin t anındaki dünya (iskelet uzayı) dönüşü
static func _gs(n: String, time: float, a: Animation, tracks: Dictionary, src: Dictionary, memo: Dictionary) -> Quaternion:
	var k := "s" + n
	if memo.has(k):
		return memo[k]
	var l: Quaternion = a.rotation_track_interpolate(tracks[n], time) if tracks.has(n) else src[n][1]
	var p: String = src[n][0]
	var g := (_gs(p, time, a, tracks, src, memo) * l) if p != "" else l
	memo[k] = g
	return g


## Hedef iskelette kemiğin t anındaki dünya dönüşü: kaynaktaki farkı hedefin dinlenmesine uygula
static func _gt(n: String, time: float, a: Animation, tracks: Dictionary, src: Dictionary, rs: Dictionary, rt: Dictionary, memo: Dictionary) -> Quaternion:
	if not src.has(n):
		return rt[n]
	return _gs(n, time, a, tracks, src, memo) * (rs[n] as Quaternion).inverse() * (rt[n] as Quaternion)


## Ara sahneler için Bip: oyuncunun seçtiği kostümün modeli (Bip ya da Yedek Bip),
## eski Quaternius animasyon adlarıyla ("RobotArmature|Robot_Walking" ...) oynatılabilir.
## Model dosyası yoksa Quaternius robotu (bu adlar onun kendi animasyonları).
static func story_bip() -> Node3D:
	var vis: Script = load("res://scripts/player/bip_visuals.gd")
	var aliases: Dictionary = vis.ALIASES
	var sk := GameState.skin_info(Settings.skin)
	var kind := kind_of(Settings.skin)
	var m: Node3D = make(aliases, kind) if kind != "" else null
	if m == null:
		var q: Node3D = load("res://assets/models/quaternius/robot/Robot.fbx").instantiate()
		q.scale = Vector3.ONE * 0.2
		return q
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
