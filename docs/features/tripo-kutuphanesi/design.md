# Tripo kütüphanesi

Tripo Studio ile üretilen bütün modellerin planı ve durumu. Modeller hem geliştiricinin
Tripo hesabındaki kütüphanede (görev kimliğiyle bulunur) hem de `assets/models/tripo/<klasör>/`
altında durur. Kayıt: `tools/tripo/library.tsv` (anahtar, klasör, görev kimliği, not).

## Kurallar
- Hepsi aynı stil: tombul, oyuncak gibi, el boyaması görünümlü, canlı renkler ("Nintendo platformer").
- HD v3.1, 2K doku; telefon için yüz sınırı karakterlerde 12–20 bin, yapılarda 20–30 bin.
- Tripo GLB'leri `tools/tripo/fetch.sh` ile açılır (meshopt), dokular 1024 px'e küçültülür.
- Tripo modellerinin yüzü +X'e bakar; oyunda `BossSkin.fit(... FACE_PZ)` ya da elle -90° döndür.
- İskeletlenecek karakterler T-pozda üretilir (Hurda Goblin, kayıp robot, Bip yedeği, Paslı Kaptan).
- Model yalnızca görünüştür; çarpışma her zaman koddan ya da basit şekillerden.

## Durum (2026-12-01, oyuna takıldı)
Tüm önizlemeler tek sayfada: [kutuphane.jpg](kutuphane.jpg). Ayrıntılı liste: `tools/tripo/library.tsv`.

| Klasör | Modeller | Oyunda nerede |
|---|---|---|
| `bosses/` | Vinç kabini + kulesi, Kardan Dev başı + gövdesi, Statik bulutu | patronlar (`BossSkin.fit`) |
| `rigged/` | Paslı Kaptan iskeleti + bekleme/vurulma | Paslı Kaptan patronu (`captain_boss.gd`) |
| `rigged/` | Hurda Goblin `_lite` (sadeleştirilmiş, ~5 bin üçgen) + koşu/bekleme | Hurda Goblin düşmanı |
| `rigged/` | kayıp robot `_lite` (~4,4 bin üçgen) + el sallama/sevinç/bekleme | kayıp robotlar ve Atölye'de dans edenler (`lost_robot.gd` `make_robot`) |
| `enemies/` | Vidaböcek, Zıpzıp, Atıcı, Dikenli ve bölüm çeşitleri | `enemy.gd` `TRIPO` tablosu (bölüme göre); animasyonsuz olanlar koddan sallanır/esner (`_animate_bob`) |
| `items/` | pil (sadeleştirilmiş), altın vida, Çekirdek Pil, kontrol noktası, sandık, trambolin, ağır buton, kapı, metal blok, top | ilgili `scripts/entities/*.gd`, top `scripts/setpiece/cannon.gd`. Metal blok yalnızca küpe yakın bloklarda (uzun duvarlarda eski görünüş) |
| `sources/` | Yay, Balon, Kaya, Pervane, Buz | `AbilityModels.make_source` (`TRIPO_SOURCES`) |
| `characters/` | Pırıl | `scripts/npc/piril.gd` |
| `hub/` | televizyon, kostüm dolabı, şarj yatağı (kayıt kapsülü) | `scripts/ui/menu_object.gd` `_build_tripo` |
| `hazards/`, `platforms/` | diken tuzağı; dişli platform, bulut platform (B4) | `hazard.gd`; `platforms.gd` (kareye yakın hareketli platformlar) |
| `world/`, `decor/` | Jeneratör kulesi, Atölye, fener, paslı gemi, iskele, buz mağarası, bulut kalesi, oyuncak ev, gözlemevi, volkan; çapa, hurda yığını, ada ağacı, buz kristali, kardan adam, paratoner, oyuncak bloklar | uzak manzara: seviye betiklerinde `L.landmarks([...])` (oyun alanının iki yanına, çarpışmasız). Çapa ayrıca Kaptan'ın dönen kolunda |

| `rigged/` | Bip yedeği `_lite` (~8,5 bin üçgen) | "Yedek Bip" kostümü (`scripts/player/bip_alt.gd`), Bip'in animasyonlarıyla |
| `decor/` | çiçekli çalı, variller, tabela | alan kenarı süsleri (`lvl.py` `TRIPO_DRESS`: çimende çalı, limanda/fabrikada variller) ve alan başında yön tabelası (`L.start`) |
| `world/`, `decor/` | fener, bulut kalesi, oyuncak bloklar, kardan adam, çiçekli çalı | Atölye robot ödülleri (`hub.gd` `ROBOT_REWARDS`) |
| `bosses/` | Statik bulutu | ayrıca açılış/kapanış ve uzak fırtına (`prop.gd` "storm") |

**Kullanılmayanlar** (APK dışında, `export_presets.cfg` `exclude_filter`): kayıp robot ve Bip yedeği düz modelleri, tam çözünürlüklü Bip yedeği iskeleti, tam çözünürlüklü Hurda Goblin/kayıp robot iskeletleri, düz Kaptan modeli, Kaptan yürüme animasyonu, Bip yedeği animasyonları (Bip'inkiler kullanılıyor), metal platform, Mıknatıs kaynağı. Bir dosyayı kullanmaya başlarsan filtreden çıkar.

**Telefon için:** çok sayıda görünen nesnelerin (pil, robot, goblin) ağı `gltf-transform weld` + `simplify` ile sadeleştirildi; pil gölge atmaz ve 60 m'den uzakta çizilmez (`BossSkin.cheap`). Görünüş kontrolü: `godot --path . tools/render/entity_shots.tscn` (pencereli) → `user://entity_shots/*.png`.

**Bilinen kusurlar:** Mıknatıs kaynağı tek bacaklı bir kanca gibi çıktı; metal platform kova gibi duruyor; altın vidanın başında yarık yok. Gerekirse yeniden üretilebilir.

## Yeni parti (2026-12-02, oyunda)
Önizleme: [kutuphane2.jpg](kutuphane2.jpg) (`tools/render/glb_grid.tscn` ile çizildi). 44 model + 4 iskelet, ~1180 kredi.

| Klasör | Modeller | Oyunda nerede |
|---|---|---|
| `enemies/` | `*_ch5` (dört düşman), `dikenli_ch2`, `dikenli_ch4`, `atici_ch3` | `enemy.gd` `TRIPO` tablosu (her bölümün kendi çeşidi) |
| `rigged/` | `hurdaci_ch2..5_rig_lite` (~4,2 bin üçgen) | `enemy.gd` `HURDACI_RIG`; Hurda Goblin animasyonları ortak; kalça izi hedef/kaynak iskeletin kalça dinlenme yüksekliği oranıyla ölçeklenir (`BossSkin._fit_hips`, kendi iskeletinde oran 1) |
| `sources/`, `items/` | `src_magnet_v2`, `golden_screw_v2` | Mıknatıs kaynağı (`TRIPO_SOURCES`), altın vida |
| `platforms/` | `platform_metal_v2`, `platform_raft`, `platform_ice`, `platform_toy` | `platforms.gd` `_tripo_skin`: metal (Mıknatıs) olanlar metal platform, diğerleri bölüme göre (`CHAPTER_PLATFORM`) |
| `tiles/` | `tile_dock` (B2), `tile_sky` (B4), `tile_volcano` (Volkan Adası); ~500–1000 üçgene sadeleştirildi | `lvl.py` `_tripo_tile`: KayKit 2 m karoların yerine. B1 ve B5'in renkli KayKit karoları kaldı |
| `decor/` | `grass_tuft`, `flower_patch` (~600 üçgen) | `lvl.py` `TRIPO_PLANTS`: Kenney çimen/çiçeklerin yerine (her bölümde); gölge atmaz (`kit_batch.gd` `GROUND_COVER`) |
| `decor/` | liman, kar, gök ve oyuncak süsleri | `lvl.py` `TRIPO_DRESS` (temaya göre, her tema kendi bölümünde) |
| `items/` | `goal_gate`, `heart_battery` | alan çıkışı (`area_exit.gd`); kalp: Bip'in canı eksikken kırılan sandıktan düşer, bir can verir (`heart_pickup.gd`) |
| `hub/`, `world/` | `workbench`, `map_table`; `floating_island` | Atölye (`hub.py`); uzak manzara (`L.landmarks`) |

**Kullanılmayanlar** (APK dışında): `tile_grass` ve `tile_toy` (oyunda KayKit karolarından kötü göründü), `tile_snow` (Bölüm 3'te renkli karo yok), düz goblin modelleri ve tam çözünürlüklü goblin iskeletleri, eski altın vida.
