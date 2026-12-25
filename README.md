# İllerin finansal erişim ve konut piyasası profilleri

İST 4037 Çok Değişkenli İstatistiksel Yöntemler dersi grup projesi.

- **Araştırma sorusu:** İller banka hizmetlerine erişim ve konut piyasası göstergeleri bakımından nasıl gruplanıyor?
- **H₀:** Finansal erişim ve konut piyasası göstergelerinin ortalama vektörleri, büyükşehir olan ve olmayan illerde eşittir.
- **H₁:** İki grubun ortalama vektörleri farklıdır.
- **Veri:** 81 il, 10 gösterge: finansal erişim (4), konut piyasası (3), ekonomik yapı (3). Nüfus yalnız oranları hesaplamak için kullanılıyor. Analizler R ile yapılacak.

## Belgeler

| Dosya | İçerik |
|---|---|
| [YOL_HARITASI.md](YOL_HARITASI.md) | Hangi yöntemi, hangi sırayla, neden uyguluyoruz |
| [GOREV_LISTESI.md](GOREV_LISTESI.md) | Görevler, bağımlılıklar, çıktılar ve bitti ölçütleri |
| [VERI_SOZLUGU.md](VERI_SOZLUGU.md) | Değişkenlerin dönemi, birimi, kaynağı ve alınan kararlar |
| [rapor/veri_hazirlama_notlari.md](rapor/veri_hazirlama_notlari.md) | Veri hazırlamada ne yaptık, neden yaptık |
| [rapor/isi_haritasi_notlari.md](rapor/isi_haritasi_notlari.md) | Isı haritaları ve yorumları |
| [rapor/betimsel_notlari.md](rapor/betimsel_notlari.md) | Betimsel analiz: tablolar, grafikler ve yorumları |
| [rapor/tba_notlari.md](rapor/tba_notlari.md) | Temel bileşenler: kaç bileşen, neyi gösteriyor |
| [rapor/faktor_notlari.md](rapor/faktor_notlari.md) | Faktör analizi: KMO, Bartlett, faktörler ve yorumu |
| [rapor/kumeleme_notlari.md](rapor/kumeleme_notlari.md) | Kümeleme: küme sayısı, profiller, silüet ve yorumu |
| [rapor/grup_karsilastirma_notlari.md](rapor/grup_karsilastirma_notlari.md) | H₀ testi: varsayımlar, permütasyon testi, farkın kaynağı |
| [rapor/ayirma_notlari.md](rapor/ayirma_notlari.md) | Ayırma analizi: karışıklık matrisi, ayırıcı göstergeler, yanlış sınıflanan iller |
| [rapor/duyarlilik_notlari.md](rapor/duyarlilik_notlari.md) | Duyarlılık: hangi sonuçlar sağlam, hangileri seçimlere bağlı |

**Durum:** Veri hazırlama, betimsel analiz, temel bileşenler, faktör ve kümeleme analizleri, grup karşılaştırması, ayırma analizi ve duyarlılık kontrolleri tamamlandı. Sırada rapor var. Analizler `veri/analiz.csv` dosyasını kullanacak.

## Kodları çalıştırma

1. Repoyu indirin ve `proje.Rproj` dosyasını RStudio ile açın.
2. `R/` klasöründeki dosyaları numara sırasıyla çalıştırın. Şu an hazır olan: [R/01_veri_hazirlama.R](R/01_veri_hazirlama.R), [R/02_betimsel.R](R/02_betimsel.R), [R/02a_isi_haritasi.R](R/02a_isi_haritasi.R), [R/03_tba.R](R/03_tba.R), [R/04_faktor.R](R/04_faktor.R), [R/05_kumeleme.R](R/05_kumeleme.R), [R/06_grup_karsilastirma.R](R/06_grup_karsilastirma.R), [R/07_ayirma_analizi.R](R/07_ayirma_analizi.R) ve [R/08_duyarlilik.R](R/08_duyarlilik.R) (ek paket gerekmez).

## Birlikte çalışma

1. [GOREV_LISTESI.md](GOREV_LISTESI.md) içinde bir görev seçin ve "Sorumlu" sütununa adınızı yazın.
2. Her görev için ayrı dal açın, örneğin `gorev-04-tba`.
3. Değişikliği pushlayıp pull request açın. Gruptan bir kişi baktıktan sonra `main` ile birleştirin.

Doğrudan dal açıp pushlamak için repo sahibinin sizi *collaborator* olarak eklemesi gerekir. Eklenmediyseniz repoyu fork'layıp pull request gönderebilirsiniz.

```bash
git clone https://github.com/gokhan-tn/cok-degiskenli-istatistik-projesi.git
```

## Planlanan klasör yapısı

```
veri/      ham veri ve analize hazır tablo
R/         01_veri_hazirlama.R ... 08_duyarlilik.R
cikti/     tablolar ve grafikler
rapor/     rapor
```
