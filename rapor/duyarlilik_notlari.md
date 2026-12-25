# Duyarlılık notları

Tabloları ve grafiği [R/08_duyarlilik.R](../R/08_duyarlilik.R) üretir. Başka yerden gelen sayılar ayrıca belirtildi.

## Kısa özet (hocaya anlatırken)

> Bütün analizleri beş kurulumla yaptık: ana analiz, 4 il olmadan, 7 uç il olmadan, 7 göstergeyle ve log dönüşümü olmadan. H₀ hepsinde reddedildi (p en çok 0,0013) ve düşük erişimli 15 il hep aynı kümede kaldı. Buna karşılık yüksek kümenin büyüklüğü ve hangi göstergenin tek başına anlamlı olduğu kuruluma göre değişiyor.

## 1. Neyi değiştirdik, neden?

| Kurulum | Ne değişti? | Hangi soruya cevap? |
|---|---|---|
| 4 il yok | Antalya, Muğla, Yalova, İstanbul çıkarıldı | Sonucu birkaç turizm ve büyük kent ili mi belirliyor? |
| 7 uç il yok | 2. görevde bulunan 7 uç il çıkarıldı (Artvin, Hakkari, Şırnak da) | İstatistiksel uç değerler sonucu bozuyor mu? |
| 7 gösterge | GSYH, istihdam, taşıt çıkarıldı | Sonuç ekonomik yapı göstergelerine mi bağlı? |
| Log yok | Bütün göstergeler özgün haliyle | Log dönüşümü sonucu değiştiriyor mu? |

## 2. Sonuçlar

![Duyarlılık](../cikti/duyarlilik.png)

| | Ana analiz | 4 il yok | 7 uç il yok | 7 gösterge | Log yok |
|---|---|---|---|---|---|
| İl sayısı | 81 | 77 | 74 | 81 | 81 |
| KMO | 0,86 | 0,86 | 0,86 | 0,84 | 0,78 |
| Bileşen sayısı (Kaiser) | 2 | 2 | 2 | 1 | 2 |
| İlk iki bileşen | %72,4 | %67,5 | %67,6 | %75,8 | %68,6 |
| Silüet, 2 / 3 küme | 0,31 / 0,29 | 0,37 / 0,27 | 0,30 / 0,26 | 0,31 / 0,35 | 0,29 / 0,32 |
| Kümeler (düşük/orta/yüksek) | 15/47/19 | 15/42/20 | 13/43/18 | 20/52/9 | 22/54/5 |
| Kümesi değişmeyen il | – | 72/77 | 71/74 | 66/81 | 60/81 |
| **H₀ (permütasyon p)** | **0,0007** | **0,0004** | **0,0007** | **0,0005** | **0,0013** |
| LDA: diğer, doğru | 37/51 | 36/50 | 35/47 | 38/51 | 38/51 |
| LDA: büyükşehir, doğru | 20/30 | 16/27 | 16/27 | 22/30 | 18/30 |
| LDA dengeli doğruluk | %69,6 | %65,6 | %66,9 | %73,9 | %67,3 |

## 3. Sağlam olan sonuçlar

- **H₀ her kurulumda reddediliyor.** Büyükşehirlerle diğer illerin farkı seçimlerimizden kaynaklanmıyor.
- **Düşük küme çok sağlam.** Çıkarılmayan illerin hepsi her kurulumda yine düşük kümede.
- **Yüksek kümenin çekirdeği sabit.** Ankara, Antalya, İstanbul, Muğla ve Yalova, veride kaldıkları her kurulumda yüksek kümede.
- **Ayırma analizi benzer.** Dengeli doğruluk %66–74 arasında, hep rastlantının (%50) üstünde.
- **Hiçbir il düşükten yükseğe ya da yüksekten düşüğe geçmiyor.** Değişiklikler yalnız komşu kümeler arasında.

## 4. Seçimlere bağlı olan sonuçlar

Raporun sınırlılıklar bölümüne yazın:

- **Yüksek kümenin sınırı oynak.** Ana analizde 19 il; 7 göstergeyle 9'a, log olmadan 5'e iniyor. Bursa, Kocaeli, Eskişehir, Sakarya, Tekirdağ, Balıkesir, Bolu, Çanakkale, Edirne ve Kırklareli iki kurulumda da orta kümeye geçiyor. Silüetin yüksek kümeyi en zayıf bulmasıyla uyumlu.
- **Hangi gösterge tek başına anlamlı?** Kuruluma göre değişiyor:

| Holm p | Ana analiz | 4 il yok | 7 uç il yok | 7 gösterge | Log yok |
|---|---|---|---|---|---|
| Yabancı payı | **0,038** | 0,054 | 0,069 | **0,027** | 0,166 |
| Satış | **0,041** | **0,036** | 0,118 | **0,027** | 0,137 |
| Konut fiyatı | 0,065 | 0,318 | 0,524 | **0,040** | 0,126 |

"İki grup birlikte bakınca farklı" sonucu sağlam. "Fark şu göstergeden geliyor" sonucu daha zayıf.

- **İkinci faktör zayıf.** Birinci faktör 7 uç il olmadan neredeyse aynı kalıyor. İkinci faktörde yabancı payı 0,86'dan 0,61'e, döviz bürosu 0,62'den 0,42'ye iniyor; satış 0,45'ten 0,57'ye çıkıyor. 7 göstergeyle iki faktörlü çözüm geçersiz (bir ortak varyans 1'i aşıyor); bu durumda tek boyut yeterli.

## 5. Neden yine de ana analizi seçtik?

- **Log:** Çarpıklığı azaltıyor, KMO'yu yükseltiyor (0,78'e karşı 0,86). Log olmadan silüet biraz daha yüksek (0,32), ama yüksek küme 5 ile iniyor ve geri kalan 76 il hakkında daha az şey söylüyor.
- **10 gösterge:** Ders yönergesi en az 10 sayısal değişken istiyor. 7 gösterge biraz daha iyi tahmin yapsa da (%73,9), kararımızı sonuca bakarak değiştirmedik.
- **Uç iller:** Hata değil, gerçek iller. Çıkarınca ana sonuçlar değişmiyor, bu yüzden veride tuttuk.

## Gelebilecek sorular

- **Sonuçlar değişiyorsa hangisine güvenelim?** Her kurulumda aynı kalanlara: H₀'ın reddi, düşük küme, yüksek kümenin çekirdeği. Diğerlerini "kuruluma bağlı" diye yazın.
- **Kurulumlar arasında en iyisini neden seçmediniz?** Sonuca bakıp en güzel görüneni seçmek yanlı olur. Ana analizi gerekçeleriyle seçtik, diğerlerini kontrol için verdik.
