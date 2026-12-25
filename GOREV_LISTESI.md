# Görev listesi

"Sorumlu" sütununu grup olarak doldurun. Gerekçeler [YOL_HARITASI.md](YOL_HARITASI.md), değişken tanımları [VERI_SOZLUGU.md](VERI_SOZLUGU.md) içinde.

| No | Görev | Önce bitmesi gereken | Çıktı | Sorumlu | Durum |
|---|---|---|---|---|---|
| 1 | Kaynak ve birim kontrolü | – | Güncel `VERI_SOZLUGU.md` | | ☑ |
| 2 | Veri hazırlama | 1 | `R/01_veri_hazirlama.R`, `veri/analiz.csv` | | ☑ |
| 3 | Betimsel analiz | 2 | `R/02_betimsel.R`, `R/02a_isi_haritasi.R` | | ☑ |
| 4 | Temel bileşenler analizi | 2 | `R/03_tba.R` | | ☑ |
| 5 | Faktör analizi | 2 | `R/04_faktor.R` | | ☑ |
| 6 | Kümeleme | 2 | `R/05_kumeleme.R` | | ☐ |
| 7 | Grup karşılaştırması | 2 | `R/06_grup_karsilastirma.R` | | ☐ |
| 8 | Ayırma analizi | 2 | `R/07_ayirma_analizi.R` | | ☐ |
| 9 | Duyarlılık kontrolleri | 4–8 | `R/08_duyarlilik.R` | | ☐ |
| 10 | Rapor | 3–9 | `rapor/` | | ☐ |
| 11 | Son kontrol | 10 | Temiz kurulumda çalışan kodlar | | ☐ |

Görev 2 bitince 3–8 aynı anda yürüyebilir.

## Ayrıntılar

### 1. Kaynak ve birim kontrolü
- [x] GSYH kişi başı TL, mevduat milyon TL: doğrulandı
- [x] Yalova'nın satış sayısı (18.683) doğrulandı
- [x] Karar: satışta konut ve işyeri birlikte kullanılacak
- [x] Karar: bütün oranlarda 2025 nüfusu kullanılacak
- [x] Konut fiyatının kaynağı: Ekonomist dergisi

### 2. Veri hazırlama
- [x] `veri/ham_veri.csv` dosyasını oku (`read.csv(..., fileEncoding = "UTF-8")`), 81 il ve eksik değer kontrolü yap
- [x] `buyuksehir` değişkenini ekle; 30 büyükşehir, 51 diğer il çıktığını doğrula
- [x] 10 göstergeyi hesapla; log dönüşümünü çarpıklığı azalttığı yedi göstergeye uygula
- [x] Özgün ve dönüştürülmüş değerleri `veri/analiz.csv` olarak kaydet

### 3. Betimsel analiz
- [x] Ortalama, medyan, standart sapma, en küçük, en büyük ve çarpıklık tablosu
- [x] Dönüşüm öncesi ve sonrası histogramlar
- [x] Korelasyon matrisi ve ısı haritaları (`R/02a_isi_haritasi.R`)
- [x] Büyükşehir ve diğer iller için kutu grafikleri
- [x] Mahalanobis uzaklığıyla uç iller

### 4. Temel bileşenler analizi
- [x] Standartlaştırmanın yapıldığını ve nedenini yaz
- [x] Özdeğer, açıklanan ve birikimli varyans tablosu
- [x] Yamaç grafiği ve paralel analiz
- [x] Bileşen sayısını gerekçelendir, öne çıkan yükleri yorumla
- [x] İl adlarıyla biplot

### 5. Faktör analizi
- [x] KMO (genel ve değişken bazında) ve Bartlett testi
- [x] Bir ve iki faktörlü çözümü karşılaştır
- [x] Çıkarma yöntemini (temel eksen) ve döndürmeyi (varimax) yaz
- [x] Yük ve ortak varyans tablosu; 1'i aşan ortak varyans olmadığını kontrol et
- [x] Faktörleri adlandır, iki faktöre yüklenen konut fiyatını yorumla

### 6. Kümeleme
- [ ] Değişkenleri, Öklid uzaklığını ve Ward yöntemini yaz
- [ ] Dendrogram, dirsek ve silüet grafikleri; küme sayısının gerekçesi
- [ ] k-ortalamalar ile karşılaştır, farklı kümeye düşen illeri listele
- [ ] Küme büyüklükleri, il listeleri ve özgün birimlerle profil tablosu
- [ ] Silüet değerini ve negatif silüetli illeri yorumla

### 7. Grup karşılaştırması
- [ ] H₀, H₁ ve anlamlılık düzeyini (0,05) yaz
- [ ] Normallik ve Box M sonuçları
- [ ] Eşit kovaryans varsaymayan T² ile permütasyon testi (`set.seed`, en az 9.999 tekrar)
- [ ] Testi 10 göstergeyle ve ödevdeki H₀'a uyan 7 göstergeyle (finansal erişim + konut) ayrı ayrı yap
- [ ] MANOVA (Pillai izi) sonucunu yanında ver
- [ ] Holm düzeltmeli tek değişkenli testler ve etki büyüklükleri

### 8. Ayırma analizi
- [ ] Sınıfın nasıl belirlendiğini ve büyüklüklerini (30/51) yaz
- [ ] Nüfusun ve ham sayıların modelde olmadığını kontrol et
- [ ] Çapraz doğrulamalı karışıklık matrisi
- [ ] Her sınıfın doğru sınıflandırılma oranı; %63 taban oranıyla karşılaştırma
- [ ] Yanlış sınıflanan iller ve ayırıcı katsayıların yorumu
- [ ] QDA ile karşılaştırma

### 9. Duyarlılık kontrolleri
- [ ] Antalya, Muğla, Yalova ve İstanbul olmadan sonuçlar değişiyor mu?
- [ ] Ekonomik yapı göstergeleri olmadan (7 gösterge) sonuçlar
- [ ] Log dönüşümü yapılmadan sonuçlar

### 10. Rapor
- [ ] Giriş, veri, yöntem, bulgular, tartışma, sınırlılıklar, kaynakça
- [ ] Her göstergenin dönemi, birimi ve kaynağı
- [ ] Ders notundaki "Raporda gösterilecekler" maddelerinin tamamı
- [ ] Araştırma sorusuna ve H₀'a açık yanıt

### 11. Son kontrol
- [ ] Kodlar boş bir R oturumunda sırayla hatasız çalışıyor
- [ ] Rapordaki her sayı kod çıktısıyla aynı
- [ ] Küme etiketleri doğrulama için kullanılmamış

## Gerekli R paketleri

`MASS` ve `cluster` R ile birlikte gelir. Diğerleri:

```r
install.packages(c("readxl", "dplyr", "ggplot2", "ggrepel", "psych", "heplots", "factoextra", "corrplot"))
```
