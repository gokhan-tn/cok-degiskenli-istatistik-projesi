# =====================================================================
# 07 - AYIRMA ANALİZİ
# Soru : Finansal erişim, konut ve ekonomi göstergeleri bir ilin
#        büyükşehir olup olmadığını ne kadar doğru tahmin ediyor?
# Girdi : veri/analiz.csv   (önce R/01_veri_hazirlama.R çalışmış olmalı)
# Çıktı : cikti/ayirma_performans.csv, cikti/ayirma_katsayilar.csv,
#         cikti/ayirma_iller.csv, cikti/ayirma_iller.png, cikti/ayirma_yapi.png
# Paket : MASS (R ile birlikte gelir, kurmak gerekmez)
# =====================================================================

library(MASS)

if (!file.exists("veri/analiz.csv")) {
  stop("veri/analiz.csv bulunamadı. Önce R/01_veri_hazirlama.R çalıştırın.")
}
analiz <- read.csv("veri/analiz.csv", fileEncoding = "UTF-8")
dir.create("cikti", showWarnings = FALSE)
options(scipen = 999)

adlar <- c(
  sube_100b = "Şube", log_atm = "ATM", log_mevduat = "Mevduat",
  log_doviz = "Döviz bürosu",
  log_fiyat = "Konut fiyatı", log_satis = "Satış", log_yabanci = "Yabancı payı",
  log_gsyh = "GSYH", istihdam = "İstihdam", tasit_1000 = "Taşıt"
)

# ---------------------------------------------------------------------
# ADIM 1: Sınıf ve göstergeler
# ---------------------------------------------------------------------
# Sınıf, analizden önce belli olan büyükşehir statüsü. Küme etiketi DEĞİL.
# Statü nüfusa bağlı olduğu için nüfus ve ham sayılar modele girmiyor.
sinif <- factor(analiz$buyuksehir, levels = c(0, 1), labels = c("Diğer", "Büyükşehir"))
stopifnot(!any(grepl("nufus", names(adlar))))
X <- as.data.frame(scale(analiz[names(adlar)]))
cat("Sınıf büyüklükleri:\n"); print(table(sinif))
taban <- max(table(sinif)) / length(sinif)
cat("Taban oranı (herkese 'Diğer' demek): %", round(100 * taban, 1), "\n", sep = "")

# Göstergeler birbirini ne kadar tekrar ediyor? (VIF, 10 üstü sorunlu)
vif <- diag(solve(cor(X)))

# ---------------------------------------------------------------------
# ADIM 2: Modeller
# ---------------------------------------------------------------------
# Eşit önsel (0,5 / 0,5): Diğer iller daha kalabalık olduğu için
# varsayılan önsel modeli "Diğer" demeye iter ve büyükşehirleri kaçırır.
onsel <- c(0.5, 0.5)
lda_m <- lda(X, sinif, prior = onsel)
qda_m <- qda(X, sinif, prior = onsel)

# Çapraz doğrulama (birini dışarıda bırak): Her il, kendisi olmadan
# kurulan modelle tahmin ediliyor. APER ise aynı veriyle ölçülen hatadır
# ve olduğundan iyi görünür.
lda_cv <- lda(X, sinif, prior = onsel, CV = TRUE)
qda_cv <- qda(X, sinif, prior = onsel, CV = TRUE)

# Lojistik regresyon: normallik istemeyen seçenek. Ağırlıklar iki sınıfa
# eşit önem verir. (Ağırlıklı binom modeli tam sayı uyarısı verir; zararsız.)
agirlik <- ifelse(sinif == "Büyükşehir", 0.5 / 30, 0.5 / 51) * 81
lojistik <- function(egitim, w) {
  suppressWarnings(glm(y ~ ., data = egitim, family = binomial, weights = w))
}
veri  <- data.frame(y = as.integer(sinif == "Büyükşehir"), X)
log_p <- predict(lojistik(veri, agirlik), type = "response")
log_p_cv <- sapply(seq_len(nrow(veri)), function(i)
  predict(lojistik(veri[-i, ], agirlik[-i]), veri[i, ], type = "response"))
sinifla <- function(p) factor(ifelse(p >= 0.5, "Büyükşehir", "Diğer"), levels(sinif))

olcum <- function(tahmin) {
  t <- table(sinif, tahmin)
  c(diger = t[1, 1] / sum(t[1, ]), buyuksehir = t[2, 2] / sum(t[2, ]),
    genel = sum(diag(t)) / sum(t),
    dengeli = mean(diag(t) / rowSums(t)))
}
performans <- data.frame(
  model = rep(c("LDA", "QDA", "Lojistik"), each = 2),
  olcum = rep(c("Aynı veri (1 - APER)", "Çapraz doğrulama"), 3),
  round(100 * rbind(
    olcum(predict(lda_m)$class), olcum(lda_cv$class),
    olcum(predict(qda_m)$class), olcum(qda_cv$class),
    olcum(sinifla(log_p)), olcum(sinifla(log_p_cv))), 1))
cat("\nDoğru sınıflama yüzdeleri\n"); print(performans, row.names = FALSE)
write.csv(performans, "cikti/ayirma_performans.csv", row.names = FALSE, fileEncoding = "UTF-8")

cat("\nLDA karışıklık matrisi (çapraz doğrulama)\n")
print(table(Gerçek = sinif, Tahmin = lda_cv$class))

# Rastlantıdan iyi mi? Etiketleri 999 kez karıştırıp aynı çapraz
# doğrulamayı yapıyoruz.
gercek <- olcum(lda_cv$class)[["dengeli"]]
set.seed(123)
rastgele <- replicate(999, {
  s <- sample(sinif)
  t <- table(s, lda(X, s, prior = onsel, CV = TRUE)$class)
  mean(diag(t) / rowSums(t))
})
cat("Dengeli doğruluk %", round(100 * gercek, 1), "; etiketler karışıkken ortalama %",
    round(100 * mean(rastgele), 1), "; permütasyon p = ",
    (1 + sum(rastgele >= gercek)) / 1000, "\n", sep = "")

# Varsayılan önsel (örneklem oranı) ile karşılaştırma
cat("\nVarsayılan önselle (51/81, 30/81) LDA, çapraz doğrulama\n")
print(table(Gerçek = sinif, Tahmin = lda(X, sinif, CV = TRUE)$class))

# ---------------------------------------------------------------------
# ADIM 3: Hangi göstergeler ayırıyor?
# ---------------------------------------------------------------------
# Katsayı: diğer göstergeler sabitken katkı. Göstergeler ilişkiliyse yanıltır.
# Yapı korelasyonu: göstergenin ayırma skoruyla grup içi korelasyonu.
# Yorumda yapı korelasyonunu esas alıyoruz.
skor <- drop(predict(lda_m)$x)
yon  <- sign(mean(skor[sinif == "Büyükşehir"]) - mean(skor[sinif == "Diğer"]))
ici  <- function(z) z - ave(z, sinif)          # grup ortalamasını çıkar
katsayi <- data.frame(
  gosterge = adlar,
  katsayi = round(yon * drop(lda_m$scaling) * sapply(X, function(z)
    sqrt(sum(ici(z)^2) / (length(z) - 2))), 2),
  yapi = round(yon * sapply(X, function(z) cor(ici(z), ici(skor))), 2),
  vif = round(vif, 1), row.names = NULL)
katsayi <- katsayi[order(-abs(katsayi$yapi)), ]
cat("\nStandart katsayılar, yapı korelasyonları ve VIF\n")
print(katsayi, row.names = FALSE)
write.csv(katsayi, "cikti/ayirma_katsayilar.csv", row.names = FALSE, fileEncoding = "UTF-8")

ciz_yapi <- function() {
  k <- katsayi[order(katsayi$yapi), ]
  par(mar = c(4.4, 7.5, 4.6, 2), mgp = c(2.7, 0.6, 0), family = "sans")
  y <- barplot(k$yapi, horiz = TRUE, names.arg = k$gosterge, las = 1, border = NA,
               col = "#257de0", xlim = c(min(0, k$yapi) - 0.05, max(k$yapi) + 0.08),
               xlab = "Yapı korelasyonu (sağ: büyükşehirlere özgü)", space = 0.5)
  text(k$yapi, y, sub(".", ",", sprintf("%.2f", k$yapi), fixed = TRUE), pos = 4,
       cex = 0.85, xpd = NA)
  mtext("Büyükşehirleri hangi göstergeler ayırıyor?", side = 3, line = 2.6, adj = 0,
        font = 2, cex = 1.2)
  mtext("Göstergenin ayırma skoruyla grup içi korelasyonu.", side = 3, line = 1.2,
        adj = 0, cex = 0.85, col = "#555555")
}
png("cikti/ayirma_yapi.png", width = 1600, height = 1100, res = 180)
ciz_yapi(); invisible(dev.off())

# ---------------------------------------------------------------------
# ADIM 4: Hangi iller yanlış sınıflanıyor?
# ---------------------------------------------------------------------
iller <- data.frame(il = analiz$il, gercek = sinif, tahmin = lda_cv$class,
                    p_buyuksehir = round(lda_cv$posterior[, "Büyükşehir"], 2),
                    dogru = lda_cv$class == sinif)
write.csv(iller, "cikti/ayirma_iller.csv", row.names = FALSE, fileEncoding = "UTF-8")
for (s in levels(sinif)) {
  y <- iller[iller$gercek == s & !iller$dogru, ]
  y <- y[order(abs(y$p_buyuksehir - 0.5), decreasing = TRUE), ]
  cat("\nGerçekte", s, "ama yanlış sınıflanan", nrow(y), "il:\n",
      paste0(y$il, " (", y$p_buyuksehir, ")", collapse = ", "), "\n")
}

ciz_iller <- function() {
  s <- order(iller$gercek, -lda_cv$posterior[, "Büyükşehir"])
  d <- iller[s, ]; p <- lda_cv$posterior[s, "Büyükşehir"]
  par(mar = c(6, 4.4, 6.4, 0.5), mgp = c(2.8, 0.6, 0), family = "sans")
  x <- barplot(p, space = c(0.2, ifelse(diff(as.integer(d$gercek)) > 0, 2.5, 0.2)),
               col = ifelse(d$dogru, "#257de0", "#f47230"), border = NA, las = 1,
               ylim = c(0, 1), names.arg = rep("", nrow(d)),
               ylab = "Tahmin edilen büyükşehir olasılığı")
  abline(h = 0.5, lty = 2, col = "#555555")
  text(x, -0.02, d$il, srt = 90, adj = c(1, 0.5), xpd = NA, cex = 0.62)
  sayi <- tapply(d$dogru, d$gercek, sum)
  text(tapply(x, d$gercek, mean), 1.08, xpd = NA, cex = 0.95,
       paste0(c("Diğer iller: ", "Büyükşehirler: "), sayi, " / ", table(d$gercek), " doğru"))
  legend("topright", inset = c(0, -0.29), xpd = NA, horiz = TRUE, bty = "n", cex = 0.95,
         fill = c("#257de0", "#f47230"), border = NA, legend = c("Doğru", "Yanlış"))
  mtext("Göstergeler büyükşehirleri tanıyor mu?", side = 3, line = 4.7, adj = 0,
        font = 2, cex = 1.2)
  mtext("Çapraz doğrulamalı LDA. Kesik çizginin üstü büyükşehir diye tahmin edilir.",
        side = 3, line = 3.4, adj = 0, cex = 0.85, col = "#555555")
}
png("cikti/ayirma_iller.png", width = 2600, height = 1250, res = 180)
ciz_iller(); invisible(dev.off())
if (interactive()) ciz_iller()

cat("\nTamam: ayırma analizi tabloları ve grafikleri cikti/ klasöründe.\n")
