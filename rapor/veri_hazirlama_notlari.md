# Veri hazırlama notları

Raporun "Veri ve veri hazırlama" bölümü ve sunum için. Buradaki tablolar [R/01_veri_hazirlama.R](../R/01_veri_hazirlama.R) çıktısından alındı; başka yerden gelen sayılar ayrıca belirtildi.

## Kısa özet (hocaya anlatırken)

> 81 ilin verisini aldık ve eksik ya da tekrarlı kayıt olmadığını kontrol ettik. İller çok farklı büyüklükte olduğu için şube, ATM, mevduat ve satışı nüfusa, yabancıya satışı da toplam satışa oranladık. Mevduat, fiyat, satış ve yabancı payında birkaç il çok uçta kaldığı için log dönüşümü uyguladık. Sınıf değişkeni olarak büyükşehir statüsünü analizden önce belirledik ve bu statüyle doğrudan ilişkili olan nüfusu modele almadık.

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

İki grup neredeyse hiç örtüşmüyor. Nüfusu modele koysaydık sınıfı, onu tanımlayan değişkenle tahmin etmiş olurduk.

## Adım 3: Oranlar

**Ne yaptık?**

| Gösterge | Hesap | Neden bu payda? |
|---|---|---|
| `sube_100b` | şube ÷ nüfus × 100.000 | Kişi başına hizmete erişimi ölçer |
| `atm_100b` | ATM ÷ nüfus × 100.000 | Aynı |
| `mevduat_kb` | mevduat (milyon TL) × 1.000.000 ÷ nüfus | Kişi başı TL verir |
| `fiyat` | olduğu gibi | Zaten m² başına |
| `satis_1000` | satış ÷ nüfus × 1.000 | Piyasanın hareketliliğini il büyüklüğünden ayırır |
| `yabanci_pay` | yabancıya satış ÷ toplam satış × 100 | Soru "satışların ne kadarı yabancıya?" |

**Neden?** Ham sayılar il büyüklüğünü ölçer. Örnek:

| İl | Şube | 100 bin kişiye şube |
|---|---|---|
| İstanbul | 2.399 | 15,2 |
| Artvin | 30 | 17,9 |
| Şanlıurfa | 77 | 3,4 |

Yabancı satışında da benzer durum var: sayıca İstanbul önde (9.720), payda Antalya (%7,7; İstanbul %2,8).

100.000 ya da 1.000 ile çarpmak yalnız okumayı kolaylaştırır, analiz sonucunu değiştirmez.

## Adım 4: Log dönüşümü

**Ne yaptık?** Beş göstergeye `log`, yabancı payına `log1p` uyguladık.

**Neden?** Kullanacağımız yöntemler ortalama, korelasyon ve uzaklığa dayanıyor; bunlar uç değerlerden kolay etkilenir. Kişi başı mevduat örneği:

| İl | TL | log |
|---|---|---|
| Siirt (en düşük) | 20.546 | 9,93 |
| Gaziantep (ortanca) | 90.789 | 11,42 |
| İstanbul (en yüksek) | 552.163 | 13,22 |

TL olarak İstanbul ortancadan Siirt'e göre 6,6 kat uzak; log'da uzaklıklar 1,81 ve 1,49, yani birbirine yakın. İllerin sıralaması değişmez.

**Neden `log1p`?** 13 ilde yabancı payı sıfır ve log(0) tanımsız. `log1p(x) = log(1 + x)` sıfırı sıfır olarak bırakır.

**İşe yaradı mı?** Çarpıklık 0'a yaklaştıkça dağılım simetrikleşir:

| Gösterge | Önce | Sonra |
|---|---|---|
| Şube | 0,11 | −0,63 |
| ATM | 0,87 | −0,37 |
| Mevduat | 3,41 | −0,20 |
| Fiyat | 2,38 | 0,98 |
| Satış | 1,78 | −0,31 |
| Yabancı payı | 4,87 | 2,92 |

- Mevduat, fiyat ve satışta belirgin iyileşme var.
- Yabancı payı azalsa da hâlâ çarpık. Bu yüzden H₀ testinde normallik varsaymayan permütasyon testi kullanılacak.
- **Şubede log iyileştirme sağlamıyor**, çarpıklığı biraz artırıyor. Bütün göstergeler aynı ölçekte (oransal fark) yorumlansın diye yine de log aldık.

**Şube log'suz kalsaydı?** Ayrı bir ön denemede baktık (bu koddan değil; 9. görevde kodla yeniden üretilecek): H₀ sonucu, ilk iki bileşenin açıkladığı varyans (yaklaşık %80–81) ve ikili kümeleme değişmiyor. Üçlü kümelemede 11 il farklı kümeye geçiyor, ayırma analizinde doğru sınıflanan büyükşehir sayısı 17'den 20'ye çıkıyor.

## Adım 5: Kaydetme

`veri/analiz.csv` hem özgün hem log'lu değerleri içerir. **Hesaplarda log'lu**, **tablo ve yorumlarda özgün** değerler (TL, %, adet) kullanılacak.

Standartlaştırma bu dosyada yapılmadı; gereken analizde (TBA, kümeleme) kendi kodunda `scale()` ile yapılacak.

## Raporda belirtilecek sınırlılıklar

- Şube, ATM ve mevduat 2024, nüfus 2025 yılına ait.
- Satış verisi konut ve işyerini birlikte içeriyor.
- Konut fiyatı Mayıs 2025 ortalaması; diğer göstergeler yıllık.

## Gelebilecek sorular

- **Uç illeri neden silmediniz?** Veri hatası değiller; Antalya, Muğla, Yalova ve İstanbul gerçek ve önemli iller. Silmek yerine etkilerini log ile azalttık, 9. görevde onlarsız sonuçlara da bakacağız.
- **GSYH, istihdam, taşıt ve döviz bürosu neden yok?** Araştırma sorusu banka hizmetlerine erişim ve konut piyasasıyla ilgili. İlk üçü bu kapsama girmiyor; döviz bürosu 14 ilde sıfır ve 2026 verisi.
- **Mevduatı neden eklediniz?** Finansal erişimi şube ve ATM'den farklı bir yönden ölçüyor. Ön denemede KMO'yu 0,72'den 0,82'ye çıkardı.
