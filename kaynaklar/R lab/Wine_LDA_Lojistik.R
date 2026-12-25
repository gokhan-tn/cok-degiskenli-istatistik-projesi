# 0. Sporcu ornegi: NHL ve EPL
# Boy ve kilodan sporcunun ligini tahmin edecegiz.
# Ilk uygulama icin asagidaki fonksiyonu ve sonundaki cagriyi calistirin.

sporcu_ornegi <- function(
    nhl_dosya = "https://users.stat.ufl.edu/~winner/data/nhl_ht_wt.csv",
    epl_dosya = "https://users.stat.ufl.edu/~winner/data/epl_2015_ht_wt.csv") {
  set.seed(1357)
  nhl <- read.csv(nhl_dosya)[, c("Height", "Weight")]
  nhl$Height <- nhl$Height + (0.5 - runif(nrow(nhl)))
  nhl_indeks <- sample(seq_len(nrow(nhl)), 200)
  epl <- read.csv(epl_dosya)[, c("Height", "Weight")]
  epl$Height <- epl$Height + (0.5 - runif(nrow(epl)))
  epl_indeks <- sample(seq_len(nrow(epl)), 200)
  # Kaynaktaki gibi yuvarlanmis boy olcumlerine kucuk bir rassal fark ekliyoruz.
  nhl$Lig <- "NHL"
  epl$Lig <- "EPL"
  egitim <- rbind(nhl[nhl_indeks, ], epl[epl_indeks, ])
  test <- rbind(nhl[-nhl_indeks, ], epl[-epl_indeks, ])
  print(table(egitim$Lig))
  print(table(test$Lig))

  # Iki grubun boy ve kilo ortalamalarini ve ortak kovaryansi bulalim.
  x1 <- nhl[nhl_indeks, c("Height", "Weight")]
  x2 <- epl[epl_indeks, c("Height", "Weight")]
  ort1 <- colMeans(x1)
  ort2 <- colMeans(x2)
  S <- ((nrow(x1) - 1) * cov(x1) + (nrow(x2) - 1) * cov(x2)) /
    (nrow(x1) + nrow(x2) - 2)
  print(rbind(NHL = ort1, EPL = ort2))
  print(S)

  # Fisher skoru a[1] * boy + a[2] * kilo.
  # Esit onsel ve esit hata maliyetiyle esik, iki grubun skor ortasidir.
  a <- solve(S, ort1 - ort2)
  esik <- sum(a * (ort1 + ort2) / 2)
  print(a)
  print(esik)

  plot(egitim$Height, egitim$Weight, pch = 19,
       col = ifelse(egitim$Lig == "NHL", 1, 2),
       xlab = "Height (in)", ylab = "Weight (lb)", main = "NHL ve EPL")
  abline(a = esik / a[2], b = -a[1] / a[2], lwd = 2)
  legend("topleft", c("NHL", "EPL"), col = 1:2, pch = 19, bty = "n")

  # Ayni kurali once modeli kurdugumuz oyunculara uyguluyoruz.
  skor <- a[1] * egitim$Height + a[2] * egitim$Weight
  tahmin <- ifelse(skor >= esik, "NHL", "EPL")
  tablo <- table(Gercek = egitim$Lig,
                 Tahmin = factor(tahmin, levels = c("EPL", "NHL")))
  print(tablo)
  aper <- (tablo[1, 2] + tablo[2, 1]) / sum(tablo)

  # Yeni oyuncular icin a ve esik ayni kalir; model tekrar kurulmaz.
  skor_test <- a[1] * test$Height + a[2] * test$Weight
  tahmin_test <- ifelse(skor_test >= esik, "NHL", "EPL")
  tablo_test <- table(Gercek = test$Lig,
                      Tahmin = factor(tahmin_test, levels = c("EPL", "NHL")))
  print(tablo_test)
  test_hatasi <- (tablo_test[1, 2] + tablo_test[2, 1]) / sum(tablo_test)
  print(round(100 * c(APER = aper, Test_hatasi = test_hatasi), 2))
  # APER egitimdeki, test hatasi ayrilan oyunculardaki yanlis atama yuzdesi.
}

# Internet varsa bu satirin basindaki # isaretini kaldirin:
# sporcu_ornegi()
# CSV dosyalari bilgisayardaysa:
# sporcu_ornegi("nhl_ht_wt.csv", "epl_2015_ht_wt.csv")

# Wine: UCI Wine Recognition, sinif 1 ve 2, iki olcum.
# Amacimiz alkol ve renk olcumunden sarabin sinifini tahmin etmek.
wine <- read.csv(text = "Type,Alcohol,Color
1,14.23,5.64
1,13.2,4.38
1,13.16,5.68
1,14.37,7.8
1,13.24,4.32
1,14.2,6.75
1,14.39,5.25
1,14.06,5.05
1,14.83,5.2
1,13.86,7.22
1,14.1,5.75
1,14.12,5
1,13.75,5.6
1,14.75,5.4
1,14.38,7.5
1,13.63,7.3
1,14.3,6.2
1,13.83,6.6
1,14.19,8.7
1,13.64,5.1
1,14.06,5.65
1,12.93,4.5
1,13.71,3.8
1,12.85,3.93
1,13.5,3.52
1,13.05,3.58
1,13.39,4.8
1,13.3,3.95
1,13.87,4.5
1,14.02,4.7
1,13.73,5.7
1,13.58,6.9
1,13.68,3.84
1,13.76,5.4
1,13.51,4.2
1,13.48,5.1
1,13.28,4.6
1,13.05,4.25
1,13.07,3.7
1,14.22,5.1
1,13.56,6.13
1,13.41,4.28
1,13.88,5.43
1,13.24,4.36
1,13.05,5.04
1,14.21,5.24
1,14.38,4.9
1,13.9,6.1
1,14.1,6.2
1,13.94,8.9
1,13.05,7.2
1,13.83,5.6
1,13.82,7.05
1,13.77,6.3
1,13.74,5.85
1,13.56,6.25
1,14.22,6.38
1,13.29,6
1,13.72,6.8
2,12.37,1.95
2,12.33,3.27
2,12.64,5.75
2,13.67,3.8
2,12.37,4.45
2,12.17,2.95
2,12.37,4.6
2,13.11,5.3
2,12.37,4.68
2,13.34,3.17
2,12.21,2.85
2,12.29,3.05
2,13.86,3.38
2,13.49,3.74
2,12.99,3.35
2,11.96,3.21
2,11.66,3.8
2,13.03,4.6
2,11.84,2.65
2,12.33,3.4
2,12.7,2.57
2,12,2.5
2,12.72,3.9
2,12.08,2.2
2,13.05,4.8
2,11.84,3.05
2,12.67,2.62
2,12.16,2.45
2,11.65,2.6
2,11.64,2.8
2,12.08,1.74
2,12.08,2.4
2,12,3.6
2,12.69,3.05
2,12.29,2.15
2,11.62,3.25
2,12.47,2.6
2,11.81,2.5
2,12.29,2.9
2,12.37,4.5
2,12.29,2.3
2,12.08,3.3
2,12.6,2.45
2,12.34,2.8
2,11.82,2.06
2,12.51,2.94
2,12.42,2.7
2,12.25,3.4
2,12.72,3.3
2,12.22,2.7
2,11.61,2.65
2,11.46,2.9
2,12.52,2
2,11.76,3.8
2,11.41,3.08
2,12.08,2.9
2,11.03,1.9
2,11.82,1.95
2,12.42,2.06
2,12.77,3.4
2,12,1.28
2,11.45,3.25
2,11.56,6
2,12.42,2.08
2,13.05,2.6
2,11.87,2.8
2,12.07,2.76
2,12.43,3.94
2,11.79,3
2,12.37,2.12
2,12.04,2.6
")
test_indeks <- c(5, 6, 11, 22, 29, 31, 36, 37, 42, 43, 45, 49, 51, 55, 59, 63, 64, 65, 70, 72, 77, 83, 84, 91, 92, 100, 106, 110, 111, 112, 120, 127, 129)

# Type sinif etiketidir. 97 sarapla modeli kurup kalan 33 sarapta deneyecegiz.
wine$Type <- factor(wine$Type)
egitim <- wine[-test_indeks, ]
test <- wine[test_indeks, ]

# 1. LDA ve QDA
print(table(egitim$Type))
print(table(test$Type))
# plot(x, y): Alcohol yatay, Color dikey eksendir.
# as.integer(egitim$Type) gruplara 1 ve 2 renk kodlarini verir.
plot(egitim$Alcohol, egitim$Color, col = as.integer(egitim$Type), pch = 19,
     xlab = "Alcohol", ylab = "Color")
legend("topleft", c("Type 1", "Type 2"), col = 1:2, pch = 19)

# Alkol ve renk birlikte normal mi? Her sinifa ayri bakiyoruz.
gruplar <- split(egitim[, c("Alcohol", "Color")], egitim$Type)
print(lapply(gruplar, colMeans))
# Mardia coklu normallik testi: H0 = grup ici cok degiskenli normal dagilim.
mardia <- function(x) {
  x <- scale(as.matrix(x), center = TRUE, scale = FALSE)
  n <- nrow(x)
  p <- ncol(x)
  S <- crossprod(x) / n
  D <- x %*% solve(S) %*% t(x)

  carpiklik <- n * mean(D^3) / 6
  if (n < 20) {
    duzeltme <- (p + 1) * (n + 1) * (n + 3) /
      (n * ((n + 1) * (p + 1) - 6))
    carpiklik <- carpiklik * duzeltme
  }
  basiklik <- (mean(diag(D)^2) - p * (p + 2)) /
    sqrt(8 * p * (p + 2) / n)

  data.frame(
    Test = c("Carpiklik", "Basiklik"),
    Istatistik = c(carpiklik, basiklik),
    p.value = c(pchisq(carpiklik, df = p * (p + 1) * (p + 2) / 6,
                       lower.tail = FALSE),
                2 * pnorm(-abs(basiklik)))
  )
}
print(mardia(gruplar[["1"]]))
print(mardia(gruplar[["2"]]))
# %5 duzeyinde sinif 1 icin normalligi reddedemedik.
# Sinif 2 icin hem carpiklik hem basiklik sapmaya isaret ediyor.

# cov(): Kosegende varyanslar, diger hucrelerde kovaryanslar var.
# Color varyansi 1. grupta 1.77, 2. grupta 0.84.
S1 <- cov(gruplar[["1"]])
S2 <- cov(gruplar[["2"]])
print(S1)
print(S2)

# LDA icin birlestirilmis kovaryans.
# LDA, agirliklari n - 1 olan tek bir kovaryans matrisi kullanir.
# Matrislerin farkli gorunmesi tek basina QDA secimi icin yeterli degil.
n1 <- nrow(gruplar[["1"]])
n2 <- nrow(gruplar[["2"]])
S_ortak <- ((n1 - 1) * S1 + (n2 - 1) * S2) / (n1 + n2 - 2)
print(S_ortak)
# Box M, iki grubun kovaryans matrislerinin esit olup olmadigini test eder.
# Wine: p yaklasik 0.055. %5 duzeyinde esitligi reddedemiyoruz.
# Grup ici normallikten sapma oldugu icin sonucu temkinli yorumlayin.
# heplots kuruluysa asagidaki satiri calistirin:
# print(heplots::boxM(egitim[, c("Alcohol", "Color")], egitim$Type))

# mahalanobis(): Grup merkezi ve kovaryansiyla kareli uzakliklari verir.
# qchisq(): Iki olcum oldugu icin df = 2. Noktalarin dogruya yakinligini
# her grup icin ayri incele. Sinif 2 icin sag uctaki noktalar dogrunun ustunde.
# Bu saraplar merkezden normal modelin beklediginden daha uzakta.
for (i in names(gruplar)) {
  grup <- gruplar[[i]]
  d2 <- mahalanobis(grup, colMeans(grup), cov(grup))
  plot(qchisq(ppoints(nrow(grup)), df = 2), sort(d2),
       main = paste("Type", i), xlab = "Ki-kare kantilleri",
       ylab = "Mahalanobis uzakliginin karesi")
  abline(0, 1, lty = 2)
}

# LDA kuralini egitimde kuruyoruz. Type, tahmin edecegimiz sinif.
# prior verilmediginde onseller egitim oranlaridir: 44/97 ve 53/97.
lda_model <- MASS::lda(Type ~ Alcohol + Color, data = egitim)
print(lda_model)
# Model ciktisinda grup ortalamalarini ve LD1 katsayilarini okuyun.
lda_sonuc <- predict(lda_model, newdata = test)
# newdata = test: Kural yeni gozlemlere uygulanir.
# posterior: Her satir bir gozlem, sutunlar grup olasiliklari.
# x: LD1 skoru. class: Tahmin edilen sinif.
# Ilk test sarabinda sinif 2 olasiligi 0.247, tahmin sinif 1.
print(head(lda_sonuc$posterior))
print(head(lda_sonuc$class))
print(head(lda_sonuc$x))

# Iki sinifta posterior 0.50 karar esiginin LD1 eksenindeki karsiligi.
# LDA ciktisi bu skoru dogrudan yazdirmaz. Once grup merkezlerini LD1'e tasiyoruz.
ld1_merkez <- predict(lda_model, newdata = as.data.frame(lda_model$means))$x[, 1]
# MASS::lda skorunda ortak grup ici varyans 1'dir.
# Bayes: posterior odds = yogunluk orani * onsel oran.
# Log alinca onsel oran log(prior[2] / prior[1]) olarak eklenir.
# Posterior olasiliklar esitse log-odds = 0; buradan LD1 esigini buluruz.
# Onseller esit olsaydi esik iki LD1 merkezinin ortasinda olurdu.
ld1_esik <- mean(ld1_merkez) -
  log(lda_model$prior[2] / lda_model$prior[1]) / diff(ld1_merkez)
print(round(ld1_esik, 3))  # Wine: -0.214. Bu eksende ust taraf sinif 2.

print(table(Gercek = test$Type, Tahmin = lda_sonuc$class))

# QDA: iki grup icin ayri kovaryans.
# qda(): Ayni model formulu, her grup icin kendi kovaryans matrisi.
# Ikisi de testte 28/33 dogru. QDA bu bolmede dogrulugu artirmadi.
qda_model <- MASS::qda(Type ~ Alcohol + Color, data = egitim)
qda_sonuc <- predict(qda_model, newdata = test)
print(head(qda_sonuc$posterior))
print(head(qda_sonuc$class))
print(table(Gercek = test$Type, Tahmin = qda_sonuc$class))

# Karar siniri: P(Type = 2 | X) = 0.50 olan noktalar.
alkol <- seq(min(egitim$Alcohol), max(egitim$Alcohol), length.out = 100)
renk <- seq(min(egitim$Color), max(egitim$Color), length.out = 100)
# expand.grid(): Alkol ve renk degerlerinin tum ikililerini olusturur.
noktalar <- expand.grid(Alcohol = alkol, Color = renk)

eski <- par(mfrow = c(1, 2), mar = c(4, 4, 2, 1))
p2_lda <- predict(lda_model, newdata = noktalar)$posterior[, "2"]
plot(egitim$Alcohol, egitim$Color, col = as.integer(egitim$Type), pch = 19,
     xlab = "Alcohol", ylab = "Color", main = "LDA")
contour(alkol, renk, matrix(p2_lda, nrow = length(alkol)),
        levels = 0.5, drawlabels = FALSE, add = TRUE, lwd = 2)
legend("topleft", c("Type 1", "Type 2"), col = 1:2, pch = 19, bty = "n")

p2_qda <- predict(qda_model, newdata = noktalar)$posterior[, "2"]
plot(egitim$Alcohol, egitim$Color, col = as.integer(egitim$Type), pch = 19,
     xlab = "Alcohol", ylab = "Color", main = "QDA")
contour(alkol, renk, matrix(p2_qda, nrow = length(alkol)),
        levels = 0.5, drawlabels = FALSE, add = TRUE, lwd = 2)
legend("topleft", c("Type 1", "Type 2"), col = 1:2, pch = 19, bty = "n")
par(eski)

# 2. Lojistik regresyon
# Lojistikte 2. sinifa 1, 1. sinifa 0 verdim.
# Alkol ve renk olcumlerinin normal dagilmasi gerekmiyor.
# Tahmin etmek istedigimiz p, sarabin 2. sinifa ait olma olasiligi.
# Model, dogrudan p yerine log(p / (1 - p)) degerini alkol ve renkle aciklar.
# Olasiligi gormek icin predict() icinde type = "response" yaziyoruz.
egitim$Y <- as.integer(egitim$Type == "2")
lojistik <- glm(Y ~ Alcohol + Color, data = egitim, family = binomial())
# Estimate log-odds katsayisi. Pr(>|z|) katsayinin sifir testi.
# Odds = p / (1 - p). Burada p, sinif 2 olasiligi.
# exp(beta) diger olcum sabitken bir birim artis icin odds carpanidir.
print(summary(lojistik))
print(exp(coef(lojistik)[-1]))
# Alcohol: OR 0.00383. Renk sabitken alkol 1 birim yuksekse odds %99.6 daha dusuk.
# Alkol farki 0.10 birimse odds carpanini ayrica hesaplayalim.
print(exp(0.10 * coef(lojistik)["Alcohol"]))
# Sonuc yaklasik 0.573: odds %42.7 daha dusuk. Bu bir olasilik farki degil.
# Color: OR 0.375. Alkol sabitken renk 1 birim yuksekse tahmini odds %62.5 daha dusuk.
# summary ciktisinda Color icin p-degeri 0.375. Alkol modeldeyken
# rengin katsayisini %5 duzeyinde sifirdan farkli bulmadik.

# OR > 1 ise tahmini olasilik artar, ama (OR - 1) * 100 odds degisimidir.
# Baslangic olasiligi ilk sarabin modelden gelen olasiligidir.
# Onsel olasilik ise olcumlere bakmadan onceki sinif oranidir.
# Alkolu 13'te sabit tutup renk yogunlugunu 4'ten 5'e cikaralim.
iki_sarap <- data.frame(Alcohol = c(13, 13), Color = c(4, 5))
p_sarap <- predict(lojistik, newdata = iki_sarap, type = "response")
print(round(p_sarap, 3))

# Ilk sarabin olasiligindan odds'u bulalim. Renk 1 birim artinca
# bunu renk icin hesapladigimiz odds oraniyla carpiyoruz.
odds_ilk <- p_sarap[1] / (1 - p_sarap[1])
odds_ikinci <- odds_ilk * exp(coef(lojistik)["Color"])
print(round(odds_ikinci / (1 + odds_ikinci), 3))

# 3. Model kontrolu: egitim verisi
# Iki degiskenin ortak katkisi.
bos <- glm(Y ~ 1, data = egitim, family = binomial())
# test = "Chisq": Iki modeli olabilirlik orani testiyle karsilastirir.
# p-degeri kucukse iki olcumu eklemek, sadece sabit terim kullanmaya
# gore egitim verisindeki uyumu iyilestiriyor.
print(anova(bos, lojistik, test = "Chisq"))

# Logit dogrusalligina bak: karesel terimler uyumu iyilestiriyor mu?
# I(): Karesel terimi formulde aritmetik olarak hesaplar.
# p yaklasik 0.39: Bu iki karesel terim icin belirgin ek katki yok.
egri <- update(lojistik, . ~ . + I(Alcohol^2) + I(Color^2))
print(anova(lojistik, egri, test = "Chisq"))
print(lojistik$converged)

# 4. Test verisinde siniflandirma performansi.
# type = "response": Type 2 icin tahmin edilen olasilik.
p_lojistik <- predict(lojistik, newdata = test, type = "response")
p_lda <- lda_sonuc$posterior[, "2"]
p_qda <- qda_sonuc$posterior[, "2"]
print(head(data.frame(Gercek = test$Type, LDA = p_lda, QDA = p_qda,
                Lojistik = p_lojistik, row.names = NULL)))

# Ayni karar esigini uc modelde de kullan.
sinifla <- function(olasilik, esik) {
  factor(ifelse(olasilik >= esik, "2", "1"), levels = c("1", "2"))
}
matris_lda <- table(Gercek = test$Type, Tahmin = sinifla(p_lda, 0.50))
matris_qda <- table(Gercek = test$Type, Tahmin = sinifla(p_qda, 0.50))
matris_lojistik <- table(Gercek = test$Type, Tahmin = sinifla(p_lojistik, 0.50))
print(matris_lda)
print(matris_qda)
print(matris_lojistik)

# Pozitif sinif Type 2. Satir gercek sinif, sutun tahmin.
# Duyarlilik: Gercek 2'lerin kacini 2 bulduk?
# Ozgulluk: Gercek 1'lerin kacini 1 bulduk?
olculer <- function(m) {
  c(Dogruluk = sum(diag(m)) / sum(m),
    Duyarlilik = m["2", "2"] / sum(m["2", ]),
    Ozgulluk = m["1", "1"] / sum(m["1", ]))
}
print(round(rbind(LDA = olculer(matris_lda),
            QDA = olculer(matris_qda),
            Lojistik = olculer(matris_lojistik)), 3))

# APER: Ayni egitim gozlemlerine kurdugumuz kurali geri uyguluyoruz.
eg_lda <- predict(lda_model, newdata = egitim)$class
eg_qda <- predict(qda_model, newdata = egitim)$class
eg_log <- sinifla(predict(lojistik, newdata = egitim, type = "response"), 0.50)

tablo_eg_lda <- table(Gercek = egitim$Type,
                      Tahmin = factor(eg_lda, levels = c("1", "2")))
tablo_eg_qda <- table(Gercek = egitim$Type,
                      Tahmin = factor(eg_qda, levels = c("1", "2")))
tablo_eg_log <- table(Gercek = egitim$Type, Tahmin = eg_log)
print(tablo_eg_lda)
print(tablo_eg_qda)
print(tablo_eg_log)

# APER icin egitim tablosuna bakin. LDA'da [1, 2] hucresinde 4,
# [2, 1] hucresinde 3 var. APER = (4 + 3) / 97.
# Test hatasinda ayni hesabi test tablosundan yapacagiz.
hata_orani <- function(tablo) {
  (tablo[1, 2] + tablo[2, 1]) / sum(tablo)
}
aper <- c(LDA = hata_orani(tablo_eg_lda),
          QDA = hata_orani(tablo_eg_qda),
          Lojistik = hata_orani(tablo_eg_log))
test_hatasi <- c(LDA = hata_orani(matris_lda),
                 QDA = hata_orani(matris_qda),
                 Lojistik = hata_orani(matris_lojistik))
print(round(100 * rbind(APER = aper, Test_hatasi = test_hatasi), 2))

# Esik 0.30 ders icin onceden secilmis bir gosterim degeridir.
# Amac, esik dusunce duyarlilik ve ozgullugun nasil degistigini gormek.
# Bu deger test verisinden veya gercek maliyetlerden tahmin edilmedi.
# Uygulamada esik maliyetle ya da dogrulama verisinde bir hedefle belirlenir.
matris_030 <- table(Gercek = test$Type,
                    Tahmin = sinifla(p_lojistik, 0.30))
print(matris_030)
print(round(rbind(Esik_050 = olculer(matris_lojistik),
            Esik_030 = olculer(matris_030)), 3))
