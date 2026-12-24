# İllerin finansal erişim ve konut piyasası profilleri

İST 4037 Çok Değişkenli İstatistiksel Yöntemler dersi grup projesi.

- **Araştırma sorusu:** İller banka hizmetlerine erişim ve konut piyasası göstergeleri bakımından nasıl gruplanıyor?
- **H₀:** Finansal erişim ve konut piyasası göstergelerinin ortalama vektörleri, büyükşehir olan ve olmayan illerde eşittir.
- **H₁:** İki grubun ortalama vektörleri farklıdır.
- **Veri:** 81 il, 11 ham gösterge. Analizler R ile yapılacak.

## Belgeler

| Dosya | İçerik |
|---|---|
| [YOL_HARITASI.md](YOL_HARITASI.md) | Hangi yöntemi, hangi sırayla, neden uyguluyoruz |
| [GOREV_LISTESI.md](GOREV_LISTESI.md) | Görevler, bağımlılıklar, çıktılar ve bitti ölçütleri |
| [VERI_SOZLUGU.md](VERI_SOZLUGU.md) | Değişkenlerin dönemi, birimi, kaynağı ve kontrol edilecek noktalar |

**Durum:** Planlama aşaması. Ham veri [veri/ham_veri.csv](veri/ham_veri.csv) dosyasında. R kodları henüz eklenmedi.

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
