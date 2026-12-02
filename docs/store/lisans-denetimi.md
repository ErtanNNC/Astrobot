# Lisans denetimi (2026-11-21, güncelleme 2026-12-02)

Amaç: mağazaya çıkmadan önce oyundaki her asset'in ticari kullanıma uygun olduğunu doğrulamak. Liste `CREDITS.md` ile aynı sırada.

## Sonuç
Engel yok. Hiçbir asset CC-BY-NC, CC-BY-ND ya da lisanssız değil. İsim vermek zorunlu olan tek şey yazı tipi (OFL: lisans metni oyunla birlikte dağıtılmalı; `assets/fonts/nunito/OFL.txt` pakette).

| Grup | Lisans | Nasıl doğrulandı | Durum |
|---|---|---|---|
| OpenGameArt müzikleri (9 parça) | CC0 | 2026-11-21'de her sayfa yeniden açıldı; hepsinde yalnızca "CC0" yazıyor | uygun |
| OpenGameArt ortam ve adım sesleri (7 kaynak) | CC0 | eklerken sayfadaki lisans okundu | uygun |
| OpenGameArt'taki Kenney ve Quaternius paketleri (Holiday Kit, Factory Kit, Game Icons, Pirate Pack) | CC0 | sayfalar yeniden açıldı; paketlerdeki lisans dosyaları klasörlerde | uygun |
| KayKit paketleri (itch.io) | CC0 | paketlerle gelen lisans dosyaları klasörlerde | uygun |
| Quaternius paketleri (quaternius.com) | CC0 | paket lisans dosyaları | uygun; ham model olarak yeniden satılamaz (satmıyoruz) |
| Kenney sesleri ve arayüzü | CC0 | lisans dosyaları `assets/audio/kenney/` içinde | uygun |
| Nunito yazı tipi | SIL OFL 1.1 | `OFL.txt` | uygun; Emeği Geçenler'de adı var |
| ~~Bip modeli ve Paslı Kaptan modeli (Pixabay)~~ | Pixabay Content License | 2026-12-02: ikisi de oyundan ve repodan çıkarıldı (yerlerine Tripo modelleri) | **artık yok** |
| Tripo Studio modelleri (Bip, düşmanlar, patronlar, eşyalar, dünya; ~60 model) | Tripo Studio kullanım koşulları; ücretli planda üretilen modellerin ticari kullanımı kullanıcıya ait | koşullar özetlendi; **geliştirici planını ve faturasını kontrol etmeli** (aşağıda) | uygun, beyan gerekir |
| Bip'in animasyonları (Mixamo) | Adobe Mixamo koşulları | SSS: oyunlarda ticari kullanım serbest, telifsiz; tek başına dağıtılamaz (`assets/models/bip/bip_anims.res`, repo özel kalmalı) | uygun |
| Godot Engine | MIT | | uygun; lisans metni oyunda gösterilmeli (aşağıda) |

## Dikkat edilecekler
1. **Pixabay modelleri (çözüldü, 2026-12-02):** Bip artık kendi modelimiz (Tripo, `assets/models/tripo/rigged/bip_hero_rig_lite.glb`), Paslı Kaptan da Tripo modeli. Pixabay dosyaları (`assets/models/pixabay/`) silindi. **Dikkat:** dosyalar git geçmişinde hâlâ duruyor ve repo şu an herkese açık; **repoyu özel yap** (geçmişi temizlemek istenirse ayrıca `git filter-repo` gerekir).
2. **Ana karakter (çözüldü):** Bip özgün; başka oyunda aynısı yok.
3. **Godot lisans metni:** MIT lisansı metnin ürünle birlikte verilmesini ister. Emeği Geçenler'de "Motor: Godot Engine" yazıyor; tam MIT metni ve üçüncü taraf bildirimleri Emeği Geçenler'in sonuna eklendi (`credits.gd`, `Engine.get_license_text()`). Motorun içindeki üçüncü taraf kitaplıkların bildirimleri Ayarlar → "Lisanslar" sayfasında (`pause_menu.gd`, 2026-11-22).
4. **Sonniss / Freesound / Incompetech:** kullanılmıyor.
5. **Yapay zekâ (değişti, 2026-12-02):** oyundaki 3B modellerin çoğu (Bip, düşmanlar, patronlar, eşyalar, süsler, dünya parçaları) **Tripo Studio ile yapay zekâyla üretildi**; kod bir yapay zekâ yardımcısıyla yazıldı. Ses ve müzik yapay zekâ değil (CC0). Mağazalarda beyan:
   - **Steam:** yayın formunda "AI Generated Content" bölümünde "Pre-Generated" işaretlenmeli ve kısa açıklama yazılmalı (örnek: "3D models for characters, enemies and props were generated with Tripo AI from our own text prompts and then edited, optimized and rigged by us. Music and sound are not AI-generated.").
   - **Google Play:** şu an ayrı bir AI beyan kutusu yok; içerik politikası (yanıltıcı/zararlı içerik yok) yeterli. Mağaza açıklamasına zorunlu değil.
   - Tripo koşulları: ücretli planda üretilenlerin ticari kullanımı kullanıcıya aittir; ücretsiz planda üretilenler farklı olabilir. **Geliştirici, üretimlerin ücretli plandayken yapıldığını faturadan doğrulamalı.** Her modelin görev kimliği `tools/tripo/library.tsv` ve `CREDITS.md`'de.
