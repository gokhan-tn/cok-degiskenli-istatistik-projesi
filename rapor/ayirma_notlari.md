# Ayırma analizi notları

Tabloları ve grafikleri [R/07_ayirma_analizi.R](../R/07_ayirma_analizi.R) üretir. Başka yerden gelen sayılar ayrıca belirtildi. Her ilin tahmini: [cikti/ayirma_iller.csv](../cikti/ayirma_iller.csv).

## Kısa özet (hocaya anlatırken)

> 10 göstergeyle bir ilin büyükşehir olup olmadığını doğrusal ayırma analiziyle (LDA) tahmin ettik. Çapraz doğrulamada diğer illerin %72,5'i, büyükşehirlerin %66,7'si doğru sınıflandı. Rastlantıdan iyi (permütasyon p = 0,003), ama ayrım güçlü değil: göstergeler büyükşehirleri kısmen tanıyor. En ayırıcı göstergeler yabancı payı, konut fiyatı ve satış.

## 1. Sınıflar ve göstergeler

| Sınıf | İl sayısı |
|---|---|
| Diğer | 51 |
| Büyükşehir | 30 |

- **Sınıf nasıl belirlendi?** Büyükşehir statüsü; analizden önce, yasayla belli. Küme etiketlerini kullanmadık.
- **Nüfus modelde yok.** Statü nüfusa çok bağlı; nüfusu koymak cevabı modele vermek olur. Ham şube, ATM ve satış sayıları da yok, çünkü onlar da nüfusu ölçer.

## 2. Neden bu ayarlar?

| Seçim | Neden |
|---|---|
| LDA | Çapraz doğrulamada en iyi sonucu verdi, yorumlaması kolay |
| Eşit önsel (0,5 / 0,5) | Diğer iller daha kalabalık. Varsayılan önselle model "Diğer" demeye kayıyor ve 30 büyükşehrin yalnız 14'ünü buluyor (eşit önselle 20) |
| Birini dışarıda bırakan çapraz doğrulama | Her il, kendisi olmadan kurulan modelle tahmin edilir. Böylece model kendi gördüğü veriyle sınanmaz |

## 3. Sonuç

**Çapraz doğrulamalı karışıklık matrisi (LDA):**

| Gerçek | Tahmin: Diğer | Tahmin: Büyükşehir | Doğru |
|---|---|---|---|
| Diğer (51) | **37** | 14 | **%72,5** |
| Büyükşehir (30) | 10 | **20** | **%66,7** |

**Üç yöntemin karşılaştırması (doğru sınıflama, %):**

| Yöntem | Ölçüm | Diğer | Büyükşehir | Genel | Dengeli |
|---|---|---|---|---|---|
| **LDA** | **Çapraz doğrulama** | **72,5** | **66,7** | **70,4** | **69,6** |
| QDA | Çapraz doğrulama | 72,5 | 56,7 | 66,7 | 64,6 |
| Lojistik | Çapraz doğrulama | 72,5 | 63,3 | 69,1 | 67,9 |
| LDA | Aynı veri (1 - APER) | 84,3 | 70,0 | 79,0 | 77,2 |
| QDA | Aynı veri (1 - APER) | 86,3 | 76,7 | 82,7 | 81,5 |
| Lojistik | Aynı veri (1 - APER) | 74,5 | 76,7 | 75,3 | 75,6 |

- **Dengeli doğruluk** iki sınıfın doğru oranlarının ortalamasıdır; sınıf büyüklüğünden etkilenmez.
- **Aynı veriyle ölçülen başarı aldatıcı.** QDA orada en iyi görünüyor (%82,7), çapraz doğrulamada en kötü oluyor (%66,7). Az veriyle çok parametre tahmin ettiği için veriyi ezberliyor.

**Bu sonuç iyi mi?**
- Herkese "Diğer" desek genel doğruluk **%63** olurdu. Bizimki %70,4, yani yalnız 7 puan fazla. Genel doğruluk açısından bu üstünlük kesin değil (ayrı kontrol, binom p = 0,10).
- Ama "Diğer" demek hiçbir büyükşehri bulamaz (dengeli doğruluk %50). Bizimki %69,6. Etiketleri 999 kez karıştırınca bu kadar iyi sonuç nadiren çıktı (p = 0,003).

## 4. Hangi göstergeler ayırıyor?

![Yapı korelasyonları](../cikti/ayirma_yapi.png)

| Gösterge | Yapı korelasyonu | Standart katsayı | VIF |
|---|---|---|---|
| Yabancı payı | **0,61** | 0,68 | 2,0 |
| Konut fiyatı | **0,49** | 0,67 | 2,8 |
| Satış | **0,44** | 0,13 | 1,8 |
| Mevduat | **0,42** | 1,24 | 6,3 |
| GSYH | 0,36 | -0,16 | 3,7 |
| Taşıt | 0,21 | -0,46 | 3,1 |
| ATM | 0,21 | -0,26 | 8,9 |
| Döviz bürosu | 0,15 | -0,66 | 2,3 |
| İstihdam | 0,11 | 0,08 | 2,7 |
| Şube | 0,02 | -0,79 | 4,8 |

- **Yorumda yapı korelasyonunu esas alın.** Göstergenin ayırma skoruyla ne kadar birlikte hareket ettiğini gösterir.
- **Katsayılar tek başına yanıltır.** ATM ve mevduat diğer göstergelerle çok ilişkili (VIF 8,9 ve 6,3). Örneğin şubenin katsayısı -0,79; "büyükşehirde şube az" demek değil, "mevduatı ve diğerleri aynı olan iki ilden şubesi az olan büyükşehre daha çok benziyor" demek.
- Sonuç 7. görevle tutarlı: büyükşehirleri ayıran şey öncelikle **konut piyasası**.

## 5. Yanlış sınıflanan iller

![İllere göre tahmin](../cikti/ayirma_iller.png)

- **Büyükşehir sanılan 14 il:** Yalova, Bartın, Çanakkale, Zonguldak, Sinop, Aksaray, Adıyaman, Düzce, Kırşehir, Karaman, Uşak, Isparta, Batman, Giresun. En uçta Yalova var: yabancı alıcısı çok, nüfusu küçük.
- **Diğer sanılan 10 büyükşehir:** Erzurum, Mardin, Kayseri, Van, Şanlıurfa, Malatya, Manisa, Konya, Denizli, Adana. Çoğu doğuda ya da iç bölgelerde; göstergeleri öbür büyükşehirlerden çok diğer illere benziyor.
- Giresun, Batman, Isparta (0,50–0,52) ve doğru sınıflanan Muğla (0,51) tam sınırda; küçük bir değişiklikle yer değiştirebilirler.

**Dikkat çeken sonuç:** Büyükşehirler tek tip değil. İstanbul, Mersin, Antalya ve Kocaeli kolay tanınıyor; doğu ve iç bölgelerdekilerin bir kısmı karışıyor. Kesin bir coğrafi kural değil: Diyarbakır doğru tanındı, Manisa ve Denizli tanınmadı.

## 6. Sınırlılıklar

- LDA eşit kovaryans ister; 7. görevde Box M bunu reddetti. Bu yüzden eşit kovaryans istemeyen QDA'yı ve normallik istemeyen lojistik regresyonu da denedik. İkisi de daha iyi sonuç vermedi.
- Büyükşehir sayısı az (30). Tek bir ilin yer değiştirmesi oranı 3,3 puan oynatır.
- Statü yasayla ve nüfusla belirlenir. Model bir "neden" göstermez, yalnız benzerliği ölçer.
- Farklı kurulumlarda sonuç benzer kaldı: 7 uç il çıkarılınca diğer illerin 35/47'si, büyükşehirlerin 16/27'si; yalnız 7 finans ve konut göstergesiyle 38/51 ve 22/30 doğru. Ayrıntı: [duyarlılık notları](duyarlilik_notlari.md).

## Gelebilecek sorular

- **Neden eğitim/test ayrımı yapmadınız?** 81 il az. Üçte birini teste ayırsak modele yaklaşık 20 büyükşehir kalırdı. Birini dışarıda bırakan çapraz doğrulama bütün illeri hem eğitimde hem testte kullanır.
- **Eğitim/test ayrımıyla sonuç ne olurdu?** Ayrı bir kontrolde (bu koddan değil) illeri 200 kez rastgele %70 eğitim, %30 test olarak böldük. Ortalamada diğer illerin %74,5'i, büyükşehirlerin %60,0'ı doğru çıktı. Büyükşehir oranı bölmeden bölmeye çok oynuyor (standart sapma 17 puan); tek bir bölmeye güvenmemek için çapraz doğrulama kullandık.
- **H₀ reddedildi, neden tahmin mükemmel değil?** Ortalamaların farklı olması, grupların ayrık olması demek değil. Gruplar büyük ölçüde iç içe.
- **Kümeleri neden sınıf olarak kullanmadınız?** Kümeleri aynı göstergelerden ürettik. Onları tahmin etmek başarıyı yapay olarak yükseltir.
