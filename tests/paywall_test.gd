extends Node
## Tam oyun kilidi: Bölüm 1 ücretsiz, Bölüm 2–5 satın almayla açılır. Kilitliyken her giriş yolu Atölye'deki
## satın alma ekranına çıkar; açıkken hiçbir şey engellenmez. Bkz. docs/features/tam-oyun/design.md
var fails := 0

func check(name: String, ok: bool, info := "") -> void:
	print(("GEÇTİ  " if ok else "KALDI  ") + name + "  " + info)
	if not ok:
		fails += 1

func wait(sec: float) -> void:
	await get_tree().create_timer(sec).timeout

func cur() -> Node:
	return get_tree().current_scene

func _ready() -> void:
	await get_tree().process_frame
	Settings.language = "tr"; Settings.apply_language()
	# Sahne geçişleri "geçerli sahneyi" siler: test düğümü geçerli sahne olmasın
	var dummy := Node.new()
	get_tree().root.add_child(dummy)
	get_tree().current_scene = dummy

	# 1) Kurallar
	FullGame.force_locked = true
	check("Bölüm 1 açık", not FullGame.is_area_locked("ch1_yay") and not FullGame.is_area_locked("ch1_patron"))
	check("Bölüm 2–5 kilitli", FullGame.is_area_locked("ch2_rihtim") and FullGame.is_area_locked("ch4_kale") and FullGame.is_area_locked("ch5_volkan"))
	check("sahne yolu: bölüm 3 kilitli, bölüm 1 değil",
		FullGame.is_scene_locked("res://scenes/chapter3/c1_buz_magarasi.tscn") and not FullGame.is_scene_locked("res://scenes/chapter1/a1_yay_bahcesi.tscn"))
	check("Atölye ve hikâye sahneleri kilitsiz", not FullGame.is_scene_locked("res://scenes/ui/hub.tscn") and not FullGame.is_scene_locked("res://scenes/story/opening.tscn"))

	# 2) Kilitli alana sahne geçişi (sonuç ekranındaki "Bölüm 2" düğmesi, Devam vb.) Atölye'ye + satın alma ekranına çıkar
	GameState.delete_slot(1)
	GameState.start_slot(1, true)
	GameState.data["area"] = "ch2_rihtim"
	GameState.save(true)
	Scenes.go("res://scenes/chapter2/b1_rihtim.tscn")
	await wait(2.5)
	check("kilitli alana geçiş Atölye'ye döndü", cur() != null and cur().scene_file_path == "res://scenes/ui/hub.tscn", cur().scene_file_path if cur() else "yok")
	var hub := cur()
	check("satın alma ekranı açık", hub != null and hub.get("_overlay") != null and hub._overlay.find_child("*Macera*", true, false) == null \
		and _has_text(hub._overlay, "Macera devam ediyor!"))

	# 3) Atölye içindeki yollar: alan seçimi ve kayıt yuvasında Devam
	hub._close_overlay()
	hub._start_area(1, GameState.area_info("ch3_gol"))
	await wait(0.6)
	check("alan seçimi: kilitli alan satın alma ekranını açtı", cur() == hub and hub._overlay != null and _has_text(hub._overlay, "Macera devam ediyor!"))
	hub._close_overlay()
	hub._start_game(1, false)
	await wait(0.6)
	check("Devam (Bölüm 2 kaydı): satın alma ekranı", cur() == hub and hub._overlay != null and _has_text(hub._overlay, "Macera devam ediyor!"))
	hub._close_overlay()
	hub._start_area(1, GameState.area_info("ch1_yay"))
	await wait(2.5)
	check("ücretsiz alan açılıyor", cur() != null and cur().get("area_id") == "ch1_yay", str(cur().get("area_id")) if cur() else "yok")

	# 4) Kilitli alan doğrudan yüklense bile (kaçan bir yol / iade) Atölye'ye döner
	var lvl = load("res://scenes/chapter2/b2_fener.tscn").instantiate()
	get_tree().root.add_child(lvl)
	get_tree().current_scene = lvl
	await wait(2.5)
	check("doğrudan yüklenen kilitli alan Atölye'ye döndü", cur() != null and cur().scene_file_path == "res://scenes/ui/hub.tscn", cur().scene_file_path if cur() else "yok")

	# 5) Açıkken hiçbir şey engellenmez
	FullGame.force_locked = false
	check("açıkken Bölüm 4 kilitsiz", FullGame.is_unlocked() and not FullGame.is_area_locked("ch4_kale"))
	Scenes.go("res://scenes/chapter2/b1_rihtim.tscn")
	await wait(2.5)
	check("açıkken Bölüm 2 alanı yüklendi", cur() != null and cur().get("area_id") == "ch2_rihtim", str(cur().get("area_id")) if cur() else "yok")

	GameState.delete_slot(1)
	print("SONUÇ: %s" % ("TÜM TESTLER GEÇTİ" if fails == 0 else "%d test kaldı" % fails))
	get_tree().quit(1 if fails else 0)


func _has_text(root: Node, text: String) -> bool:
	for l in root.find_children("*", "Label", true, false):
		if (l as Label).text == text:
			return true
	return false
