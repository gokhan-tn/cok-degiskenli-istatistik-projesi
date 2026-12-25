# =====================================================================
# 08 - DUYARLILIK KONTROLLERİ
# Soru : Sonuçlar bizim seçimlerimize mi bağlı, yoksa sağlam mı?
# Aynı analizleri beş farklı kurulumla yeniden yapıyoruz.
# Girdi : veri/analiz.csv   (önce R/01_veri_hazirlama.R çalışmış olmalı)
# Çıktı : cikti/duyarlilik_ozet.csv, cikti/duyarlilik_gostergeler.csv,
#         cikti/duyarlilik_yukler.csv, cikti/duyarlilik_kume_degisen.csv,
#         cikti/duyarlilik.png
# Paket : MASS, cluster (R ile birlikte gelir)
# =====================================================================

library(MASS)
library(cluster)

if (!file.exists("veri/analiz.csv")) {
  stop("veri/analiz.csv bulunamadı. Önce R/01_veri_hazirlama.R çalıştırın.")
}
analiz <- read.csv("veri/analiz.csv", fileEncoding = "UTF-8")
dir.create("cikti", showWarnings = FALSE)
options(scipen = 999)

ad <- c("Şube", "ATM", "Mevduat", "Döviz bürosu", "Konut fiyatı", "Satış",
        "Yabancı payı", "GSYH", "İstihdam", "Taşıt")
secilen <- c("sube_100b", "log_atm", "log_mevduat", "log_doviz", "log_fiyat",
             "log_satis", "log_yabanci", "log_gsyh", "istihdam", "tasit_1000")
logsuz  <- c("sube_100b", "atm_100b", "mevduat_kb", "doviz_100b", "fiyat",
             "satis_1000", "yabanci_pay", "gsyh_kb", "istihdam", "tasit_1000")
al <- function(sutun) {
  m <- as.matrix(analiz[sutun]); dimnames(m) <- list(analiz$il, ad); m
}
A <- al(secilen); H <- al(logsuz)

# ---------------------------------------------------------------------
# ADIM 1: Kurulumlar
# ---------------------------------------------------------------------
# 7 uç il: 2. görevdeki gibi, Mahalanobis uzaklığı %97,5 sınırını aşanlar.
uc7 <- analiz$il[mahalanobis(A, colMeans(A), cov(A)) > qchisq(0.975, ncol(A))]
uc4 <- c("Antalya", "Muğla", "Yalova", "İstanbul")
cat("Uç iller:", paste(uc7, collapse = ", "), "\n")

kurulum <- list(
  "Ana analiz"            = A,
  "4 il yok"              = A[!rownames(A) %in% uc4, ],
  "7 uç il yok"           = A[!rownames(A) %in% uc7, ],
  "7 gösterge"            = A[, 1:7],      # ekonomik yapı göstergeleri yok
  "Log yok"               = H)

# ---------------------------------------------------------------------
# ADIM 2: Önceki görevlerdeki hesaplar
# ---------------------------------------------------------------------
kmo <- function(R) {
  K <- solve(R); P <- -K / sqrt(outer(diag(K), diag(K)))
  diag(R) <- 0; diag(P) <- 0
  sum(R^2) / (sum(R^2) + sum(P^2))
}
# Temel eksen, iki faktör, varimax. Ortak varyans 1'i aşarsa (geçersiz
# çözüm) ya da yakınsamazsa NULL döner.
faktor2 <- function(R) {
  h2 <- 1 - 1 / diag(solve(R))
  for (tur in 1:10000) {
    Rh <- R; diag(Rh) <- h2
    e <- eigen(Rh, symmetric = TRUE)
    L <- e$vectors[, 1:2] %*% diag(sqrt(e$values[1:2]))
    yeni <- rowSums(L^2)
    if (any(yeni >= 1)) return(NULL)
    if (max(abs(yeni - h2)) < 1e-8) break
    h2 <- yeni
  }
  if (tur == 10000) return(NULL)
  L <- unclass(varimax(L)$loadings)
  L <- L[, order(-colSums(L^2))]
  L <- sweep(L, 2, sign(colSums(L)), "*")
  dimnames(L) <- list(rownames(R), c("F1", "F2")); L
}
t2 <- function(x, g) {
  d <- colMeans(x[g, ]) - colMeans(x[!g, ])
  sum(d * solve(cov(x[g, ]) / sum(g) + cov(x[!g, ]) / sum(!g), d))
}
kumele <- function(Z, k) {
  set.seed(123)
  c <- kmeans(Z, k, nstart = 100, iter.max = 100)$cluster
  setNames(match(c, order(tapply(rowMeans(Z), c, mean))), rownames(Z))
}

# ---------------------------------------------------------------------
# ADIM 3: Her kurulumda bütün analizleri yap
# ---------------------------------------------------------------------
sonuc <- lapply(kurulum, function(x) {
  Z <- scale(x); R <- cor(Z); D <- dist(Z)
  g <- analiz$buyuksehir[match(rownames(Z), analiz$il)] == 1
  sinif <- factor(g, c(FALSE, TRUE), c("Diğer", "Büyükşehir"))
  oz <- eigen(R)$values
  k3 <- kumele(Z, 3); k2 <- kumele(Z, 2)
  sil <- function(c) mean(silhouette(c, D)[, 3])
  set.seed(123)
  perm <- replicate(9999, t2(Z, sample(g)))
  p_tek <- apply(Z, 2, function(z) t.test(z[g], z[!g])$p.value)
  cv <- table(sinif, lda(Z, sinif, prior = c(0.5, 0.5), CV = TRUE)$class)
  list(n = nrow(Z), kmo = kmo(R), kaiser = sum(oz > 1),
       pc1 = 100 * oz[1] / sum(oz), pc2 = 100 * sum(oz[1:2]) / sum(oz),
       yuk = faktor2(R), k3 = k3, sil2 = sil(k2), sil3 = sil(k3),
       p = (1 + sum(perm >= t2(Z, g))) / 10000,
       holm = p.adjust(p_tek, "holm"), cv = cv)
})

ana <- sonuc[["Ana analiz"]]$k3
ayni <- sapply(sonuc, function(s) sum(s$k3 == ana[names(s$k3)]))
ozet <- data.frame(
  kurulum = names(kurulum),
  il = sapply(sonuc, `[[`, "n"),
  KMO = round(sapply(sonuc, `[[`, "kmo"), 2),
  bilesen = sapply(sonuc, `[[`, "kaiser"),
  ilk_bilesen = round(sapply(sonuc, `[[`, "pc1"), 1),
  ilk_iki = round(sapply(sonuc, `[[`, "pc2"), 1),
  siluet_2 = round(sapply(sonuc, `[[`, "sil2"), 2),
  siluet_3 = round(sapply(sonuc, `[[`, "sil3"), 2),
  kume_boyut = sapply(sonuc, function(s) paste(table(s$k3), collapse = "/")),
  ayni_kumede = paste0(ayni, "/", sapply(sonuc, `[[`, "n")),
  H0_p = sapply(sonuc, `[[`, "p"),
  lda_diger = sapply(sonuc, function(s) paste0(s$cv[1, 1], "/", sum(s$cv[1, ]))),
  lda_buyuksehir = sapply(sonuc, function(s) paste0(s$cv[2, 2], "/", sum(s$cv[2, ]))),
  lda_dengeli = round(sapply(sonuc, function(s) 100 * mean(diag(s$cv) / rowSums(s$cv))), 1),
  row.names = NULL)
cat("\nÖzet\n"); print(ozet, row.names = FALSE)
write.csv(ozet, "cikti/duyarlilik_ozet.csv", row.names = FALSE, fileEncoding = "UTF-8")

# Tek tek göstergelerin Holm düzeltmeli p değerleri
holm <- data.frame(gosterge = ad, sapply(sonuc, function(s) round(unname(s$holm[ad]), 3)),
                   check.names = FALSE, row.names = NULL)
cat("\nBüyükşehir - diğer farkı, Holm düzeltmeli p\n"); print(holm, row.names = FALSE)
write.csv(holm, "cikti/duyarlilik_gostergeler.csv", row.names = FALSE, na = "",
          fileEncoding = "UTF-8")

# Faktör yükleri
yukler <- do.call(rbind, lapply(names(sonuc), function(k) {
  L <- sonuc[[k]]$yuk
  if (is.null(L)) { cat("\n", k, ": iki faktörlü çözüm geçersiz\n"); return(NULL) }
  data.frame(kurulum = k, gosterge = rownames(L), round(L, 2), row.names = NULL)
}))
cat("\nFaktör yükleri (F1 | F2)\n")
genis <- reshape(transform(yukler, y = sprintf("%.2f | %.2f", F1, F2))[c(1, 2, 5)],
                 idvar = "gosterge", timevar = "kurulum", direction = "wide")
names(genis) <- sub("^y\\.", "", names(genis))
print(genis, row.names = FALSE)
write.csv(yukler, "cikti/duyarlilik_yukler.csv", row.names = FALSE, fileEncoding = "UTF-8")

# Hangi iller küme değiştiriyor?
degisen <- do.call(rbind, lapply(names(sonuc)[-1], function(k) {
  c <- sonuc[[k]]$k3; f <- names(c)[c != ana[names(c)]]
  if (!length(f)) return(NULL)
  data.frame(kurulum = k, il = f, ana = ana[f], yeni = c[f], row.names = NULL)
}))
for (k in unique(degisen$kurulum)) {
  d <- degisen[degisen$kurulum == k, ]
  cat("\nKüme değiştirenler,", k, ":\n", paste0(d$il, " (", d$ana, ">", d$yeni, ")", collapse = ", "), "\n")
}
write.csv(degisen, "cikti/duyarlilik_kume_degisen.csv", row.names = FALSE, fileEncoding = "UTF-8")

# ---------------------------------------------------------------------
# ADIM 4: Grafik
# ---------------------------------------------------------------------
ciz_duyarlilik <- function() {
  par(mfrow = c(1, 2), mar = c(4.4, 7.5, 3, 2.5), oma = c(0, 0, 3.4, 0),
      mgp = c(2.7, 0.6, 0), family = "sans")
  y <- nrow(ozet):1
  panel <- function(v, baslik, x_adi, ref = NULL) {
    plot(v, y, xlim = c(0, 100), ylim = c(0.5, nrow(ozet) + 0.5), yaxt = "n", bty = "n",
         type = "n", ylab = "", xlab = x_adi, main = baslik, cex.main = 1)
    segments(0, y, 100, y, col = "#eeeeee")
    if (!is.null(ref)) abline(v = ref, lty = 2, col = "#555555")
    points(v, y, pch = 16, cex = 1.7, col = "#257de0")
    text(v, y + 0.28, sub(".", ",", sprintf("%.0f", v), fixed = TRUE), cex = 0.9)
    axis(2, at = y, labels = ozet$kurulum, las = 1, tick = FALSE, line = -0.5)
  }
  panel(100 * ayni / ozet$il, "Kümesi değişmeyen iller", "% (ana analize göre)")
  panel(ozet$lda_dengeli, "Büyükşehir tahmini", "Dengeli doğruluk, % (kesik çizgi: rastlantı)", 50)
  mtext("Sonuçlar seçimlerimize ne kadar bağlı?", outer = TRUE, side = 3, line = 1.4,
        adj = 0.02, font = 2, cex = 1.2)
}
png("cikti/duyarlilik.png", width = 2100, height = 950, res = 180)
ciz_duyarlilik(); invisible(dev.off())
if (interactive()) ciz_duyarlilik()

cat("\nTamam: duyarlılık tabloları ve grafiği cikti/ klasöründe.\n")
