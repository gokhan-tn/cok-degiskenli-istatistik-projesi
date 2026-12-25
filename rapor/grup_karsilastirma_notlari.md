# Grup karşılaştırması notları (H₀ testi)

Tabloları ve grafiği [R/06_grup_karsilastirma.R](../R/06_grup_karsilastirma.R) üretir. Başka yerden gelen sayılar ayrıca belirtildi.

## Kısa özet (hocaya anlatırken)

> Büyükşehirlerin ve diğer illerin ortalama vektörleri eşit değil: H₀ reddedildi (7 finans ve konut göstergesiyle permütasyon p = 0,0005; 10 göstergeyle p = 0,0007). Kovaryanslar eşit olmadığı ve veri normal dağılmadığı için eşit kovaryans varsaymayan T² testini permütasyonla yaptık. Tek tek bakınca belirgin fark konut tarafında: yabancı payı ve satış. Kişi başına şube ve ATM'de anlamlı fark yok.

## 1. Hipotezler

- **H₀:** Büyükşehirlerin (30) ve diğer illerin (51) ortalama vektörleri eşittir.
- **H₁:** Ortalama vektörler eşit değildir.
- Anlamlılık düzeyi: 0,05.
- Sınıf, büyükşehir statüsüdür ve analizden önce bellidir. Küme etiketlerini kullanmadık.

Testi iki kez yaptık: H₀'da adı geçen **finansal erişim ve konut göstergeleriyle (7)** ve **10 göstergenin tamamıyla**.

## 2. Varsayımlar

| Varsayım | 10 gösterge | 7 gösterge | Sonuç |
|---|---|---|---|
| Normallik, büyükşehir (Mardia çarpıklık / basıklık) | 0,524 / 0,264 | 0,144 / 0,918 | Reddedilmedi |
| Normallik, diğer iller (Mardia çarpıklık / basıklık) | <0,001 / <0,001 | <0,001 / <0,001 | **Bozuluyor** |
| Eşit kovaryans (Box M) | <0,001 | <0,001 | **Bozuluyor** |

Klasik Hotelling T² ve MANOVA iki varsayımı da ister. Bu yüzden ana test olarak onları kullanmadık. Box M normallikten sapmaya duyarlıdır; sonucunu bu kayıtla yorumlayın.

## 3. Ana test

**Eşit kovaryans varsaymayan T²:** İki grubun ortalama farkını, her grubun kendi kovaryansıyla ölçer.

**Permütasyon:** Büyükşehir etiketlerini 9.999 kez rastgele dağıttık ve T²'yi her seferinde yeniden hesapladık. p değeri, rastgele dağıtımlarda gerçek sonuç kadar büyük T² çıkma oranıdır. Normal dağılım gerektirmez.

| Gösterge seti | T² | Permütasyon p | Pillai izi | F (sd) | MANOVA p |
|---|---|---|---|---|---|
| 7 (finans + konut) | 39,86 | **0,0005** | 0,317 | 4,83 (7; 73) | 0,0002 |
| 10 (hepsi) | 43,09 | **0,0007** | 0,333 | 3,49 (10; 70) | 0,0009 |

**Karar:** H₀ iki sette de reddedilir. Klasik MANOVA (Pillai) da aynı sonuca varıyor. Pillai 0,317: iki grup arasındaki ayrım, göstergelerin en iyi ayıran birleşimindeki değişkenliğin yaklaşık üçte biri. Fark var ama gruplar büyük ölçüde iç içe.

## 4. Fark nereden geliyor?

![Etki büyüklükleri](../cikti/grup_etki.png)

| Gösterge | Büyükşehir (ortanca) | Diğer (ortanca) | Fark (d) | Holm p |
|---|---|---|---|---|
| **Yabancı payı (%)** | 0,12 | 0,04 | 0,88 | **0,038** |
| Konut fiyatı (TL/m²) | 27.786 | 23.135 | 0,71 | 0,065 |
| **Satış (1000 kişiye)** | 22,3 | 19,1 | 0,64 | **0,041** |
| Mevduat (TL/kişi) | 116.699 | 85.159 | 0,61 | 0,116 |
| GSYH (TL/kişi) | 396.238 | 351.134 | 0,52 | 0,298 |
| Taşıt (1000 kişiye) | 391 | 349 | 0,31 | 0,919 |
| ATM (100 bin kişiye) | 51,8 | 46,5 | 0,30 | 0,919 |
| Döviz bürosu (100 bin kişiye) | 0,42 | 0,40 | 0,22 | 1,000 |
| İstihdam (%) | 49,5 | 47,9 | 0,16 | 1,000 |
| Şube (100 bin kişiye) | 9,3 | 9,9 | 0,04 | 1,000 |

- **Welch t testi** kullandık, çünkü eşit varyans istemez. d, ortalama farkın standart sapma cinsinden büyüklüğüdür; 0,2 küçük, 0,5 orta, 0,8 büyük sayılır.
- **Holm düzeltmesi:** 10 test birden yapınca rastlantıyla anlamlı sonuç çıkma olasılığı artar. Holm bunu düzeltir.
- **Konut fiyatı sınırda.** 10 testlik düzeltmede 0,065; yalnız H₀'daki 7 göstergeyle düzeltince 0,040. Raporda ikisini de yazın, "kesin fark var" demeyin.
- Normal dağılım istemeyen Mann-Whitney testi de yabancı payı (0,005) ve satışı (0,035) anlamlı buldu. Mevduat 0,050 ile tam sınırda.

**Dikkat çeken sonuç:** Fark en çok konut piyasasında. Kişi başına şube ve ATM'de anlamlı fark bulmadık. Bu "erişim eşittir" demek değildir; yalnız bu veriyle fark gösteremedik.

## 5. Sınırlılıklar

- **81 il örneklem değil, ülkenin tamamı.** p değerini "bu fark, büyükşehir etiketi illere rastgele dağıtılsaydı ortaya çıkar mıydı?" sorusunun cevabı olarak yorumlayın.
- **Neden-sonuç gösterilmez.** "Büyükşehir olmak fiyatı artırıyor" denemez.
- **Uç iller tek tek sonuçları etkiliyor.** Ayrı bir kontrolde (bu koddan değil) 7 uç il çıkarılınca H₀ yine reddedildi (p = 0,0003 ve 0,0009). Ama Holm'dan sonra hiçbir gösterge tek başına anlamlı kalmadı (yabancı payı 0,069; satış 0,118). Genel fark sağlam, "hangi gösterge" sorusunun cevabı daha zayıf. 9. görevde kodla yeniden üretilecek.

## Gelebilecek sorular

- **Neden doğrudan MANOVA değil?** Normallik ve eşit kovaryans varsayımları bozuldu, gruplar da eşit büyüklükte değil (30'a 51). MANOVA sonucunu yine de yanında verdik; karar değişmiyor.
- **Permütasyon testi kovaryanslar farklıyken geçerli mi?** Kovaryans farkını hesaba katan T² ile yaklaşık geçerli. Ayrı bir benzetimde (bu koddan değil), fark yokken test %4,5–4,7 oranında yanlış alarm verdi; hedef %5. Ağır kuyruklu veriyle yaptığımız daha zorlu denemede oran %7–9'a çıktı, ama p = 0,0005 sınırdan çok uzak.
- **Genel test çok güçlüyken neden tek tek az gösterge anlamlı?** Çok değişkenli test göstergeler arasındaki ilişkiyi de kullanır. Tek tek küçük görünen farklar birlikte belirgin olabilir. Holm düzeltmesi de tek testleri sıkılaştırır.
- **Tohum değişirse p değişir mi?** Biraz. İki başka tohumla p, 7 göstergede 0,0002–0,0003, 10 göstergede 0,0008–0,0010 çıktı. Karar aynı.
