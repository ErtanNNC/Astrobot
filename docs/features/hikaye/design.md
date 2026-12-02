# Hikaye

**Status:** implemented · **Updated:** 2026-11-18 · [GDD](../../GDD.md)

Hikaye sade, sıcak ve tamamen sözsüzdür: kısa sahneler, pandomim, müzik ve simgelerle anlatılır, bu yüzden her yaşta ve her dilde anlaşılır. Amaç oyuncuya "neden zıplıyorum?" sorusuna sevimli bir cevap vermek ve Bip'i sevdirmektir; oynanışı hiçbir zaman uzun süre durdurmaz.

## Dünya ve karakterler
- **Dişli Adası:** robotların yaşadığı, her şeyin yay, balon, mıknatıs ve dişlilerle çalıştığı neşeli bir ada. Adanın ortasındaki **Ana Jeneratör**, dört **Çekirdek Pil** ile bütün adaya enerji verir.
- **Bip:** atölyenin en küçük, en çok gözden kaçan tamir robotu. Anteni hep biraz eğri durur. Meraklı, cesur, biraz sakar.
- **Pırıl:** atölyenin ateş böceğine benzeyen minik lamba-drone'u. Bip'in rehberi; konuşmaz, ışığıyla yol gösterir ve gerektiğinde başının üstünde tuş simgeleri belirir (bkz. [Bölüm 1](../bolum-1/design.md) öğretici).
- **Statik:** fırtınadan doğan, mor kıvılcımlı yaramaz bir bulut. Kötü değil, aç: enerjiyi seviyor. Çekirdek Pilleri yutup adanın dört bir yanına saçtı ve dokunduğu eski makineleri huysuz hale getirdi.

## Karakterlerin görünüşü (asset karşılıkları)
Karakterler bulunabilen CC0 asset'lerle yapılır; tarif asset'e uyarlanır (D-010). Asset ayrıntıları ve lisanslar: `CREDITS.md`.

| Karakter | Asset | Uyarlama | Durum |
|---|---|---|---|
| **Bip** | Kendi modelimiz (Tripo Studio, 2026-12-02): sarı kapsül kafa, koyu cam yüzde iki camgöbeği göz, tek anten, beyaz göğüs, turuncu botlar; Tripo ile Mixamo düzeninde iskeletlendi + Mixamo animasyonları (Idle, Walking, Running, Jump, Hanging Idle, Waving, Victory Idle) | animasyonlar eski adlarla eşlenir (`bip_visuals.gd` `ALIASES`), kopyalama ışığı anten topunda yanar, taşınan yetenek gövdeyi hafifçe boyar ve gövdede görünür (`ability_gear.gd`: yay ayaklar, pervane, taş kabuk, balon). Eski Pixabay modeli silindi. |
| **Pırıl** | Tripo Studio (2026-12-01): ateş böceği lamba-drone (`assets/models/tripo/characters/piril.glb`); dosya yoksa Quaternius "Bee" | küçük sarı ışık taşır, uçarak süzülür | oyunda (`scripts/npc/piril.gd`) |
| **Statik** | patron dövüşünde Tripo Studio ile üretilmiş yüzlü mor fırtına bulutu (`assets/models/tripo/bosses/static_cloud.glb`, parlak mavi gözler, yıldırım tutamları); açılış, kapanış ve uzak manzarada da aynı model (`prop.gd` "storm", yüzü kameraya döner); kapanışta yüzü kalarak pembeye boyanır | etrafında kıvılcım parçacıkları, yavaşça süzülür; metal taç koddan; sakinleşince pembeye döner | oyunda |
| **Vidaböcek** (ilk düşman) | Tripo Studio (2026-12-01): matkap burunlu uğur böceği (B1), paslı yengeç (B2), buz örümceği (B3), fırtına yaratığı (B4) | animasyonsuz; yürürken koddan paytak sallanır (`enemy.gd` `_animate_bob`). Dosya yoksa Quaternius Crab/Spider/Rat | oyunda |
| **Zıpzıp** (zıplayan düşman) | Tripo Studio: yaylı tek gözlü top (B1), robot kurbağa (B2), kar tavşanı (B3), bulut ponponu (B4) | yerinde zıplar, Bip yaklaşınca ona doğru seker; zıplarken koddan esner | oyunda |
| **Hurda Goblin** (kovalayan düşman) | Tripo Studio: perçinli teneke goblin, Tripo ile iskeletlendi (Mixamo düzeni) + koşu/bekleme animasyonu (`rigged/hurdaci_rig_lite.glb`) | Bip'i görünce kovalar, uzaklaşınca evine döner | oyunda |
| **Atıcı** (mermi atan düşman) | Tripo Studio: tek gözlü uçan drone (B1, B3), robot martı (B2), robot eşek arısı (B4) | havada asılı durur, şişip mermi yollar (`docs/features/dusmanlar/design.md`) | oyunda |
| **Dikenli** (basılamayan düşman) | Tripo Studio: kırmızı dikenli metal kirpi (B1, B2, B4), buz kirpisi (B3) | dikenler modelde (Tripo yoksa koddan); yalnızca Vuruş ya da Kaya ile yenilir | oyunda |
| **Hurdacı Vinç** (patron) | Tripo Studio ile üretildi (2026-12-01): kızgın kırmızı gözlü turuncu kabin (`assets/models/tripo/bosses/crane_cabin.glb`) ve beton tabanlı kafes kule (`crane_tower.glb`) | kabin ve kule görünüşü modelden; dönen bom, kanca, Çekirdek Pil, 3 can ışığı ve bütün çarpışmalar koddan (`scripts/boss/crane_boss.gd`, modeller `BossSkin` ile takılır; dosya yoksa eski basit şekiller döner) | oyunda |
| **Paslı Kaptan** (Bölüm 2 patronu) | Tripo Studio (2026-12-01): fanusta balık kaptanlı, çapa tutan paslı robot; Tripo ile iskeletlendi + bekleme/vurulma animasyonu (`rigged/captain_rig.glb`); dosya yoksa Pixabay "Fish mecha robot" | vuruşta beyaz parlar ve sarsılır; tepesine Mıknatıs için metal şapka, önüne 3 can ışığı; dönen kolun ucunda Tripo çapası (`scripts/boss/captain_boss.gd`) | oyunda |
| **Kardan Dev** (Bölüm 3 patronu) | Tripo Studio ile üretildi (2026-12-01): buz taçlı, kaşlarını çatmış kar başı (`snow_giant_head.glb`) ve buz sarkıtlı iki katlı kar gövde (`snow_giant_body.glb`) | kaya kollar Quaternius; can kristalleri, yumruk ve çarpışmalar koddan (`scripts/boss/snow_giant_boss.gd`) | oyunda |
| **Kayıp / Atölye robotları** | Tripo Studio: mavi kutu kafalı robot, iskeletli + el sallama/sevinç/bekleme (`rigged/lost_robot_rig_lite.glb`) | kimliğe göre hafif renk farkı; kurtarılınca sevinir, Atölye'de dans eder (`lost_robot.gd` `make_robot`). kapanışta alkışlayanlar da bu model | oyunda |

## Ana hikaye (tüm oyun)
1. Bir fırtına gecesi Statik Ana Jeneratör'e çarpar, dört Çekirdek Pili kapar ve adaya dağıtır; ada karanlığa gömülür.
2. Atölyede şarj istasyonunda uyuyan Bip'in eğri antenine bir yıldırım düşer. Bip uyanır; anteni artık dokunduğu nesnenin yeteneğini kopyalayabilmektedir.
3. Bip ve Pırıl her bölümde bir Çekirdek Pili geri alır. Her pil yerine takıldığında adanın bir bölgesi yeniden aydınlanır.
4. Son bölümde (Bölüm 4) Statik yenilmez, ikna edilir: Bip ona anteninden enerji verir, Statik adanın dost fırtınası olur (D-014). Final sahnesinde pembe bir buluta dönüşüp robotların üstüne ılık yağmur yağdırır; ardından Emeği Geçenler.

## Bölüm 1: "Uyanış"
**Bölge:** Tamirhane Vadisi. **Hedef:** Hurdacı Vinç'in yuttuğu ilk Çekirdek Pil.

| Sahne | Ne zaman | Süre | İçerik |
|---|---|---|---|
| Açılış | Yeni Oyun | ~45 s, atlanabilir | Fırtına, Statik pilleri kapar, ada kararır; atölyede yıldırım Bip'in antenine düşer, Bip'in gözleri yanar. Oynanış doğrudan Bip'in uyandığı yerden başlar. |
| Pırıl ile tanışma | öğreticinin başı | ~10 s, oynanış içinde | Pırıl Bip'in kafasına konar, onu dürter, kapıya doğru uçar. Kamera kesilmez. |
| Vadi manzarası | atölye kapısı açılınca | ~8 s, oynanış içinde | Kamera vadiyi ve uzakta karanlık jeneratör kulesini gösterir; Statik'in kıvılcımları kulenin etrafında. Yön işareti olur. |
| Statik'in ilk görünüşü | Kaya Ocağı girişi | ~10 s | Statik bir kıvılcımla Hurdacı Vinç'i "uyandırır" ve kaçar. Patronun gelişini haber verir. |
| Patron girişi | patron alanı | ~8 s, atlanabilir | Vinç, kancasında ışıldayan Çekirdek Pil ile ayağa kalkar. |
| Kapanış | patron yenilince | ~40 s, atlanabilir | Bip pili jeneratöre takar, vadi aydınlanır, robotlar dışarı çıkıp Bip'i alkışlar; Statik uzakta bir sonraki bölgeye kaçar (Bölüm 2 merakı). Sonuç ekranına geçer. |

## Rules
1. Hiçbir sahnede yazılı diyalog yoktur; bölüm adı ve sonuç ekranı dışında metin kullanılmaz.
2. Tüm ara sahneler atlanabilir; ilk izlemede de. Atlama tuşu basılı tutulur (yanlışlıkla atlamayı önler).
3. Oynanışın ortasındaki kısa anlar (10 saniyeden kısa) kontrolü elden almaz ya da en fazla 10 saniye alır.
4. İzlenen sahneler Atölye'deki televizyondan tekrar izlenebilir ([ana menü](../ana-menu/design.md)).

## Numbers
| Ad | Değer | Birim | Testte neye bakılmalı |
|---|---|---|---|
| Atlamak için basılı tutma | 1,0 [ASSUMPTION] | s | |
| En uzun ara sahne | 45 [ASSUMPTION] | s | çocuklar sıkılıyor mu |
| Oynanış içi an, en uzun | 10 | s | |

## Open questions
- [ASSUMPTION] Statik'in sonda dost olması; ton olarak "kötü adam yenilir" yerine seçildi, değiştirilebilir.
- Karakter isimleri (Bip, Pırıl, Statik, Hurdacı Vinç) geçici; İngilizce sürüm için karşılıkları gerekecek.

## History
- 2026-11-18: tasarlandı.
- 2026-11-18: karakterlerin asset karşılıkları eklendi (D-010).
- 2026-11-18: açılış (`scripts/story/opening.gd`) ve kapanış (`scripts/story/closing.gd`) sahneleri uygulandı; basılı tutarak atlanır. Ara sahnelerin TV'den tekrar izlenmesi henüz yok.

## Bölüm içi karşılaşmalar (2026-11-22)
Hikâye yalnızca açılış ve kapanışta anlatılıyordu; bölümlerin içinde de sözsüz kısa anlar var. Statik (mor fırtına bulutu) yolun ilerisinde gökten iner, bir an durup kıvılcım saçar ve yolun devamına doğru kaçar. Oynanışı durdurmaz, hasar vermez (4,6 sn). Amaç: oyuncu kimi kovaladığını ve nereye gittiğini hatırlasın.

| Alan | Nerede |
|---|---|
| Yay Bahçesi | Ezme Bahçesi kontrol noktasında, Dönen Kule'nin önünde |
| Liman Rıhtımı | başlangıçta |
| Donmuş Göl | başlangıçta |
| Bulut Basamakları | başlangıçta |

Kaya Ocağı girişindeki ve Kıvılcım Kalesi'ndeki görünüşleri eskisi gibi. Kod: `scripts/setpiece/setpiece.gd` (`statik` türü), betiklerde `L.setpiece("statik", ...)`.

