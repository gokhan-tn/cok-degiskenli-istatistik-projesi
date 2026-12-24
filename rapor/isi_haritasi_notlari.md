# Isı haritası notları

Grafikleri [R/02a_isi_haritasi.R](../R/02a_isi_haritasi.R) üretir. Her ikisi de modelde kullanılan 10 değişkenle (yedisi log'lu) çizildi.

## 1. Göstergeler arası korelasyon

![Korelasyon ısı haritası](../cikti/isi_haritasi_korelasyon.png)

- Bütün korelasyonlar pozitif: göstergeler aynı yönde hareket ediyor.
- En güçlü ilişkiler ATM–şube (0,84), ATM–mevduat (0,84) ve mevduat–GSYH (0,82).
- Yabancı payının en güçlü ilişkisi döviz bürosuyla (0,58); şube, istihdam ve taşıtla ilişkisi zayıf (yaklaşık 0,3).
- **Neden önemli?** Birlikte hareket eden gösterge grupları olması, temel bileşenler ve faktör analizi yapmayı anlamlı kılıyor.
- Korelasyon neden–sonuç göstermez.

## 2. 81 il × 10 gösterge

![İller ısı haritası](../cikti/isi_haritasi_iller.png)

- Renkler standart puandır: 0 il ortalaması, +1 ortalamanın bir standart sapma üstü. Birimler farklı olduğu için standartlaştırma gerekti.
- İller 10 standart puanın basit ortalamasına göre sıralandı. Bu yalnız görsel bir sıradır, analiz sonucu değildir.
- Renk ±2,5'te sınırlı; 810 hücrenin 20'si bu sınırı aşıyor. En ucu Antalya'nın yabancı payı (5,0).
- Alt sıralardaki doğu ve güneydoğu illeri özellikle finansal erişim ve ekonomik yapıda ortalamanın altında.
- Bazı illerin profili karışık: Yalova satış ve yabancı payında çok yüksek, şubede düşük; Artvin şube ve istihdamda yüksek, satışta düşük. Tek bir skor bu farkları göstermez.
