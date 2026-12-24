# Yol haritası

Bu belgedeki sayılar, planın uygulanabilir olduğunu görmek için yapılan **ön denemeden** geliyor. Rapora doğrudan yazılmamalı; her sayı ilgili R koduyla yeniden üretilmeli.

## Akış

```
Veri hazırlama → Betimsel analiz → TBA → Faktör analizi → Kümeleme → profiller
                                 ↘ Grup karşılaştırması (H₀) → Ayırma analizi
```

Kümeleme araştırma sorusunu, grup karşılaştırması H₀'ı yanıtlar. Ayırma analizi, göstergelerin büyükşehirleri ne kadar tanıdığını gösterir.

## Baştan verilmesi gereken kararlar

**1. Ham sayı yerine oran kullanıyoruz.** Şube, ATM ve satış sayıları esas olarak nüfusu ölçer. Ham haliyle kullanılırsa sonuç "İstanbul büyüktür" olur.

**2. Nüfus modele girmiyor.** Büyükşehir statüsü nüfusla yakından bağlı: veride büyükşehirlerin en küçüğü 736.877, diğer illerin en büyüğü 751.808 nüfuslu. Nüfus modele girerse sınıfı tanımlayan değişkeni kullanmış oluruz; ders notu bunu yasaklıyor.

**3. Ana değişken seti altı gösterge:** şube, ATM, kişi başı mevduat, konut fiyatı, satış ve yabancı payı.
- Mevduat eklenince KMO 0,72'den 0,82'ye çıkıyor.
- Yalnız beş göstergeyle iki faktörlü çözümde ATM'nin ortak varyansı 1'i aşıyor (Heywood durumu), yani çözüm geçersiz.
- GSYH, istihdam ve taşıt konu başlığına girmediği için modelde yok; küme profillerini yorumlarken kullanılabilir.
- Döviz bürosu 14 ilde sıfır ve 2026 verisi; yalnız duyarlılık kontrolünde denenebilir.

**4. Log dönüşümü yapıyoruz.** Mevduat, fiyat ve yabancı payı çok sağa çarpık. Yabancı payı 13 ilde sıfır olduğu için `log1p`, diğerleri için `log` kullanılacak.

**5. Standartlaştırıyoruz.** Birimler farklı (TL, %, adet). Standartlaştırmazsak varyansı büyük değişken sonucu belirler.

**6. Uç iller silinmiyor.** Antalya, Muğla, Yalova ve İstanbul gerçek gözlemler. Analiz bir de onlarsız yapılıp fark raporlanır.

## Yöntemler

### 1. Temel bileşenler analizi
**Soru:** Kaç bileşen yeterli, neyi gösteriyorlar?
- Korelasyon matrisi üzerinden `prcomp(scale. = TRUE)`.
- Bileşen sayısı için özdeğer, yamaç grafiği, birikimli varyans ve paralel analiz birlikte değerlendirilir.
- **Ön deneme:** Özdeğerler 3,95 / 0,90 / 0,57. İlk bileşen varyansın %66'sını, ilk ikisi %81'ini açıklıyor.
- **Dikkat:** Kaiser ölçütü ve paralel analiz tek bileşen diyor. İki bileşen tutulursa gerekçesi açık yazılmalı: %81 açıklanan varyans ve finansal/konut ayrımının yorumlanabilmesi.

### 2. Faktör analizi
**Soru:** Hangi göstergeler ortak faktör oluşturuyor?
- Önce KMO ve Bartlett, sonra temel eksen faktörleştirme (`psych::fa`, `fm = "pa"`) ve varimax.
- Bir ve iki faktörlü çözümler karşılaştırılır; yükler ve ortak varyanslar (h²) verilir.
- **Ön deneme:** KMO 0,82, Bartlett p < 0,001. Birinci faktör şube, ATM ve mevduatta; ikinci faktör yabancı payı ve satışta yüksek. Konut fiyatı iki faktöre de yükleniyor (yaklaşık 0,59 ve 0,54).
- **Dikkat:** En çok olabilirlik yöntemi bu sette Heywood durumu veriyor; bu yüzden temel eksen seçildi. Satışın ortak varyansı düşük (0,40).

### 3. Kümeleme
**Soru:** Hangi iller birbirine benziyor, kümelerin özelliği ne?
- Standartlaştırılmış altı gösterge, Öklid uzaklığı, Ward (`ward.D2`); k-ortalamalar ile karşılaştırma.
- Küme sayısı için dendrogram, dirsek grafiği ve ortalama silüet (k = 2–6).
- Her küme için büyüklük, iller, özgün birimlerle ortalama/medyan ve silüet verilir.
- **Ön deneme:** k-ortalamalarda k = 2 ve k = 3 için silüet yaklaşık 0,36, Ward'da 0,31. k = 4'ten sonra düşüyor.
- **Dikkat:** 0,36 zayıf bir ayrışmadır. "İller net gruplara ayrılıyor" denmemeli. İki yöntem bazı illeri farklı kümeye koyuyor; bu iller belirtilmeli.

### 4. Grup karşılaştırması (H₀ testi)
**Soru:** Büyükşehir olan (30) ve olmayan (51) illerin ortalama vektörleri farklı mı?
- Varsayımlar: çok değişkenli normallik (Mardia), kovaryans eşitliği (Box M), uç değerler.
- İki grup olduğu için temel test Hotelling T²; iki grupta tek yönlü MANOVA ile eşdeğerdir.
- **Ön deneme:** Box M kovaryans eşitliğini reddediyor ve yabancı payı normal değil. Bu yüzden ana sonuç eşit kovaryans varsaymayan T² istatistiğinin **permütasyon testiyle** verilmeli; Pillai izi yanında raporlanır.
- Ön denemede H₀ reddediliyor (permütasyon p ≈ 0,0005; Pillai = 0,30, p < 0,001).
- Ardından Holm düzeltmeli tek değişkenli testlerle farkın kaynağına bakılır. İlk bakışta fark konut göstergelerinde ve mevduatta; şube ve ATM'de belirgin değil.
- **Dikkat:** 81 il örneklem değil, ülkenin tamamı. p-değerinin nasıl yorumlandığı raporda bir cümleyle açıklanmalı.

### 5. Ayırma analizi
**Soru:** Göstergeler büyükşehir statüsünü ne ölçüde ayırıyor?
- Sınıf: büyükşehir statüsü, analizden önce belirli. Bağımsız değişkenler: altı gösterge; nüfus yok.
- `MASS::lda`, birini dışarıda bırakan çapraz doğrulama (`CV = TRUE`).
- Karışıklık matrisi, her sınıfın doğru sınıflandırılma oranı ve genel doğruluk verilir.
- **Ön deneme (eşit önsel):** Diğer illerin %75'i (38/51), büyükşehirlerin %57'si (17/30) doğru sınıflanıyor.
- **Dikkat:** Herkese "büyükşehir değil" demek bile %63 doğruluk verir; genel doğruluk bununla karşılaştırılmalı. Kovaryanslar eşit olmadığı için karesel ayırma (QDA) da denenir; ön denemede LDA'dan iyi değildi.
- **Yasak:** Küme etiketleri burada sınıf ya da bağımsız doğrulama olarak kullanılmaz. Küme × büyükşehir tablosu yalnız betimsel verilebilir.

## Raporda soru–cevap eşlemesi

| Soru | Yanıtlayan bölüm |
|---|---|
| İller nasıl gruplanıyor? | Kümeleme ve küme profilleri |
| Göstergeler hangi boyutlarda toplanıyor? | TBA ve faktör analizi |
| Büyükşehirler farklı mı? (H₀) | Grup karşılaştırması |
| Göstergeler büyükşehri tanıyor mu? | Ayırma analizi |
