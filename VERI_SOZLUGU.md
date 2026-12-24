# Veri sözlüğü

Ham veri [veri/ham_veri.csv](veri/ham_veri.csv) dosyasında; sütunlar aşağıdaki kısa adları taşır, değerler Excel ile aynıdır. 81 il ve 11 sayısal sütun var. Eksik değer ve tekrarlanan il yok.

## Ham sütunlar

| Excel başlığı | Kısa ad | Dönem | Birim | Kaynak |
|---|---|---|---|---|
| 2025 Nüfus | `nufus` | 2025 | kişi | [TÜİK](https://veriportali.tuik.gov.tr/tr/press/53899) |
| 2024 Gayri Safi Yurtiçi Hasıla | `gsyh_kb` | 2024 | TL/kişi | [TÜİK](https://veriportali.tuik.gov.tr/tr/press/53930) |
| Ort. satılık konut birim m² fiyatı | `fiyat` | Mayıs 2025 | TL/m² | [Ekonomist](https://www.ekonomist.com.tr/makale/konut-fiyatlari-enflasyonu-62018) |
| Toplam konut + işyeri satış adedi | `satis` | 2025 | adet | TÜİK veri tabanı |
| İstihdam oranı | `istihdam` | 2025 | % | [TÜİK](https://veriportali.tuik.gov.tr/tr/press/54059) |
| Motorlu kara taşıtı sayısı | `tasit` | 2025 | adet | [TÜİK](https://veriportali.tuik.gov.tr/tr/press/54047) |
| Döviz bürosu sayısı | `doviz` | 2026 | adet | [HMB](https://www.hmb.gov.tr/paydaslar-mski) |
| Yabancılara satılan konut + işyeri | `yabanci` | 2025 | adet | TÜİK veri tabanı |
| Banka şube sayısı | `sube` | 2024 | adet | [TBB](https://www.tbb.org.tr/istatistiki-raporlar/2024-yillik-illere-ve-bolgelere-gore-banka-sube-nufus-mevduat-ve-kredilerin) |
| Mevduat hacmi | `mevduat` | 2024 | milyon TL | TBB, aynı rapor |
| ATM sayısı | `atm` | 2024 | adet | TBB, aynı rapor |

## Analizde kullanılacak göstergeler

| Gösterge | Formül | Birim | Boyut |
|---|---|---|---|
| `sube_100b` | sube / nufus × 100.000 | 100 bin kişiye şube | Finansal erişim |
| `atm_100b` | atm / nufus × 100.000 | 100 bin kişiye ATM | Finansal erişim |
| `mevduat_kb` | mevduat × 1.000.000 / nufus | TL/kişi | Finansal erişim |
| `doviz_100b` | doviz / nufus × 100.000 | 100 bin kişiye döviz bürosu | Finansal erişim |
| `fiyat` | olduğu gibi | TL/m² | Konut piyasası |
| `satis_1000` | satis / nufus × 1.000 | 1000 kişiye satış | Konut piyasası |
| `yabanci_pay` | yabanci / satis × 100 | % | Konut piyasası |
| `gsyh_kb` | olduğu gibi | TL/kişi | Ekonomik yapı |
| `istihdam` | olduğu gibi | % | Ekonomik yapı |
| `tasit_1000` | tasit / nufus × 1.000 | 1000 kişiye taşıt | Ekonomik yapı |

Sınıf değişkeni `buyuksehir` (1/0) Excel'de yoktu, `R/01_veri_hazirlama.R` içinde eklendi.

Analizlerde kullanılacak 10 sütun (`veri/analiz.csv`): `sube_100b`, `log_atm`, `log_mevduat`, `log_doviz`, `log_fiyat`, `log_satis`, `log_yabanci`, `log_gsyh`, `istihdam`, `tasit_1000`.

30 büyükşehir:

> Adana, Ankara, Antalya, Aydın, Balıkesir, Bursa, Denizli, Diyarbakır, Erzurum, Eskişehir, Gaziantep, Hatay, İstanbul, İzmir, Kahramanmaraş, Kayseri, Kocaeli, Konya, Malatya, Manisa, Mardin, Mersin, Muğla, Ordu, Sakarya, Samsun, Şanlıurfa, Tekirdağ, Trabzon, Van

## Alınan kararlar ve raporda belirtilecekler

1. **Birimler.** GSYH kişi başı TL, mevduat milyon TL. Kaynaklar grup tarafından doğrulandı.
2. **Konut + işyeri.** Satış ve yabancıya satış sütunları konut ve işyerini birlikte içeriyor, böyle kullanılacak. Raporda "konut satışı" değil "konut ve işyeri satışı" yazılacak.
3. **Yalova.** 1000 kişiye 60 satışla açık ara birinci (medyan 20, ikinci Tekirdağ 39). 18.683 değeri grup tarafından doğrulandı; veri hatası değil, gerçek bir uç değer.
4. **Nüfus.** Bütün oranlarda 2025 nüfusu kullanılacak. Şube, ATM ve mevduat 2024, döviz bürosu 2026 yılına ait; bu fark raporda sınırlılık olarak yazılacak.
5. **Fiyat kaynağı.** [Ekonomist dergisi](https://www.ekonomist.com.tr/makale/konut-fiyatlari-enflasyonu-62018), 6–19 Temmuz 2025 sayısı. Değerler birinci ve ikinci el konutların ortalama m² satış fiyatı, dönem Mayıs 2025.
