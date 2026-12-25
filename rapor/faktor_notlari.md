# Faktör analizi notları

Tablo ve grafiği [R/04_faktor.R](../R/04_faktor.R) üretir. Başka yerden gelen sayılar ayrıca belirtildi.

## Kısa özet (hocaya anlatırken)

> KMO 0,86 ve Bartlett testi anlamlı çıktığı için veri faktör analizine uygun. Temel eksen yöntemiyle iki faktör çıkardık ve varimax ile döndürdük. İki faktör toplam varyansın %65,8'ini açıklıyor. Birinci faktör finansal erişim ve ekonomik düzeyi, ikinci faktör yabancı alıcı ve döviz göstergelerini topluyor. Konut fiyatı iki faktöre de yükleniyor.

## 1. Veri uygun mu?

| Test | Sonuç | Yorum |
|---|---|---|
| KMO | 0,86 | Uygun (0,80 üstü iyi kabul edilir) |
| Bartlett | ki-kare = 628,9; sd = 45; p < 0,001 | Göstergeler ilişkisiz değil |

Tek tek KMO değerlerinin en düşüğü döviz bürosunda (0,77). Hepsi 0,50 sınırının üstünde, çıkarılması gereken gösterge yok.

## 2. Hangi yöntem?

- **Çıkarma: temel eksen.** En çok olabilirlik yöntemi çok değişkenli normallik ister; betimsel analizde verinin bunu sağlamadığını gördük.
- **Döndürme: varimax.** Yükleri faktörler arasında daha net paylaştırır, açıklanan toplam varyansı değiştirmez.

## 3. Kaç faktör?

Artık, gerçek korelasyon ile faktörlerin ürettiği korelasyon arasındaki farktır. Küçük olması iyidir.

| Faktör | Açıklanan | Tipik artık (RMSR) | 0,10'u aşan artık (45 içinde) |
|---|---|---|---|
| 1 | %57,3 | 0,081 | 9 |
| 2 | %65,8 | 0,045 | 1 |
| 3 | %71,2 | 0,024 | 0 |

**Karar: iki faktör.**
- Tek faktör yetersiz: 9 korelasyonu iyi açıklayamıyor. İkinci faktörle bu sayı 1'e iniyor.
- Üç faktör korelasyonlara daha iyi uyuyor, ama üçüncü faktörde öne çıkan yalnız satış (0,62) ve GSYH (0,50); ayrı bir boyut olarak yorumlamak zor.
- TBA'da Kaiser ölçütü de iki dedi.

**Raporda belirtin:** TBA'daki paralel analiz tek boyut önermişti. İkinci faktör birincisi kadar güçlü değil.

## 4. Faktörler

![Faktör yükleri](../cikti/faktor_yukler.png)

| Gösterge | F1 | F2 | Ortak varyans (h²) | Ait olduğu faktör |
|---|---|---|---|---|
| ATM | **0,87** | 0,42 | 0,93 | F1 |
| Şube | **0,81** | 0,23 | 0,71 | F1 |
| Mevduat | **0,79** | 0,48 | 0,84 | F1 |
| İstihdam | **0,77** | 0,16 | 0,61 | F1 |
| Taşıt | **0,74** | 0,24 | 0,61 | F1 |
| GSYH | **0,68** | 0,45 | 0,67 | F1 |
| Konut fiyatı | **0,60** | **0,52** | 0,63 | ikisi |
| Satış | 0,38 | 0,45 | 0,35 | zayıf |
| Döviz bürosu | 0,29 | **0,62** | 0,47 | F2 |
| Yabancı payı | 0,14 | **0,86** | 0,75 | F2 |

Kalın: 0,50 ve üstü. F1 toplam varyansın %42,5'ini, F2 %23,4'ünü açıklıyor.

- **F1: Finansal erişim ve ekonomik düzey.** Banka hizmetleri ile GSYH, istihdam ve taşıt aynı faktörde. Bankacılığa erişim, ilin genel ekonomik düzeyiyle birlikte hareket ediyor.
- **F2: Yabancı alıcı ve döviz.** Yabancıya satış payı ve döviz bürosu bir arada.
- **Konut fiyatı iki faktörde de var.** Hem gelişmiş hem yabancı alıcının yoğun olduğu illerde fiyatlar yüksek.
- **Satış zayıf.** h² = 0,35: satışın yaklaşık üçte ikisi bu iki faktörle açıklanmıyor. Ayrı bir özelliği var.
- 1'i aşan ortak varyans yok, yani çözüm geçerli.

**Dikkat çeken sonuç:** Göstergeler "finans" ve "konut" diye iki temiz gruba ayrılmıyor. Üç konut göstergesi (fiyat, satış, yabancı payı) tek bir faktörde toplanmadı; döviz bürosu da diğer finansal göstergelerden ayrıldı.

## 5. Sınırlılıklar

- **Faktörler tamamen bağımsız değil.** İlişkiye izin veren promax döndürmesinde faktörler arası korelasyon 0,65. Varimax'ı yorum kolaylığı için kullandık; promax'ta da gruplama büyük ölçüde aynı, yalnız konut fiyatı F1'e kayıyor (0,53'e karşı 0,34).
- **F2 uç illere duyarlı.** Ayrı bir kontrolde (bu koddan değil) 7 uç il çıkarılınca F1 neredeyse aynı kaldı. F2'de yabancı payı 0,86'dan 0,61'e, döviz bürosu 0,62'den 0,42'ye indi; satış 0,57'ye çıktı. 9. görevde kodla yeniden üretilecek.

## Gelebilecek sorular

- **TBA'dan farkı ne?** TBA'da korelasyon matrisinin köşegeninde 1 var, yani toplam varyans özetlenir. Faktör analizinde köşegende ortak varyans var, yalnız göstergelerin paylaştığı kısım açıklanır. Bu yüzden açıklanan varyans daha düşük (%65,8; TBA'da %72,4).
- **İstanbul neden F1'de en üstte değil?** Varimax'ta iki faktör ayrı ölçülüyor. İstanbul'un gücünün önemli kısmı F2'ye yansıyor; orada Antalya'dan sonra ikinci.
- **Hazır paket (`psych`) neden kullanmadınız?** KMO, Bartlett ve temel eksenin adımları kodda görünsün istedik. Sonucu farklı bir yöntemle (minres) de kontrol ettik; yükler arasındaki en büyük fark 0,005.
