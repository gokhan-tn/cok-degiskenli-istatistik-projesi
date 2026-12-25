# Faktör analizi notları

Tablo ve grafiği [R/04_faktor.R](../R/04_faktor.R) üretir. Başka yerden gelen sayılar ayrıca belirtildi.

## Kısa özet (hocaya anlatırken)

> KMO 0,86 ve Bartlett testi anlamlı çıktığı için veri faktör analizine uygun. Temel eksen yöntemiyle iki faktör çıkardık ve varimax ile döndürdük. İki faktör toplam varyansın %65,8'ini açıklıyor. Birinci faktör finansal erişim ve ekonomik düzeyi, ikinci faktör yabancı alıcı ve döviz göstergelerini topluyor. Satış da ikinci faktörde ama zayıf. En çok olabilirlik yöntemi de aynı faktörleri verdi.

## 1. Veri uygun mu?

| Test | Sonuç | Yorum |
|---|---|---|
| KMO | 0,86 | Uygun (0,80 üstü iyi kabul edilir) |
| Bartlett | ki-kare = 628,9; sd = 45; p < 0,001 | Göstergeler ilişkisiz değil |

Tek tek KMO değerlerinin en düşüğü döviz bürosunda (0,77). Hepsi 0,50 sınırının üstünde, çıkarılması gereken gösterge yok.

## 2. Hangi yöntem?

- **Çıkarma: temel eksen.** En çok olabilirlik yöntemi çok değişkenli normallik ister; betimsel analizde verinin bunu sağlamadığını gördük. Yine de kontrol olarak onu da çalıştırdık (5. bölüm).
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
- En çok olabilirlikle üç faktörde bir ortak varyans 0,995'e çıkıyor, yani çözüm geçersizliğin sınırında.

**Raporda belirtin:** TBA'daki paralel analiz tek boyut önermişti. İkinci faktör birincisi kadar güçlü değil.

## 4. Faktörler

![Faktör yükleri](../cikti/faktor_yukler.png)

**Kural (derste kullanılan):** Gösterge, yükünün en büyük olduğu faktöre aittir. 0,40'ın altındaki yükler dikkate alınmaz.

| Gösterge | F1 | F2 | Ortak varyans (h²) | Ait olduğu faktör |
|---|---|---|---|---|
| ATM | **0,87** | 0,42 | 0,93 | F1 (F2'de de var) |
| Şube | **0,81** | 0,23 | 0,71 | F1 |
| Mevduat | **0,79** | 0,48 | 0,84 | F1 (F2'de de var) |
| İstihdam | **0,77** | 0,16 | 0,61 | F1 |
| Taşıt | **0,74** | 0,24 | 0,61 | F1 |
| GSYH | **0,68** | 0,45 | 0,67 | F1 (F2'de de var) |
| Konut fiyatı | **0,60** | 0,52 | 0,63 | F1 (F2'de de var) |
| Satış | 0,38 | **0,45** | 0,35 | F2 |
| Döviz bürosu | 0,29 | **0,62** | 0,47 | F2 |
| Yabancı payı | 0,14 | **0,86** | 0,75 | F2 |

Kalın: göstergenin en büyük yükü. "F2'de de var": öteki yük de 0,40'ı aşıyor. F1 toplam varyansın %42,5'ini, F2 %23,4'ünü açıklıyor.

- **F1: Finansal erişim ve ekonomik düzey.** Banka hizmetleri ile GSYH, istihdam ve taşıt aynı faktörde. Bankacılığa erişim, ilin genel ekonomik düzeyiyle birlikte hareket ediyor.
- **F2: Yabancı alıcı ve döviz.** Yabancıya satış payı ve döviz bürosu belirleyici; satış da burada.
- **Dört göstergenin yükü iki faktörde de 0,40'ı aşıyor:** konut fiyatı, mevduat, GSYH ve ATM. En dengelisi konut fiyatı (0,60'a 0,52): fiyat hem gelişmiş hem yabancı alıcının yoğun olduğu illerde yüksek.
- **Satışın yeri zayıf.** İki yükü birbirine yakın (0,38 ve 0,45) ve h² = 0,35: satışın yaklaşık üçte ikisi bu iki faktörle açıklanmıyor. F2'yi satışla adlandırmayın.
- 1'i aşan ortak varyans yok, yani çözüm geçerli.

**Dikkat çeken sonuç:** Göstergeler "finans" ve "konut" diye iki temiz gruba ayrılmıyor. Üç konut göstergesi (fiyat, satış, yabancı payı) tek bir faktörde toplanmadı: fiyat F1'de, satış ve yabancı payı F2'de; döviz bürosu da diğer finansal göstergelerden ayrıldı.

## 5. Kontrol: en çok olabilirlik (ML)

Derste ML de anlatıldığı için aynı analizi onunla tekrarladık ([cikti/faktor_ml.csv](../cikti/faktor_ml.csv)).

- **Faktörler aynı.** Uyum katsayısı F1'de 0,999, F2'de 0,998 (1 = aynı). 10 gösterge de aynı faktöre düşüyor; yükler arasındaki en büyük fark 0,06.
- **ML'nin testi iki faktörü yeterli bulmuyor.** H₀: "bu kadar faktör yeterli".

| Faktör | Ki-kare | sd | p | En yüksek h² |
|---|---|---|---|---|
| 1 | 105,1 | 35 | < 0,001 | 0,916 |
| 2 | 64,7 | 26 | < 0,001 | 0,927 |
| 3 | 33,6 | 18 | 0,014 | 0,995 |
| 4 | 18,8 | 11 | 0,064 | 0,995 |

Test normallik varsayar, verimiz bunu sağlamıyor; bu yüzden p değerleri temkinli okunmalı. Üç ve dört faktörde de bir ortak varyans 1'e dayanıyor. İki faktörde kaldık, ama **raporda bu testin sonucunu açıkça yazın**: iki faktör iyi bir özet, eksiksiz bir model değil.

## 6. Sınırlılıklar

- **Faktörler tamamen bağımsız değil.** İlişkiye izin veren promax döndürmesinde faktörler arası korelasyon 0,65. Varimax'ı yorum kolaylığı için kullandık; promax'ta da her gösterge aynı faktörde kalıyor. Yalnız satışın yükleri 0,40'ın altına iniyor (0,29 ve 0,36).
- **F2 uç illere duyarlı.** 7 uç il çıkarılınca F1 neredeyse aynı kaldı. F2'de yabancı payı 0,86'dan 0,61'e, döviz bürosu 0,62'den 0,42'ye indi; satış 0,57'ye çıktı. Ayrıntı: [duyarlılık notları](duyarlilik_notlari.md).

## Gelebilecek sorular

- **Eşik neden 0,40?** Derste kullanılan sınır bu. Eşik yükleri değiştirmez, yalnız hangi göstergeyi hangi faktörle yorumladığımızı belirler.
- **TBA'dan farkı ne?** TBA'da korelasyon matrisinin köşegeninde 1 var, yani toplam varyans özetlenir. Faktör analizinde köşegende ortak varyans var, yalnız göstergelerin paylaştığı kısım açıklanır. Bu yüzden açıklanan varyans daha düşük (%65,8; TBA'da %72,4).
- **İstanbul neden F1'de en üstte değil?** Varimax'ta iki faktör ayrı ölçülüyor. İstanbul'un gücünün önemli kısmı F2'ye yansıyor; orada Antalya'dan sonra ikinci.
- **Hazır paket (`psych`) neden kullanmadınız?** KMO, Bartlett ve temel eksenin adımları kodda görünsün istedik. Sonucu farklı bir yöntemle (minres) de kontrol ettik; yükler arasındaki en büyük fark 0,005.
