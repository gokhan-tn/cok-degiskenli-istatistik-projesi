# Temel bileşenler analizi notları

Tablo ve grafikleri [R/03_tba.R](../R/03_tba.R) üretir.

## Kısa özet (hocaya anlatırken)

> Birimler farklı olduğu için 10 değişkeni standartlaştırdık. İki bileşen tuttuk; birlikte toplam varyansın %72,4'ünü açıklıyorlar. Birinci bileşen (%60,9) bütün göstergelerin birlikte yükseldiği genel finansal ve ekonomik gelişmişliği gösteriyor. İkinci bileşen (%11,4) yabancıya satış ve döviz bürosunda öne çıkan illeri ayırıyor.

## Standartlaştırdık mı, neden?

Evet. Birimler TL, yüzde ve adet; varyanslar çok farklı. Standartlaştırmasaydık birinci bileşen varyansın %99,9'unu açıklar görünürdü, ama yalnız taşıt değişkenini yansıtırdı.

## Kaç bileşen yeterli?

| Bileşen | Özdeğer | Varyans | Birikimli | Rastgele veri sınırı |
|---|---|---|---|---|
| 1 | 6,09 | %60,9 | %60,9 | 1,77 |
| 2 | 1,14 | %11,4 | %72,4 | 1,52 |
| 3 | 0,79 | %7,9 | %80,3 | 1,35 |
| 4 | 0,45 | %4,5 | %84,8 | 1,21 |

![Yamaç grafiği](../cikti/tba_yamac.png)

Ölçütler aynı şeyi söylemiyor:

| Ölçüt | Önerdiği sayı |
|---|---|
| Kaiser (özdeğer > 1) | 2 |
| En az %70 varyans | 2 |
| Paralel analiz | 1 |

**Karar: iki bileşen.** Gerekçe:
- İki ölçüt iki bileşeni destekliyor ve açıklanan varyans %60,9'dan %72,4'e çıkıyor.
- İkinci bileşenin anlaşılır bir karşılığı var (aşağıda).
- Birkaç uç ilin eseri değil: 7 uç il çıkarılınca da yabancı payı (0,65) ve döviz bürosu (0,57) öne çıkıyor.

**Raporda açıkça yazılmalı:** Paralel analiz tek bileşen öneriyor. Yani asıl güçlü yapı birinci bileşen; ikincisi daha zayıf ve temkinli yorumlanmalı.

## Bileşenler neyi gösteriyor?

![Yükler](../cikti/tba_yukler.png)

| Gösterge | 1. bileşen | 2. bileşen | İkisinin açıkladığı |
|---|---|---|---|
| Şube | 0,82 | −0,30 | %76 |
| ATM | 0,94 | −0,13 | %90 |
| Mevduat | 0,92 | −0,05 | %85 |
| Döviz bürosu | 0,62 | 0,54 | %68 |
| Konut fiyatı | 0,82 | 0,11 | %68 |
| Satış | 0,62 | 0,25 | %45 |
| Yabancı payı | 0,60 | 0,65 | %79 |
| GSYH | 0,84 | −0,03 | %71 |
| İstihdam | 0,75 | −0,39 | %72 |
| Taşıt | 0,78 | −0,30 | %70 |

**1. bileşen: genel finansal ve ekonomik gelişmişlik.** Bütün yükler pozitif ve en az 0,60. En güçlüleri ATM, mevduat ve GSYH.
- En yüksek: Antalya, Muğla, İstanbul, Ankara, İzmir, Aydın
- En düşük: Şırnak, Muş, Hakkari, Şanlıurfa, Siirt, Ağrı

**2. bileşen: yabancı alıcı ve döviz yönü.** Yabancı payı ve döviz bürosu pozitif; istihdam, şube ve taşıt negatif.
- En yüksek: Yalova, Antalya, İstanbul, Mersin, Trabzon, Van
- En düşük: Ardahan, Bilecik, Kastamonu, Burdur, Çanakkale, Sinop
- **Dikkat:** Van'ın yüksek çıkması yabancıya satıştan değil. İstihdam, şube ve taşıtı düşük olduğu için puanı yükseliyor. Bu bileşen tek başına "yabancı ilgisi" diye okunmamalı.

Satış iki bileşenle yalnız %45 açıklanıyor; satışın kendine özgü bir yanı var.

## Biplot nasıl okunur?

![Biplot](../cikti/tba_biplot.png)

- Yakın duran iller benzer profildedir.
- Sağa gittikçe genel gelişmişlik artar; yukarı gittikçe yabancı payı ve döviz bürosu göreli olarak öne çıkar.
- Aynı yöndeki oklar birlikte hareket eden göstergelerdir.
- Büyükşehirler tek bir yerde toplanmıyor: Van, Mardin ve Şanlıurfa solda, İstanbul ve Antalya en sağda.
- Sıkışık bölgede bazı il adları yazılmadı; hepsinin puanı `cikti/tba_puanlar.csv` dosyasında.

## Gelebilecek sorular

- **TBA ile faktör analizinin farkı ne?** TBA toplam varyansı az sayıda bileşende özetler. Faktör analizi göstergelerin ortak varyansını açıklayan gizli yapıları arar. O yüzden ikisini ayrı yapıyoruz.
- **Bileşenleri kümelemede kullanacak mısınız?** Hayır, kümelemeyi 10 standartlaştırılmış göstergeyle yapmayı planlıyoruz; iki bileşen varyansın %28'ini dışarıda bırakıyor.
