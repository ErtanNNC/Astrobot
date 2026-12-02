# Tam oyun (Bölüm 1 ücretsiz)

Telefonda oyun ücretsiz indirilir. Bölüm 1 (öğretici, dört alan ve Hurdacı Vinç) ücretsizdir; Bölüm 2–5 tek seferlik bir satın almayla açılır. Reklam ve abonelik yoktur. PC'de (Steam) oyun ücretli satılacağı için orada kilit yoktur.

## Kurallar
1. Hak cihaza bağlıdır, kayıt yuvasına değil (`Settings.full_game`). "Tüm ilerlemeyi sil" hakkı silmez.
2. Kilitli bir bölüme giden her yol Atölye'deki satın alma ekranına çıkar. Yollar şunlardır:
   - sonuç ekranındaki "Bölüm 2" düğmesi
   - "Devam"
   - alan seçimi
   - kayıt yuvaları

   Ortak kapı `Scenes.go` (`FullGame.is_scene_locked`); ayrıca `area.gd` `_ready` kilitli bir alan doğrudan yüklenirse Atölye'ye döner (kaçan bir yol ya da iade).
3. Satın alma ekranı baskısızdır: zamanlayıcı yok, oyunun ortasında çıkmaz, her zaman "Sonra" ile kapanır. Hata ve iptal her zaman bir mesajla biter, oyuncu takılmaz.
4. Fiyat mağazadan gelir (`FullGame.price_text`), koda yazılmaz.
5. Test sürümü (dev etiketi) kilitsizdir; Ayarlar → "Kilitliymiş gibi göster (test)" ile satın alma ekranı denenir, "Tam oyunu aç" satın almayı taklit eder.

## Sayılar
| Ad | Değer | Not |
|---|---|---|
| Ücretsiz bölüm | 1 | `FullGame.FREE_CHAPTERS` |
| Ürün kimliği | `tam_oyun` | Google Play'de tüketilmeyen (non-consumable) ürün |
| Fiyat | Play Console'da bölgeye göre | ABD için ~4,99 $ önerildi |

## Durum
- A (2026-12-02): kilit, satın alma ekranı, Atölye menüsünde "Tam Oyun", alan seçiminde kilit simgesi, `paywall_test`.
- B (sırada): Google Play Billing eklentisi (Gradle derlemesi, AAB). Satın alma onaylanmalı (acknowledge; 3 gün içinde onaylanmayan satın alma iade edilir), her açılışta satın almalar sorgulanmalı (geri yükleme ve iade).
- Play Console'da yapılacaklar (geliştirici): uygulama, `tam_oyun` ürünü ve bölge fiyatları, lisans test kullanıcıları, kapalı test kanalı.
