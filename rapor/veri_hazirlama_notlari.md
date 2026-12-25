# Veri hazırlama notları

Raporun "Veri ve veri hazırlama" bölümü ve sunum için. Buradaki tablolar [R/01_veri_hazirlama.R](../R/01_veri_hazirlama.R) çıktısından alındı; başka yerden gelen sayılar ayrıca belirtildi.

## Kısa özet (hocaya anlatırken)

> 81 ilin verisini aldık ve eksik ya da tekrarlı kayıt olmadığını kontrol ettik. Nüfus dışındaki 10 göstergenin tamamını kullandık. İller çok farklı büyüklükte olduğu için şube, ATM, mevduat, döviz bürosu, satış ve taşıtı nüfusa, yabancıya satışı da toplam satışa oranladık. Birkaç ilin çok uçta kaldığı yedi göstergeye, çarpıklığı azalttığı için log dönüşümü uyguladık. Sınıf değişkeni olarak büyükşehir statüsünü analizden önce belirledik ve bu statüyle doğrudan ilişkili olan nüfusu modele almadık.

## Adım 1: Veriyi okuma ve kontrol

**Ne yaptık?** 81 il olduğunu, eksik değer ve tekrarlanan il bulunmadığını, böleceğimiz nüfus ve satış değerlerinin sıfır olmadığını, yabancıya satışın toplam satışı aşmadığını kontrol ettik.

**Neden?** Bu hataların biri bile sonraki bütün analizleri bozar. Kod, koşullardan biri sağlanmazsa durur.

## Adım 2: Büyükşehir değişkeni

**Ne yaptık?** 30 büyükşehre 1, diğer 51 ile 0 verdik.

**Neden büyükşehir?** H₀ bu iki grubu karşılaştırıyor. Statü yasayla belirli olduğu için sınıfı analizden önce, sonuçlardan bağımsız olarak biliyoruz.

**Nüfus neden modelde yok?** Büyükşehir statüsü nüfusla yakından ilişkili:

| Grup | İl sayısı | En küçük nüfus | En büyük nüfus |
|---|---|---|---|
| Diğer | 51 | 82.836 | 751.808 |
| Büyükşehir | 30 | 736.877 | 15.754.053 |

İki grup neredeyse hiç örtüşmüyor. Nüfusu modele koysaydık sınıfı, onu tanımlayan değişkenle tahmin etmiş olurduk. Nüfusu yalnız oranları hesaplarken kullandık.

## Adım 3: 10 gösterge ve oranlar

**Hangi göstergeler?** Finansal erişim (şube, ATM, mevduat, döviz bürosu) ve konut piyasası (fiyat, satış, yabancı payı) araştırma sorusunun kendisi. GSYH, istihdam ve taşıt ise illerin ekonomik yapısını gösteriyor; grupların neden oluştuğunu açıklamaya yardımcı oluyor.

**Ne yaptık?**

| Gösterge | Hesap | Neden bu payda? |
|---|---|---|
| `sube_100b` | şube ÷ nüfus × 100.000 | Kişi başına hizmete erişimi ölçer |
| `atm_100b` | ATM ÷ nüfus × 100.000 | Aynı |
| `mevduat_kb` | mevduat (milyon TL) × 1.000.000 ÷ nüfus | Kişi başı TL verir |
| `doviz_100b` | döviz bürosu ÷ nüfus × 100.000 | Kişi başına hizmete erişimi ölçer |
| `fiyat` | olduğu gibi | Zaten m² başına |
| `satis_1000` | satış ÷ nüfus × 1.000 | Piyasanın hareketliliğini il büyüklüğünden ayırır |
| `yabanci_pay` | yabancıya satış ÷ toplam satış × 100 | Soru "satışların ne kadarı yabancıya?" |
| `gsyh_kb` | olduğu gibi | Zaten kişi başı |
| `istihdam` | olduğu gibi | Zaten yüzde |
| `tasit_1000` | taşıt ÷ nüfus × 1.000 | Araç sahipliğini il büyüklüğünden ayırır |

**Neden?** Ham sayılar il büyüklüğünü ölçer. Örnek:

| İl | Şube | 100 bin kişiye şube |
|---|---|---|
| İstanbul | 2.399 | 15,2 |
| Artvin | 30 | 17,9 |
| Şanlıurfa | 77 | 3,4 |

Yabancı satışında da benzer durum var: sayıca İstanbul önde (9.720), payda Antalya (%7,7; İstanbul %2,8).

100.000 ya da 1.000 ile çarpmak yalnız okumayı kolaylaştırır, analiz sonucunu değiştirmez.

## Adım 4: Log dönüşümü

**Ne yaptık?** Şu kuralı uyguladık: log, çarpıklığı sıfıra yaklaştırıyorsa kullan, yoksa göstergeyi özgün bırak. Sonuçta yedi gösterge log'lu, üçü özgün kaldı.

**Neden?** Kullanacağımız yöntemler ortalama, korelasyon ve uzaklığa dayanıyor; bunlar uç değerlerden kolay etkilenir. Kişi başı mevduat örneği:

| İl | TL | log |
|---|---|---|
| Siirt (en düşük) | 20.546 | 9,93 |
| Gaziantep (ortanca) | 90.789 | 11,42 |
| İstanbul (en yüksek) | 552.163 | 13,22 |

TL olarak İstanbul ortancadan Siirt'e göre 6,6 kat uzak; log'da uzaklıklar 1,81 ve 1,49, yani birbirine yakın. İllerin sıralaması değişmez.

**Neden bazı göstergelerde `log1p`?** Yabancı payı 13, döviz bürosu 14 ilde sıfır ve log(0) tanımsız. `log1p(x) = log(1 + x)` sıfırı sıfır olarak bırakır.

**Karar tablosu.** Çarpıklık 0'a yaklaştıkça dağılım simetrikleşir:

| Gösterge | Özgün | Log'lu | Karar |
|---|---|---|---|
| Şube | 0,11 | −0,63 | özgün |
| ATM | 0,87 | −0,37 | log |
| Mevduat | 3,41 | −0,20 | log |
| Döviz bürosu | 2,11 | 1,08 | log |
| Fiyat | 2,38 | 0,98 | log |
| Satış | 1,78 | −0,31 | log |
| Yabancı payı | 4,87 | 2,92 | log |
| GSYH | 1,29 | 0,22 | log |
| İstihdam | −0,63 | −0,95 | özgün |
| Taşıt | −0,23 | −1,34 | özgün |

- Şube, istihdam ve taşıt zaten dengeli; log onları bozuyor.
- Yabancı payı ve döviz bürosu log'dan sonra da çarpık. Bu yüzden H₀ testinde normallik varsaymayan permütasyon testi kullanılacak.

**Log almasaydık ne olurdu?** Karşılaştırdık (uç il satırı ayrı bir ön denemeden, diğerleri [R/08_duyarlilik.R](../R/08_duyarlilik.R) kodundan):

| | Log'lu | Log'suz |
|---|---|---|
| KMO | 0,86 | 0,78 |
| İlk iki bileşenin açıkladığı varyans | %72 | %69 |
| Çok değişkenli uç il | 1 (Antalya) | 5 (Antalya, Artvin, İstanbul, Muğla, Yalova) |
| Üçlü kümeleme (k-ortalamalar) | 15 / 47 / 19 il | 22 / 54 / 5 il |
| Üçlü kümelemede silüet | 0,29 | 0,32 |
| Doğru sınıflanan büyükşehir | 20/30 | 18/30 |
| H₀ | reddediliyor | reddediliyor |

Log'suz halde Ankara, Antalya, İstanbul, Muğla ve Yalova ayrı bir küme oluyor, kalan 76 il iki kümeye kalıyor. Silüet biraz daha yüksek olsa da araştırma sorumuz bütün illerin nasıl gruplandığı olduğu için **ana analizde log'lu değerleri kullanmaya karar verdik**.

## Adım 5: Kaydetme

`veri/analiz.csv` 10 göstergenin özgün hallerini ve yedi log'lu sütunu içerir. **Hesaplarda** şu 10 sütun kullanılacak:

`sube_100b`, `log_atm`, `log_mevduat`, `log_doviz`, `log_fiyat`, `log_satis`, `log_yabanci`, `log_gsyh`, `istihdam`, `tasit_1000`

**Tablo ve yorumlarda** özgün değerler (TL, %, adet) verilecek.

Standartlaştırma bu dosyada yapılmadı; gereken analizde (TBA, kümeleme) kendi kodunda `scale()` ile yapılacak.

## Raporda belirtilecek sınırlılıklar

- Şube, ATM, mevduat ve GSYH 2024; döviz bürosu 2026; nüfus ve diğer göstergeler 2025 yılına ait.
- Satış verisi konut ve işyerini birlikte içeriyor.
- Konut fiyatı Mayıs 2025 ortalaması, yıllık değer değil.

## Gelebilecek sorular

- **Uç illeri neden silmediniz?** Veri hatası değiller; Antalya, Muğla, Yalova ve İstanbul gerçek ve önemli iller. Silmek yerine etkilerini log ile azalttık, onlarsız sonuçlara da baktık: [duyarlılık notları](duyarlilik_notlari.md).
- **Başlık finansal erişim ve konut; GSYH, istihdam ve taşıt neden var?** İllerin ekonomik yapısını temsil ediyorlar ve grupları yorumlamaya yardım ediyorlar. H₀'ı ayrıca yalnız finansal erişim ve konut göstergeleriyle (7 gösterge) de test ediyoruz.
- **Neden log aldınız?** Log'suz da denedik. H₀ sonucu değişmedi, ama kümeler birkaç uç ilin etkisinde kaldı. Bu yüzden ana analizde log'lu değerleri kullandık.
- **Neden bütün göstergelere log almadınız?** Log'u alışkanlıkla değil, çarpıklığı azalttığı yerde kullandık. Karar tablosu bunu gösteriyor.
- **10 değişken 81 il için fazla değil mi?** Değişken başına yaklaşık 8 il düşüyor. Ön denemede KMO 0,86 çıktı, yani veri faktör analizine uygun (KMO 5. görevde kodla yeniden hesaplanacak).
