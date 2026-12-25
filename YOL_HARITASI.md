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

**3. Nüfus dışındaki 10 göstergenin tamamı kullanılıyor.**

| Boyut | Göstergeler |
|---|---|
| Finansal erişim (4) | şube, ATM, kişi başı mevduat, döviz bürosu |
| Konut piyasası (3) | m² fiyatı, satış, yabancı payı |
| Ekonomik yapı (3) | kişi başı GSYH, istihdam oranı, taşıt |

- İlk planda yalnız altı gösterge vardı; grup 10 göstergeyi kullanmaya karar verdi. KMO 0,82'den 0,86'ya çıktı.
- Ekonomik yapı göstergeleri proje başlığında geçmiyor. Raporda "iki boyutu açıklamaya yardımcı ekonomik göstergeler" olarak tanıtılmalı.
- Ödevdeki H₀ yalnız finansal erişim ve konut göstergelerinden söz ediyor. Bu yüzden grup karşılaştırması hem 10 göstergeyle hem ödevdeki 7 göstergeyle yapılıp ikisi de raporlanacak.

**4. Log yalnız işe yaradığı yerde uygulanıyor.** Kural: log çarpıklığı sıfıra yaklaştırıyorsa uygula. Yedi göstergede yaklaştırıyor; şube, istihdam ve taşıtta yaklaştırmadığı için bunlar özgün haliyle kalıyor. Döviz bürosu ve yabancı payında sıfırlar olduğu için `log1p` kullanılıyor.

**5. Standartlaştırıyoruz.** Birimler farklı (TL, %, adet). Standartlaştırmazsak varyansı büyük değişken sonucu belirler.

**6. Uç iller silinmiyor.** Antalya, Muğla, Yalova ve İstanbul gerçek gözlemler. Analiz bir de onlarsız yapılıp fark raporlanır.

## Yöntemler

### 1. Temel bileşenler analizi
**Soru:** Kaç bileşen yeterli, neyi gösteriyorlar?
- Korelasyon matrisi üzerinden `prcomp(scale. = TRUE)`.
- Bileşen sayısı için özdeğer, yamaç grafiği, birikimli varyans ve paralel analiz birlikte değerlendirilir.
- **Ön deneme:** Özdeğerler 6,09 / 1,14 / 0,79. İlk bileşen varyansın %61'ini, ilk ikisi %72'sini, ilk üçü %80'ini açıklıyor.
- **Dikkat:** Kaiser ölçütü iki, Joliffe (0,7) üç, paralel analiz tek bileşen diyor. İki bileşen tutulursa gerekçesi açık yazılmalı. Birinci bileşende bütün göstergeler yüksek (genel gelişmişlik); ikincisinde yabancı payı ve döviz bürosu öne çıkıyor.

### 2. Faktör analizi
**Soru:** Hangi göstergeler ortak faktör oluşturuyor?
- Önce KMO ve Bartlett, sonra temel eksen faktörleştirme (`psych::fa`, `fm = "pa"`) ve varimax.
- Bir ve iki faktörlü çözümler karşılaştırılır; yükler ve ortak varyanslar (h²) verilir.
- **Ön deneme:** KMO 0,86, Bartlett p < 0,001. Birinci faktör ATM, şube, mevduat, istihdam, taşıt ve GSYH'de; ikinci faktör yabancı payı (0,86) ve döviz bürosunda (0,62) yüksek. Konut fiyatı iki faktöre de yükleniyor (0,60 ve 0,52). Yük eşiği derste kullanılan 0,40.
- **Dikkat:** Satışın ortak varyansı düşük (0,35), yani faktörler onu zayıf açıklıyor. Normallik sağlanmadığı için en çok olabilirlik yerine temel eksen seçildi; en çok olabilirlik kontrol olarak çalıştırıldı ve aynı faktörleri verdi.

### 3. Kümeleme
**Soru:** Hangi iller birbirine benziyor, kümelerin özelliği ne?
- Standartlaştırılmış 10 gösterge, Öklid uzaklığı, Ward (`ward.D2`); k-ortalamalar ile karşılaştırma.
- Küme sayısı için dendrogram, dirsek grafiği ve ortalama silüet (k = 2–6).
- Her küme için büyüklük, iller, özgün birimlerle ortalama/medyan ve silüet verilir.
- **Ön deneme:** k-ortalamalarda silüet k = 2 için 0,31, k = 3 için 0,29; sonra düşüyor. Ward'da 0,39 ve 0,25. Üç kümede (15 / 47 / 19 il) k-ortalamalar yorumlanabilir bir tablo veriyor: çoğu doğu ve güneydoğuda olan iller, orta grup, ağırlıkla batıdaki büyük kent ve turizm illeri.
- **Dikkat:** 0,3 civarı zayıf bir ayrışmadır. "İller net gruplara ayrılıyor" denmemeli. İki yöntem bazı illeri farklı kümeye koyuyor; bu iller belirtilmeli.

### 4. Grup karşılaştırması (H₀ testi)
**Soru:** Büyükşehir olan (30) ve olmayan (51) illerin ortalama vektörleri farklı mı?
- Varsayımlar: çok değişkenli normallik (Mardia), kovaryans eşitliği (Box M), uç değerler.
- İki grup olduğu için temel test Hotelling T²; iki grupta tek yönlü MANOVA ile eşdeğerdir.
- **Ön deneme:** Box M kovaryans eşitliğini reddediyor ve yabancı payı normal değil. Bu yüzden ana sonuç eşit kovaryans varsaymayan T² istatistiğinin **permütasyon testiyle** verilmeli; Pillai izi yanında raporlanır.
- Test iki kez yapılır: 10 göstergeyle ve ödevdeki H₀'a birebir uyan 7 göstergeyle (finansal erişim + konut).
- Ön denemede H₀ ikisinde de reddediliyor (10 gösterge: permütasyon p ≈ 0,001, Pillai = 0,33; 7 gösterge: p ≈ 0,0003, Pillai = 0,32).
- Ardından Holm düzeltmeli tek değişkenli testlerle farkın kaynağına bakılır. İlk bakışta fark satış ve yabancı payında (düzeltilmiş p ≈ 0,04); konut fiyatı sınırda (0,065). Finansal erişim ve ekonomik yapı göstergelerinde tek tek anlamlı fark yok.
- **Dikkat:** 81 il örneklem değil, ülkenin tamamı. p-değerinin nasıl yorumlandığı raporda bir cümleyle açıklanmalı.

### 5. Ayırma analizi
**Soru:** Göstergeler büyükşehir statüsünü ne ölçüde ayırıyor?
- Sınıf: büyükşehir statüsü, analizden önce belirli. Bağımsız değişkenler: 10 gösterge; nüfus yok.
- `MASS::lda`, birini dışarıda bırakan çapraz doğrulama (`CV = TRUE`).
- Karışıklık matrisi, her sınıfın doğru sınıflandırılma oranı ve genel doğruluk verilir.
- **Ön deneme (eşit önsel):** Diğer illerin %73'ü (37/51), büyükşehirlerin %67'si (20/30) doğru sınıflanıyor.
- **Dikkat:** ATM diğer göstergelerle yüksek ilişkili (VIF yaklaşık 9). Ayırıcı katsayılar tek tek yorumlanırken temkinli olunmalı; yapı matrisi (korelasyonlar) da verilmeli.
- **Dikkat:** Herkese "büyükşehir değil" demek bile %63 doğruluk verir; genel doğruluk bununla karşılaştırılmalı. Kovaryanslar eşit olmadığı için karesel ayırma (QDA) da denenir; ön denemede LDA'dan iyi değildi.
- **Yasak:** Küme etiketleri burada sınıf ya da bağımsız doğrulama olarak kullanılmaz. Küme × büyükşehir tablosu yalnız betimsel verilebilir.

## Raporda soru–cevap eşlemesi

| Soru | Yanıtlayan bölüm |
|---|---|
| İller nasıl gruplanıyor? | Kümeleme ve küme profilleri |
| Göstergeler hangi boyutlarda toplanıyor? | TBA ve faktör analizi |
| Büyükşehirler farklı mı? (H₀) | Grup karşılaştırması |
| Göstergeler büyükşehri tanıyor mu? | Ayırma analizi |
