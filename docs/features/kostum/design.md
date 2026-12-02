# Kostümler (Bip'in renkleri)

Oyuncunun topladığı pillerle açılan renk kostümleri. Toplamanın bir ödülü olsun, oyuncu Bip'i kendine benzetebilsin diye (Astro Bot'taki kostüm odası gibi). Atölye'deki **Kostüm Dolabı**'ndan (kuzey duvarı, pencerenin sağı) ya da hızlı menüdeki "Kostümler" düğmesinden seçilir.

**Görünüş (2026-11-21):** Kostüm Dolabı ve Koleksiyon ekranında her kostüm minik, yavaşça dönen bir 3B Bip olarak kartta durur (`scripts/ui/skin_cards.gd`, her kart kendi küçük SubViewport'unda). Seçili kart yeşil, üstündeki Bip el sallar; kilitli kostümler karanlık siluet ve gereken pil/vida sayısıyla görünür. Karta dokunmak kostümü seçer, Atölye'deki Bip anında değişir.

## Rules
1. Kostüm yalnızca görünüştür; oynanışı değiştirmez.
2. Kostüm oyuncunundur, kayıt yuvasının değil: Ayarlar dosyasında tutulur (`Settings.skin`).
3. Kilit, kayıt yuvalarındaki en iyi ilerlemeye bakar (en çok pil ya da Altın Vida).
4. Taşınan yetenek kostümün üstüne hafif renk verir (kopyalama kural 4 korunur).
5. Gri metal parçalar ve gözler kostümden etkilenmez; yalnızca boyalı gövde renk değiştirir.

## Numbers
| Kostüm | Ton kaydırma | Kilit | Not |
|---|---|---|---|
| Klasik Sarı | 0 | açık | |
| Gökyüzü | +0,45 | 60 pil | |
| Nane | +0,22 | 150 pil | |
| Pamuk Şeker | +0,78 | 250 pil | |
| Lav | −0,11 | 400 pil | |
| Gece | +0,6 (soluk, koyu) | 600 pil | |
| Altın | −0,02 (parlak, hafif ışıltı) | 10 Altın Vida | |

## Uygulama
- Liste: `GameState.SKINS`; kilit: `GameState.skin_unlocked()`.
- Gölgelendirici: `assets/shaders/bip_skin.gdshader` (HSV ton kaydırma, yalnızca doygun piksellerde); `bip_visuals.gd` `apply_skin()`, `Settings.changed` ile anında güncellenir.
- Dolap: `menu_object.gd` kind `wardrobe` (KayKit dolap + boya kutuları), `hub.gd` `_open_wardrobe()`.

## History
- 2026-11-21: ilk sürüm, 7 kostüm.

## Şapkalar (2026-11-22)
Renk kostümlerinden ayrı, başa takılan parçalar. **Yıldızla** açılır (herhangi bir kayıt yuvasındaki en çok toplam yıldız), Kostüm Dolabı'ndaki "Şapka" satırından seçilir. Basit şekillerden kurulur (`scripts/player/hat_models.gd`), başın tepesindeki kemiğe bağlıdır, kafayla birlikte sallanır.

| Şapka | Gereken yıldız | Not |
|---|---|---|
| Şapka yok | 0 | |
| Parti Şapkası | 5 | |
| Pervaneli Şapka | 12 | pervanesi koşu hızıyla döner |
| Silindir Şapka | 20 | |
| Taç | 35 | |

Kod: `GameState.HATS`, `hat_unlocked`, `best_stars`; `Settings.hat`; `bip_visuals.apply_hat`. Kostüm kartlarındaki minik Bip'lerde şapka görünmez (açık konu).

## Yedek Bip (2026-12-01)
- Ayrı modelli kostüm: Tripo Studio ile üretilip iskeletlenen sarı robot (`assets/models/tripo/rigged/bip_alt_rig_lite.glb`, ~8,5 bin üçgen). `GameState.SKINS` içinde `"model": "bip_alt"`; **15 Altın Vida** ile açılır.
- Kemik adları Bip'inkilerle aynı (Mixamo düzeni), Bip'in bütün animasyonları (`bip_anims.res`) doğrudan oynar; yalnızca kalça konumu modelin ölçeğine çevrilir (`scripts/player/bip_alt.gd`).
- Kostüm seçilince Bip'in modeli oyun içinde değişir (`bip_visuals.gd` `_rebuild_model`): anten ucu, şapka, yetenek rengi ve renk ayarları yeni modele taşınır. Kostüm Dolabı kartında da bu model görünür.
- Ara sahnelerdeki Bip (açılış, kapanış) seçili kostümün modelini kullanır (`BipAlt.story_bip`).

## Kendi Bip'imiz (2026-12-02)
- Oyunun asıl Bip'i artık Tripo Studio ile üretilen özgün model: sarı kapsül kafa, koyu cam yüzde iki camgöbeği göz, tek anten, beyaz göğüs, turuncu botlar (`assets/models/tripo/rigged/bip_hero_rig_lite.glb`, ~13 bin üçgen, 1,2 m). Renk kostümleri bu modelin üstüne boyanır.
- Model seçimi `BipAlt.kind_of(kostüm)`: kostümde `"model"` yoksa `"bip_hero"`; dosya yoksa sahnedeki Quaternius robotu kalır. Eski Pixabay Bip ve Paslı Kaptan'ın Pixabay modeli 2026-12-02'de silindi. Yedek Bip (`bip_alt`) ayrı kostüm olarak kalır.
- Tripo iskeletinde kafa ucu kemiği kafanın ortasında kalır: kafanın tepesi ve modelin en yüksek noktası (anten topu) dinlenme pozunda ölçülür (`AbilityGear._measure_head`). Kopyalama ışığı anten topuna oturur.

## Yetenek gövdede (2026-12-02)
Kafa üstündeki küçük simge yerine yetenek Bip'in gövdesinde görünür (`scripts/player/ability_gear.gd`); Mıknatıs ve Buz'da simge kalır.

| Yetenek | Görünüş |
|---|---|
| Yay | İki ayağın altında yeşil yay; Bip yay boyu kadar yükselir. Şarjda sıkışır, yükselirken uzar. |
| Pervane | Kafanın tepesinden çubuklu, üç kanatlı pervane çıkar; yükselirken/atılırken hızla döner. |
| Kaya | Gövde, kol, bacak ve kafa (yüz hariç) kırık taşlarla kaplanır (`sources/rock_chip.glb`, ~300 üçgen × 23); Bip %18 büyür; alınca taş kırıntısı patlar. |
| Balon | Kafada küçük sönük balon; süzülürken şişip ipiyle yukarı çıkar, sallanır. |

Parçalar kemiklerin dünya konumunu her karede izler (iki modelde de aynı çalışır). Pervane/Balon varken şapka gizlenir.

## Animasyon aktarımı (2026-12-02)
- Bip'in animasyonları (`assets/models/bip/bip_anims.res`, Mixamo) eski iskeletin dinlenme duruşuna göre kaydedildi. Tripo iskeletlerinin kemik dinlenme açıları çok farklı (ör. sağ ön kol 6° / 119°, uyluk 180° / 158–201°); dönüşleri olduğu gibi kopyalamak bacakları çaprazlıyor, gövdeyi döndürüyordu.
- `BipAlt._retarget`: her kemik için dünya uzayındaki fark `G_kaynak · Dinlenme_kaynak⁻¹` hedefin dinlenmesine uygulanır. Kol ve bacak zincirlerinde hedefin dinlenmesi önce kaynağın kemik yönüne çevrilir (eski iskelette kollar aşağıda, Tripo'da yana açık). Eski iskeletin dinlenme dönüşleri: `scripts/player/bip_src_rest.gd` (yalnızca sayılar).
- Kostüm kartında Bip -0,3 rad döndürülür: bekleme animasyonunda üst gövde hafifçe sola bükülür.
