# Betimsel analiz notları

Tablo ve grafikleri [R/02_betimsel.R](../R/02_betimsel.R) üretir. Isı haritaları için: [isi_haritasi_notlari.md](isi_haritasi_notlari.md).

## Kısa özet (hocaya anlatırken)

> İller arasındaki fark en çok yabancı payı, döviz bürosu ve mevduatta, en az istihdamda. Büyükşehirlerde mevduat, konut fiyatı, satış ve yabancı payı ortancası daha yüksek; şube ve istihdamda iki grup birbirine çok yakın. Yedi il 10 değişkene birlikte bakıldığında uçta kalıyor, ama hepsi gerçek gözlem olduğu için veriden çıkarmadık.

## Adım 1: Özet tablo

**Neden?** Her göstergenin düzeyini ve iller arasında ne kadar değiştiğini görmek için. Birimler farklı olduğundan yayılımları değişim katsayısıyla (standart sapma ÷ ortalama) karşılaştırdık.

| Gösterge | Ortalama | Ortanca | En küçük | En büyük | Değişim katsayısı |
|---|---|---|---|---|---|
| Şube (100 bin kişiye) | 9,44 | 9,68 | 3,40 (Şanlıurfa) | 17,91 (Artvin) | %34 |
| ATM (100 bin kişiye) | 47,92 | 46,92 | 16,21 (Şırnak) | 120,96 (Muğla) | %38 |
| Mevduat (TL/kişi) | 99.957 | 90.789 | 20.546 (Siirt) | 552.163 (İstanbul) | %75 |
| Döviz bürosu (100 bin kişiye) | 0,61 | 0,40 | 0 (14 il) | 3,61 (İstanbul) | %115 |
| Konut fiyatı (TL/m²) | 26.129 | 24.397 | 15.400 (Hakkari) | 71.061 (Muğla) | %33 |
| Satış (1000 kişiye) | 20,91 | 19,84 | 6,09 (Şırnak) | 59,95 (Yalova) | %36 |
| Yabancı payı (%) | 0,38 | 0,07 | 0 (13 il) | 7,74 (Antalya) | %278 |
| GSYH (TL/kişi) | 387.262 | 365.241 | 188.144 (Şanlıurfa) | 802.669 (İstanbul) | %32 |
| İstihdam (%) | 47,81 | 48,68 | 32,85 (Hakkari) | 58,08 (Artvin) | %11 |
| Taşıt (1000 kişiye) | 354,28 | 368,81 | 42,40 (Hakkari) | 698,68 (Muğla) | %43 |

- Yabancı payında ortalama (0,38) ortancanın (0,07) çok üstünde: birkaç il ortalamayı yukarı çekiyor. Bu göstergede ortanca daha doğru bir özettir.
- Kişi başı mevduat İstanbul'da Siirt'in yaklaşık 27 katı.
- Ortalamalar **illerin** ortalamasıdır, Türkiye ortalaması değildir: her il nüfusundan bağımsız olarak eşit sayılır.

## Adım 2: Histogramlar

![Histogramlar](../cikti/histogramlar.png)

**Neden?** Log dönüşümünün işe yarayıp yaramadığını göstermek için. Mavi, analizde kullandığımız hal.

- ATM, mevduat, satış ve GSYH log'dan sonra simetriğe yakın.
- Şube, istihdam ve taşıt log'suz daha dengeli.
- Yabancı payı log'dan sonra da sıfıra yığılmış durumda; illerin çoğunda yabancıya satış yok denecek kadar az.

## Adım 3: Büyükşehir ve diğer iller

![Kutu grafikleri](../cikti/kutu_grafikleri.png)

**Neden?** H₀ testinden önce iki grubun nerede ayrıldığını görmek için.

| Gösterge (ortanca) | Diğer (51) | Büyükşehir (30) | Fark |
|---|---|---|---|
| Şube | 9,91 | 9,32 | −%6 |
| ATM | 46,46 | 51,78 | +%11 |
| Mevduat (TL) | 85.159 | 116.699 | +%37 |
| Döviz bürosu | 0,40 | 0,42 | +%5 |
| Konut fiyatı (TL/m²) | 23.135 | 27.786 | +%20 |
| Satış | 19,10 | 22,29 | +%17 |
| Yabancı payı (%) | 0,04 | 0,12 | yaklaşık 3 kat |
| GSYH (TL) | 351.134 | 396.238 | +%13 |
| İstihdam (%) | 47,92 | 49,47 | +%3 |
| Taşıt | 348,92 | 391,10 | +%12 |

- Kişi başına düşen şubede büyükşehirler önde değil.
- Kutular bütün göstergelerde örtüşüyor: iki grup keskin biçimde ayrılmıyor.
- Büyükşehirler kendi içinde de çok farklı; İstanbul ile Şanlıurfa aynı grupta.
- Bu tablo farkın **anlamlı** olduğunu göstermez. Onu 7. görevdeki test söyleyecek.

## Adım 4: Uç iller

![Uç iller](../cikti/uc_iller.png)

**Neden Mahalanobis uzaklığı?** Bir il tek tek göstergelerde olağan, ama 10 göstergenin birleşiminde sıra dışı olabilir. Bu uzaklık göstergeler arası korelasyonu hesaba katarak bunu ölçer. Sınırlar ki-kare dağılımından (serbestlik derecesi 10): %97,5 için 20,48, %99,9 için 29,59.

| İl | Uzaklık | Onu farklı yapan göstergeler (standart puan) |
|---|---|---|
| Antalya | 29,6 | yabancı payı +5,0; döviz bürosu +2,8; konut fiyatı +1,9 |
| Artvin | 27,4 | şube +2,6; döviz bürosu +2,3; istihdam +2,0 |
| İstanbul | 25,5 | döviz bürosu +3,2; mevduat +3,0; yabancı payı +2,9 |
| Hakkari | 25,4 | satış −3,0; istihdam −2,9; taşıt −2,1 |
| Şırnak | 24,2 | satış −3,4; ATM −2,6; mevduat −2,1 |
| Muğla | 24,1 | konut fiyatı +3,8; döviz bürosu +2,6; ATM +2,5 |
| Yalova | 21,0 | satış +3,2; yabancı payı +2,8; döviz bürosu +1,9 |

- Veri normal dağılsaydı 81 ilin yaklaşık 2'si %97,5 sınırını aşardı; bizde 7 il aşıyor. Veri çok değişkenli normal görünmüyor. Bu, H₀ testinde permütasyon yöntemini seçmemizi destekliyor.
- Yalnız Antalya %99,9 sınırını aşıyor, o da kıl payı.
- Bu iller veri hatası değil, **silmiyoruz**. Onlarsız sonuçlar: [duyarlılık notları](duyarlilik_notlari.md).
