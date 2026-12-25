# Kümeleme notları

Tabloları ve grafikleri [R/05_kumeleme.R](../R/05_kumeleme.R) üretir. Başka yerden gelen sayılar ayrıca belirtildi. Her ilin kümesi: [cikti/kume_uyelik.csv](../cikti/kume_uyelik.csv).

## Kısa özet (hocaya anlatırken)

> 81 ili 10 standartlaştırılmış göstergeyle üç kümeye ayırdık: düşük (15 il), orta (47 il) ve yüksek (19 il). k-ortalamalar ile Ward yöntemi 81 ilin 69'unu aynı kümeye koydu. Ortalama silüet 0,29; derste verilen ölçüye göre bu zayıf bir yapı (0,51'in altı). Kümeler var ama sınırları keskin değil, iller kademeli bir geçiş gösteriyor.

## 1. Ne kullandık, neden?

| Seçim | Neden |
|---|---|
| 10 gösterge, standartlaştırılmış | Birimler farklı; standartlaştırmazsak büyük sayılı gösterge uzaklığı belirler |
| Öklid uzaklığı | Ward ve k-ortalamalar bu uzaklığa dayanır |
| Ward (hiyerarşik) | Küme içi değişkenliği en az artıran birleşmeyi seçer. Birleştirme katsayısı en yüksek yöntem: Ward 0,93; tam 0,86; ortalama 0,75; tek bağlantı 0,58 |
| k-ortalamalar (son kümeler) | İlleri kümeler arasında yeniden dağıtabilir; üç kümede silüeti Ward'dan yüksek (0,29'a karşı 0,25) |

Büyükşehir statüsü kümelemeye girmedi. TBA veya faktör puanlarını değil göstergelerin kendisini kullandık, böylece bilgi kaybı olmadı.

## 2. Neden üç küme?

![Küme sayısı](../cikti/kume_sayisi.png)

| Küme | Açıklanan değişkenlik | Silüet (k-ort.) | Silüet (Ward) | Büyüklükler (k-ort.) |
|---|---|---|---|---|
| 2 | %37,3 | 0,31 | 0,39 | 54/27 |
| **3** | **%53,1** | **0,29** | **0,25** | **47/19/15** |
| 4 | %60,6 | 0,25 | 0,25 | 38/25/12/6 |
| 5 | %64,8 | 0,21 | 0,25 | 28/22/16/12/3 |

- **Dirsek:** İkiden üçe geçiş 16 puan kazandırıyor, üçten dörde yalnız 7 puan.
- **Silüet:** En yüksek değer iki kümede. k-ortalamalarda üç küme çok az geride (0,31'e karşı 0,29).
- **Dendrogram:** Üç kümeyi veren kesim noktasında dallar uzun, yani kümeler birbirinden belirgin uzak.
- **Yorum:** İki küme "geride olanlar ve diğerleri" ayrımında kalıyor. Üçüncü küme, yüksek fiyatlı ve yabancı alıcılı illeri ayırıyor.

**Raporda belirtin:** Silüet tek başına iki kümeyi destekliyor. Üçü, dirsek ve yorumlanabilirlikle birlikte seçtik. Boşluk (gap) istatistiği ise 1 öneriyor, yani veride kesin ayrılmış gruplar yok. Kümeleri "doğal gruplar" değil, illeri özetleyen bir sınıflama olarak sunun.

## 3. Kümeler

![Küme profili](../cikti/kume_profil.png)

Küme **ortalamaları**, özgün birimlerle:

| Gösterge | Düşük (15) | Orta (47) | Yüksek (19) |
|---|---|---|---|
| Şube (100 bin kişiye) | 4,8 | 10,0 | 11,6 |
| ATM (100 bin kişiye) | 24,2 | 46,8 | 69,3 |
| Mevduat (TL/kişi) | 33.373 | 90.821 | 175.122 |
| Döviz bürosu (100 bin kişiye) | 0,27 | 0,49 | 1,17 |
| Konut fiyatı (TL/m²) | 19.734 | 24.146 | 36.083 |
| Satış (1000 kişiye) | 14,6 | 19,7 | 28,9 |
| Yabancı payı (%) | 0,02 | 0,08 | 1,40 |
| GSYH (TL/kişi) | 255.644 | 367.719 | 539.512 |
| İstihdam (%) | 40,0 | 49,1 | 50,8 |
| Taşıt (1000 kişiye) | 134 | 381 | 462 |

Küme **ortancaları**:

| Gösterge | Düşük (15) | Orta (47) | Yüksek (19) |
|---|---|---|---|
| Şube (100 bin kişiye) | 4,8 | 9,9 | 11,3 |
| ATM (100 bin kişiye) | 24,7 | 46,8 | 66,9 |
| Mevduat (TL/kişi) | 25.501 | 90.789 | 131.730 |
| Döviz bürosu (100 bin kişiye) | 0,11 | 0,40 | 0,82 |
| Konut fiyatı (TL/m²) | 18.844 | 23.667 | 30.479 |
| Satış (1000 kişiye) | 14,3 | 19,6 | 27,5 |
| Yabancı payı (%) | 0,03 | 0,06 | 0,55 |
| GSYH (TL/kişi) | 247.416 | 364.851 | 526.553 |
| İstihdam (%) | 40,3 | 48,5 | 50,2 |
| Taşıt (1000 kişiye) | 102 | 373 | 466 |

Ortalama ve ortanca kümeleri aynı sıraya koyuyor. Yüksek kümede yabancı payı ve mevduat ortalaması ortancanın epey üstünde; Antalya ve İstanbul gibi iller ortalamayı yukarı çekiyor.

- **Küme 1, düşük:** Adıyaman, Ağrı, Batman, Bingöl, Bitlis, Diyarbakır, Hakkari, Iğdır, Mardin, Muş, Osmaniye, Siirt, Şanlıurfa, Şırnak, Van. Bütün göstergelerde en düşük küme.
- **Küme 2, orta:** Kalan 47 il. Türkiye ortalamasına yakın.
- **Küme 3, yüksek:** Ankara, Antalya, Aydın, Balıkesir, Bolu, Bursa, Çanakkale, Edirne, Eskişehir, İstanbul, İzmir, Kırklareli, Kocaeli, Mersin, Muğla, Sakarya, Tekirdağ, Trabzon, Yalova. Bütün göstergelerde en yüksek küme.

**Dikkat çeken sonuç: iki sınır farklı şeyleri ayırıyor.**
- Düşük ile orta arasında asıl fark **istihdam, ATM, taşıt, şube ve mevduatta** (1,6–1,8 standart sapma). Yabancı payında neredeyse fark yok (0,1).
- Orta ile yüksek arasında asıl fark **yabancı payı (1,6) ve konut fiyatında (1,4)**. İstihdam, şube ve taşıtta fark küçük (0,3–0,5).
- GSYH iki sınırda da aynı ölçüde artıyor (1,2).

## 4. İki yöntem ne kadar uyuşuyor?

![Dendrogram](../cikti/kume_dendrogram.png)

81 ilin **69'u aynı kümede**. Farklı düşen 12 il:

| İller | k-ortalamalar | Ward |
|---|---|---|
| Adıyaman, Osmaniye | düşük | orta |
| Artvin, Burdur, Denizli, Düzce, Isparta, Manisa, Nevşehir, Rize, Tunceli, Uşak | orta | yüksek |

Hiçbir il düşükten yükseğe atlamıyor; anlaşmazlık yalnız komşu kümeler arasında. En belirsiz sınır orta ile yüksek arasında.

**Üçüncü kontrol, PAM:** Uç değerlere daha dayanıklı bu yöntem de 81 ilin 68'ini aynı kümeye koydu. Burada da hiçbir il düşükten yükseğe atlamıyor. PAM'ın silüeti 0,26, yani k-ortalamalar daha iyi.

## 5. Silüet

![Silüet](../cikti/kume_siluet.png)

Silüet 1'e yaklaştıkça il kümesine iyi oturur, 0 civarı sınırdadır, negatifse komşu kümeye daha yakındır.

| Küme | Ortalama silüet |
|---|---|
| Düşük | 0,41 |
| Orta | 0,33 |
| Yüksek | 0,10 |
| **Genel** | **0,29** |

Derste verilen ölçü: 0,70 üstü güçlü, 0,51–0,70 kabul edilebilir, 0,51 altı zayıf. **Bizim üç kümemiz de zayıf aralıkta;** raporda böyle yazın.

- Düşük küme en belirgin grup.
- **Yüksek küme dağınık.** İstanbul, Antalya ve Muğla ile Kırklareli ve Bolu aynı kümede ama birbirine pek benzemiyor.
- Negatif silüetli 5 il: Kırklareli (-0,10), Bursa (-0,07), Eskişehir (-0,06), Trabzon (-0,04), Bolu (-0,01). Hepsi yüksek kümede ve ortaya yakın. Raporda "sınır illeri" diye anın.

## 6. Büyükşehir ile ilişki (yalnız betimsel)

| Küme | Diğer | Büyükşehir |
|---|---|---|
| Düşük | 11 | 4 |
| Orta | 35 | 12 |
| Yüksek | 5 | 14 |

Yüksek kümenin çoğu büyükşehir, ama Diyarbakır, Mardin, Şanlıurfa ve Van düşük kümede. Büyükşehir olmak tek başına yüksek erişim demek değil. Bu tablo kümeleri doğrulamaz; büyükşehir farkının testi 7. görevde.

## Gelebilecek sorular

- **k-ortalamalar rastgele başlar, sonuç değişmez mi?** Kodda 100 farklı başlangıç deneniyor ve `set.seed(123)` sabit. Ayrı bir kontrolde (bu koddan değil) üç algoritma ve üç tohumla hep aynı kümeler çıktı.
- **Kümeler arası farkı neden test etmediniz?** Kümeleri zaten bu göstergelerle kurduk. Aynı göstergelerle test etmek farkı baştan garanti eder, p değeri anlamsız olur.
- **Silüet 0,29 düşük değil mi?** Evet, derste verilen ölçüye göre zayıf (0,51'in altı). Denediğimiz 2–6 kümenin hiçbiri 0,51'e ulaşmıyor; en yükseği iki kümeli Ward (0,39). İller keskin gruplar değil, düşükten yükseğe bir geçiş oluşturuyor. TBA'da tek bileşenin %60,9 açıklaması da bununla uyumlu.
- **Uç iller sonucu bozdu mu?** Hayır. 7 uç ili çıkarınca kalan 74 ilin 71'i aynı kümede. Ama log yapılmazsa ya da 7 göstergeyle yüksek küme küçülüyor. Ayrıntı: [duyarlılık notları](duyarlilik_notlari.md).
