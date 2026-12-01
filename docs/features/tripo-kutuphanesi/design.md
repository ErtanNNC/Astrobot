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

## Yeni parti (2026-12-02, indirildi, henüz oyuna takılmadı)
Önizleme: [kutuphane2.jpg](kutuphane2.jpg) (`tools/render/glb_grid.tscn` ile çizildi). 44 model + 4 iskelet, ~1180 kredi.
Hepsi `export_presets.cfg` `exclude_filter` içinde; oyuna takarken ilgili deseni filtreden çıkar.

| Klasör | Modeller | Takılacağı yer |
|---|---|---|
| `enemies/` | `vidabocek_ch5`, `zipzip_ch5`, `atici_ch5`, `dikenli_ch5`; `dikenli_ch2`, `dikenli_ch4`, `atici_ch3` | `enemy.gd` `TRIPO` tablosuna `chapter5` ve eksik bölüm satırları |
| `rigged/` | `hurdaci_ch2..5_rig` + `_lite` (Mixamo, T-poz) | `enemy.gd` hurdaci: bölüme göre dosya; `hurdaci_run/idle` animasyonları aynı kemik adlarıyla oynar (gerekirse kalça yüksekliği ölçeği, bkz. `BipAlt`) |
| `sources/`, `platforms/`, `items/` | `src_magnet_v2`, `platform_metal_v2`, `golden_screw_v2` | eski kusurlu modellerin yerine (`TRIPO_SOURCES` mıknatıs, `platforms.gd`, `golden_screw.gd`) |
| `platforms/` | `platform_raft` (B2), `platform_ice` (B3), `platform_toy` (B5) | `platforms.gd` `_tripo_skin` bölüme göre |
| `tiles/` | `tile_grass` (B1), `tile_dock` (B2), `tile_snow` (B3), `tile_sky` (B4), `tile_toy`, `tile_volcano` (B5) | 2x2x1 KayKit platform karolarının yerine (`stretch` ile kutuya sığdır) |
| `items/` | `goal_gate` (bitiş kemeri), `heart_battery` (can) | alan sonu, can toplama |
| `decor/` | B1 `toolbox`, `grass_tuft`, `flower_patch`; B2 `buoy`, `palm_tree`, `coral_rocks`; B3 `snowy_pine`, `frozen_rocks`, `ice_lantern`; B4 `sky_windmill`, `balloon_bunch`, `cloud_bush`; B5 `lollipop_tree`, `toy_soldier`, `toy_train`, `spinning_top` | `lvl.py` `TRIPO_DRESS` bölüme göre; çimen/çiçek Kenney `grass`/`flowers` yerine |
| `hub/`, `world/` | `workbench`, `map_table`; `floating_island` | Atölye eşyaları; uzak manzara (`L.landmarks`) |

`toy_train` uzun ray parçası yüzünden kutuda küçük kalıyor; yerleştirirken büyük boyut ver.
