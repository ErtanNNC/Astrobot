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

## Durum (2026-12-01)
Tüm önizlemeler tek sayfada: [kutuphane.jpg](kutuphane.jpg). Ayrıntılı liste: `tools/tripo/library.tsv`.

| Klasör | Modeller | Oyunda mı |
|---|---|---|
| `bosses/` | Vinç kabini + kulesi, Kardan Dev başı + gövdesi, Statik bulutu, Paslı Kaptan | ilk beşi oyunda; Kaptan bekliyor |
| `enemies/` | Vidaböcek (B1–B4 çeşitleri), Zıpzıp (B1–B4), Hurda Goblin, Atıcı (B1, B2 martı, B4 eşek arısı), Dikenli (B1, B3 buz kirpisi) | hayır |
| `characters/` | Pırıl, kayıp robot, Bip yedeği | hayır |
| `rigged/` | Hurda Goblin, kayıp robot, Bip yedeği, Paslı Kaptan (Mixamo düzeninde iskelet) + `anims/` 11 animasyon | hayır |
| `items/` | pil, altın vida, Çekirdek Pil, kontrol noktası, sandık, trambolin, ağır buton, kapı, metal blok, top | hayır |
| `sources/` | Yay, Balon, Mıknatıs, Kaya, Pervane, Buz | hayır |
| `world/` | Ana Jeneratör kulesi, Atölye, fener, paslı gemi, iskele, buz mağarası, bulut kalesi, oyuncak ev, gözlemevi, volkan | hayır |
| `decor/` | hurda yığını, variller, paratoner, buz kristali, ada ağacı, tabela, kardan adam, çapa, oyuncak bloklar, çiçekli çalı | hayır |
| `platforms/`, `hazards/`, `hub/` | metal/bulut/dişli platform; diken tuzağı; kostüm dolabı, televizyon, şarj yatağı | hayır |

**APK boyutu:** henüz kullanılmayan klasörler `export_presets.cfg` `exclude_filter` ile APK dışında. Bir klasördeki modeli oyunda kullanmaya başlayınca o klasörü filtreden çıkar.

**Bilinen kusurlar:** Mıknatıs kaynağı tek bacaklı bir kanca gibi çıktı; metal platform kova gibi duruyor; altın vidanın başında yarık yok. Gerekirse yeniden üretilebilir.
