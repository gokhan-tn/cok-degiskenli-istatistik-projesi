# =====================================================================
# 03 - TEMEL BİLEŞENLER ANALİZİ (TBA)
# Sorular: Kaç bileşen tutmak yeterli? Bu bileşenler neyi gösteriyor?
# Girdi : veri/analiz.csv   (önce R/01_veri_hazirlama.R çalışmış olmalı)
# Çıktı : cikti/tba_varyans.csv, cikti/tba_katsayilar.csv,
#         cikti/tba_yukler.csv, cikti/tba_puanlar.csv
#         cikti/tba_yamac.png, cikti/tba_yukler.png, cikti/tba_biplot.png
# Ek paket gerekmez.
# =====================================================================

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
X <- as.matrix(analiz[names(adlar)])
dimnames(X) <- list(analiz$il, adlar)
n <- nrow(X); p <- ncol(X)

# ---------------------------------------------------------------------
# ADIM 1: Neden standartlaştırıyoruz?
# ---------------------------------------------------------------------
# Varyanslar çok farklı: standartlaştırmazsak birinci bileşen neredeyse
# yalnız taşıt olur, çünkü sayısal değeri en büyük değişken o.
print(round(apply(X, 2, var), 3))
ham_tba <- prcomp(X, scale. = FALSE)
cat("Standartlaştırmadan 1. bileşenin payı: %",
    round(100 * ham_tba$sdev[1]^2 / sum(ham_tba$sdev^2), 2), "\n", sep = "")

# TBA yapmaya değer mi? Bartlett: H0 = göstergeler arasında korelasyon yok.
# (KMO ile birlikte ayrıntısı R/04_faktor.R içinde)
ki_kare <- -(n - 1 - (2 * p + 5) / 6) * log(det(cor(X)))
p_bartlett <- pchisq(ki_kare, p * (p - 1) / 2, lower.tail = FALSE)
cat("Bartlett: ki-kare =", round(ki_kare, 1), " sd =", p * (p - 1) / 2,
    if (p_bartlett < 0.001) " p < 0,001" else paste(" p =", round(p_bartlett, 3)), "\n")

# ---------------------------------------------------------------------
# ADIM 2: TBA (standartlaştırılmış veri = korelasyon matrisi)
# ---------------------------------------------------------------------
tba <- prcomp(X, center = TRUE, scale. = TRUE)
ozdeger <- tba$sdev^2
stopifnot(all.equal(sum(ozdeger), p))   # özdeğerler toplamı = değişken sayısı

# ---------------------------------------------------------------------
# ADIM 3: Kaç bileşen? - Kaiser, Joliffe, birikimli varyans, paralel analiz
# ---------------------------------------------------------------------
# Paralel analiz: Aynı boyutta (81 x 10) tamamen rastgele veri üretip
# özdeğerlerine bakarız. Gerçek özdeğer, rastgele verininkinden büyükse
# o bileşen tesadüften fazlasını taşıyor demektir.
set.seed(123)
rastgele <- replicate(1000, eigen(cor(matrix(rnorm(n * p), n)),
                                  symmetric = TRUE, only.values = TRUE)$values)
paralel <- apply(rastgele, 1, quantile, probs = 0.95)

varyans <- data.frame(
  bilesen   = 1:p,
  ozdeger   = round(ozdeger, 2),
  varyans   = round(100 * ozdeger / p, 1),
  birikimli = round(100 * cumsum(ozdeger) / p, 1),
  paralel_sinir = round(paralel, 2)
)
print(varyans, row.names = FALSE)
write.csv(varyans, "cikti/tba_varyans.csv", row.names = FALSE, fileEncoding = "UTF-8")

cat("Kaiser ölçütü (özdeğer > 1):", sum(ozdeger > 1), "bileşen\n")
cat("Joliffe ölçütü (>= 0,7)    :", sum(ozdeger >= 0.7), "bileşen\n")
cat("Paralel analiz             :", sum(cumprod(ozdeger > paralel)), "bileşen\n")
cat("En az %70 varyans          :", which(cumsum(ozdeger) / p >= 0.70)[1], "bileşen\n")

# Joliffe üçüncü bileşeni de tutuyor. O bileşen ne gösteriyor?
yuk3 <- tba$rotation[, 3] * tba$sdev[3]
print(round(sort(yuk3 * sign(yuk3["Satış"]), decreasing = TRUE), 2))

k <- 2                                  # KARAR: iki bileşen (gerekçe notlarda)

ciz_yamac <- function() {
  par(mar = c(4.2, 4.2, 5, 1), mgp = c(2.6, 0.6, 0), family = "sans")
  plot(1:p, ozdeger, type = "b", pch = 16, lwd = 2, col = "#1b64be",
       las = 1, bty = "l", xaxt = "n", ylim = c(0, max(ozdeger) * 1.08),
       xlab = "Bileşen", ylab = "Özdeğer")
  axis(1, at = 1:p)
  lines(1:p, paralel, type = "b", pch = 1, lwd = 1.5, lty = 2, col = "#777777")
  abline(h = 1, col = "#dc3c3d", lty = 3)
  text(1:3, ozdeger[1:3], paste0("%", format(varyans$varyans[1:3], decimal.mark = ",",
                                             trim = TRUE)), pos = c(4, 1, 1), cex = 0.9)
  text(p, 1, "Kaiser sınırı (1)", adj = c(1, -0.5), cex = 0.8, col = "#555555")
  legend("topright", bty = "n", cex = 0.9, pch = c(16, 1), lty = c(1, 2),
         lwd = c(2, 1.5), col = c("#1b64be", "#777777"),
         legend = c("Bizim verimiz", "Rastgele veri (paralel analiz, %95)"))
  mtext("Yamaç grafiği: kaç bileşen yeterli?", side = 3, line = 3, adj = 0,
        font = 2, cex = 1.2)
  mtext("Yüzdeler, bileşenin açıkladığı varyans payı.", side = 3, line = 1.6,
        adj = 0, cex = 0.85, col = "#555555")
}
png("cikti/tba_yamac.png", width = 1600, height = 1200, res = 180)
ciz_yamac(); invisible(dev.off())

# ---------------------------------------------------------------------
# ADIM 4: Yükler - bileşenler neyi gösteriyor?
# ---------------------------------------------------------------------
# Bileşenin işareti keyfîdir. Yorum kolay olsun diye yönü sabitliyoruz:
# 1. bileşende bütün göstergeler, 2. bileşende yabancı payı pozitif olsun.
yon <- c(sign(sum(tba$rotation[, 1])), sign(tba$rotation["Yabancı payı", 2]))
katsayi <- sweep(tba$rotation[, 1:k], 2, yon, "*")
puan    <- sweep(tba$x[, 1:k], 2, yon, "*")

# Bileşen denklemleri (Z = standartlaştırılmış gösterge)
stopifnot(all.equal(unname(scale(X) %*% katsayi), unname(puan)))
for (b in 1:k) {
  cat("\nB", b, " = ", paste(sprintf("%+.2f Z(%s)", katsayi[, b], adlar), collapse = " "),
      "\n", sep = "")
}
write.csv(data.frame(gosterge = adlar, B1 = round(katsayi[, 1], 3),
                     B2 = round(katsayi[, 2], 3), row.names = NULL),
          "cikti/tba_katsayilar.csv", row.names = FALSE, fileEncoding = "UTF-8")

# Yük = değişken ile bileşen arasındaki korelasyon (-1 ile +1 arası)
yuk <- sweep(katsayi, 2, tba$sdev[1:k], "*")
stopifnot(all.equal(unname(yuk), unname(cor(X, puan))))

yukler <- data.frame(
  gosterge = adlar,
  B1 = round(yuk[, 1], 2),
  B2 = round(yuk[, 2], 2),
  # İki bileşenin birlikte, o göstergenin varyansının yüzde kaçını açıkladığı
  aciklanan_yuzde = round(100 * rowSums(yuk^2), 0),
  row.names = NULL
)
print(yukler, row.names = FALSE)
write.csv(yukler, "cikti/tba_yukler.csv", row.names = FALSE, fileEncoding = "UTF-8")

ciz_yukler <- function() {
  par(mfrow = c(1, 2), mar = c(4, 7.5, 3, 1), oma = c(0, 0, 3.5, 0),
      mgp = c(2.4, 0.6, 0), family = "sans")
  baslik <- paste0(c("1. bileşen", "2. bileşen"), " (varyansın %",
                   format(varyans$varyans[1:2], decimal.mark = ",", trim = TRUE), "'i)")
  for (b in 1:2) {
    v <- rev(yuk[, b])                  # rev: ilk gösterge en üstte
    plot(NA, xlim = c(-1, 1), ylim = c(0.5, p + 0.5), yaxt = "n", bty = "n",
         xlab = "Yük (korelasyon)", ylab = "", main = baslik[b], cex.main = 1)
    abline(v = 0, col = "#999999")
    rect(pmin(0, v), 1:p - 0.32, pmax(0, v), 1:p + 0.32, border = NA,
         col = ifelse(v >= 0, "#257de0", "#dc3c3d"))
    axis(2, at = 1:p, labels = names(v), las = 1, tick = FALSE, line = -0.5)
    text(v, 1:p, sub(".", ",", sprintf("%.2f", v), fixed = TRUE),
         pos = ifelse(v >= 0, 4, 2), cex = 0.8, xpd = NA)
  }
  mtext("Bileşenler neyi gösteriyor?", outer = TRUE, side = 3, line = 1.8,
        adj = 0.02, font = 2, cex = 1.2)
  mtext("Çubuk uzadıkça gösterge o bileşenle daha güçlü ilişkilidir.",
        outer = TRUE, side = 3, line = 0.5, adj = 0.02, cex = 0.85, col = "#555555")
}
png("cikti/tba_yukler.png", width = 1900, height = 1100, res = 180)
ciz_yukler(); invisible(dev.off())

# ---------------------------------------------------------------------
# ADIM 5: İllerin bileşen puanları ve biplot
# ---------------------------------------------------------------------
puanlar <- data.frame(il = analiz$il, buyuksehir = analiz$buyuksehir,
                      B1 = round(puan[, 1], 2), B2 = round(puan[, 2], 2))
write.csv(puanlar, "cikti/tba_puanlar.csv", row.names = FALSE, fileEncoding = "UTF-8")
for (b in c("B1", "B2")) {
  s <- order(-puanlar[[b]])
  cat("\n", b, "en yüksek:", paste(puanlar$il[head(s, 6)], collapse = ", "),
      "\n", b, "en düşük :", paste(puanlar$il[rev(tail(s, 6))], collapse = ", "), "\n")
}

ciz_biplot <- function() {
  par(mar = c(4.2, 4.2, 5, 1), mgp = c(2.6, 0.6, 0), family = "sans")
  plot(puan, type = "n", las = 1, bty = "l", asp = 1,
       xlim = range(puan[, 1]) * 1.12,
       xlab = paste0("1. bileşen puanı (%", sub(".", ",", varyans$varyans[1], fixed = TRUE), ")"),
       ylab = paste0("2. bileşen puanı (%", sub(".", ",", varyans$varyans[2], fixed = TRUE), ")"))
  abline(h = 0, v = 0, col = "#dddddd")
  renk <- ifelse(analiz$buyuksehir == 1, "#1b64be", "#8a8a8a")
  points(puan, pch = ifelse(analiz$buyuksehir == 1, 16, 1), col = renk, cex = 0.9)
  # Göstergeler ok olarak
  olcek <- 4.2
  ok <- yuk * olcek
  arrows(0, 0, ok[, 1], ok[, 2], length = 0.07, col = "#dc3c3d", lwd = 1.3)
  # Yazıları üst üste bindirmeden yerleştir: önce oklar, sonra merkezden
  # uzak iller. Yeri olmayan ilin adı yazılmaz, noktası kalır.
  # Noktaların üstüne de yazı gelmesin:
  tum <- rbind(puan, ok)
  kutular <- cbind(tum[, 1] - 0.05, tum[, 1] + 0.05, tum[, 2] - 0.05, tum[, 2] + 0.05)
  yaz <- function(x, y, s, cex, col, font = 1) {
    g <- strwidth(s, cex = cex, font = font); h <- strheight(s, cex = cex) * 1.5
    for (d in list(c(1, 0), c(-1, 0), c(0, 1), c(0, -1), c(1, 1), c(-1, 1), c(1, -1), c(-1, -1))) {
      cx <- x + d[1] * (g / 2 + 0.1); cy <- y + d[2] * h * 0.75
      kutu <- c(cx - g / 2, cx + g / 2, cy - h / 2, cy + h / 2)
      cakisma <- any(kutular[, 1] < kutu[2] & kutular[, 2] > kutu[1] &
                                          kutular[, 3] < kutu[4] & kutular[, 4] > kutu[3])
      if (!cakisma) {
        kutular <<- rbind(kutular, kutu)
        text(cx, cy, s, cex = cex, col = col, font = font, xpd = NA)
        return(TRUE)
      }
    }
    FALSE
  }
  for (i in order(-rowSums(ok^2))) {
    yaz(ok[i, 1], ok[i, 2], rownames(ok)[i], 0.8, "#a11d1e", 2)
  }
  for (i in order(-rowSums(puan^2))) {
    yaz(puan[i, 1], puan[i, 2], rownames(puan)[i], 0.65, "#222222")
  }
  legend("topleft", bty = "n", cex = 0.85, pch = c(16, 1, NA), lty = c(NA, NA, 1),
         col = c("#1b64be", "#8a8a8a", "#dc3c3d"),
         legend = c("Büyükşehir", "Diğer il", "Gösterge"))
  mtext("İller ve göstergeler iki bileşen üzerinde", side = 3, line = 3, adj = 0,
        font = 2, cex = 1.2)
  mtext("Yakın iller benzer profildedir. Ok yönündeki iller o göstergede yüksektir. Sıkışık bölgede bazı adlar yazılmadı.",
        side = 3, line = 1.6, adj = 0, cex = 0.8, col = "#555555")
}
png("cikti/tba_biplot.png", width = 2300, height = 1550, res = 180)
ciz_biplot(); invisible(dev.off())

# ---------------------------------------------------------------------
# ADIM 6: İkinci bileşen birkaç uç ilin eseri mi?
# ---------------------------------------------------------------------
# 02_betimsel.R'de bulunan 7 uç ili çıkarıp yükleri yeniden hesaplıyoruz.
uc_iller <- c("Antalya", "Artvin", "İstanbul", "Hakkari", "Şırnak", "Muğla", "Yalova")
tba74 <- prcomp(X[!rownames(X) %in% uc_iller, ], scale. = TRUE)
yuk74 <- sweep(tba74$rotation[, 1:2], 2, tba74$sdev[1:2], "*")
yuk74 <- sweep(yuk74, 2, c(sign(sum(yuk74[, 1])), sign(yuk74["Yabancı payı", 2])), "*")
karsilastirma <- data.frame(gosterge = adlar,
                            B1_81il = round(yuk[, 1], 2), B1_74il = round(yuk74[, 1], 2),
                            B2_81il = round(yuk[, 2], 2), B2_74il = round(yuk74[, 2], 2),
                            row.names = NULL)
print(karsilastirma, row.names = FALSE)
cat("74 ilde özdeğerler:", round(tba74$sdev[1:3]^2, 2), "\n")

if (interactive()) ciz_yamac()
cat("\nTamam: TBA tabloları ve grafikleri cikti/ klasöründe.\n")
