extends Node
## Tam oyun hakkı (autoload: FullGame). Bölüm 1 ücretsiz; Bölüm 2–5 tek seferlik satın almayla açılır.
## Hak cihaza bağlıdır (kayıt yuvasına değil): Settings.full_game. Kurallar: docs/features/tam-oyun/design.md
##
## Kim kilitli görür?
## - Telefonun mağaza sürümü: satın alınana kadar.
## - PC: hiç (Steam'de oyun ücretli satılır).
## - Test sürümü (dev etiketi / editör): hiç; Ayarlar'daki "Kilitliymiş gibi göster (test)" açıksa kilitli.
## Satın alma arka ucu: Google Play Billing eklentisi (B adımı). Yoksa satın alma "şu an kullanılamıyor" der.

signal changed(unlocked: bool)
signal message(text: String)     ## satın alma sonucu / hata: ekranda gösterilir

const PRODUCT_ID := "tam_oyun"
const FREE_CHAPTERS := 1          ## bu bölüme kadar (dahil) ücretsiz

var force_locked := false         ## testler için: platformdan bağımsız kilitli davran
var price_text := ""              ## mağazadan gelen fiyat ("" = bilinmiyor; düğme fiyatsız yazar)
var busy := false                 ## satın alma sürüyor


func is_unlocked() -> bool:
	if force_locked:
		return false
	if Settings.dev_mode():
		return not Settings.dev_locked
	if not (OS.has_feature("android") or OS.has_feature("ios")):
		return true
	return Settings.full_game


func is_chapter_locked(ch: int) -> bool:
	return ch > FREE_CHAPTERS and not is_unlocked()


func is_area_locked(area_id: String) -> bool:
	return is_chapter_locked(GameState.chapter_of(area_id))


## Sahne yolu kilitli bir bölümün alanı mı (res://scenes/chapterN/...).
func is_scene_locked(path: String) -> bool:
	var i := path.find("/scenes/chapter")
	if i < 0:
		return false
	return is_chapter_locked(int(path.substr(i + 15, 1)))


func buy() -> void:
	if busy or is_unlocked():
		return
	if Settings.dev_mode():
		_grant()          # test sürümü: satın almayı taklit et
		message.emit(tr("Test: tam oyun açıldı"))
		return
	message.emit(tr("Satın alma şu an kullanılamıyor. Oyunu Google Play'den indirdiğinden emin ol."))


func restore() -> void:
	if is_unlocked():
		message.emit(tr("Tam oyun zaten açık"))
		return
	message.emit(tr("Geri yüklenecek satın alma bulunamadı"))


func _grant() -> void:
	busy = false
	if Settings.dev_mode():
		Settings.dev_locked = false
	Settings.full_game = true
	Settings.save_settings()
	changed.emit(true)
