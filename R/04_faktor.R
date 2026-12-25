# =====================================================================
# 04 - FAKTÖR ANALİZİ
# Soru  : Birlikte değişen göstergeler hangi ortak faktörleri oluşturuyor?
# Girdi : veri/analiz.csv   (önce R/01_veri_hazirlama.R çalışmış olmalı)
# Çıktı : cikti/faktor_kmo.csv, cikti/faktor_karsilastirma.csv,
#         cikti/faktor_yukler.csv, cikti/faktor_puanlar.csv,
#         cikti/faktor_ml.csv, cikti/faktor_yukler.png
# Ek paket gerekmez. KMO, Bartlett ve temel eksen yöntemi, adımları
# görünsün diye aşağıda kendi formülleriyle yazıldı.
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
R <- cor(X)                        # korelasyon matrisi = standartlaştırılmış veri

# ---------------------------------------------------------------------
# ADIM 1: Veri faktör analizine uygun mu? (KMO ve Bartlett)
# ---------------------------------------------------------------------
# KMO: Korelasyonların ne kadarı ortak faktörlerden geliyor? 1'e yakın iyi.
# Kısmi korelasyon = diğer 8 göstergenin etkisi çıkarılınca kalan ilişki.
S <- solve(R)
kismi <- -S / sqrt(outer(diag(S), diag(S)))
r2 <- R^2;     diag(r2) <- 0
k2 <- kismi^2; diag(k2) <- 0
kmo_genel <- sum(r2) / (sum(r2) + sum(k2))
kmo_degisken <- rowSums(r2) / (rowSums(r2) + rowSums(k2))
cat("KMO (genel):", round(kmo_genel, 2), "\n")
kmo <- data.frame(gosterge = c("Genel", adlar),
                  kmo = round(c(kmo_genel, kmo_degisken), 2), row.names = NULL)
print(kmo, row.names = FALSE)
write.csv(kmo, "cikti/faktor_kmo.csv", row.names = FALSE, fileEncoding = "UTF-8")

# Bartlett: H0 = göstergeler arasında hiç korelasyon yok (R birim matris).
ki_kare <- -(n - 1 - (2 * p + 5) / 6) * log(det(R))
sd_b <- p * (p - 1) / 2
p_b <- pchisq(ki_kare, sd_b, lower.tail = FALSE)
cat("Bartlett: ki-kare =", round(ki_kare, 1), " sd =", sd_b,
    " p", if (p_b < 0.001) "< 0,001" else paste("=", round(p_b, 3)), "\n")

# ---------------------------------------------------------------------
# ADIM 2: Temel eksen faktörleştirme (principal axis factoring)
# ---------------------------------------------------------------------
# TBA'dan farkı: köşegende 1 yerine ortak varyans (h2) var. Yani her
# göstergenin yalnız diğerleriyle paylaştığı kısım analiz edilir.
# h2 önce çoklu R-kare ile tahmin edilir, sonra değişmeyene dek yenilenir.
temel_eksen <- function(R, m, sinir = 1e-8, en_cok = 10000) {
  h2 <- 1 - 1 / diag(solve(R))
  for (tur in 1:en_cok) {
    Rh <- R; diag(Rh) <- h2
    e <- eigen(Rh, symmetric = TRUE)
    L <- e$vectors[, 1:m, drop = FALSE] %*% diag(sqrt(e$values[1:m]), m)
    yeni <- rowSums(L^2)
    if (max(abs(yeni - h2)) < sinir) break
    h2 <- yeni
  }
  stopifnot(tur < en_cok, all(h2 < 1))   # yakınsadı mı, geçersiz h2 var mı?
  rownames(L) <- rownames(R)
  list(yuk = L, h2 = yeni, tur = tur)
}

# ---------------------------------------------------------------------
# ADIM 3: Kaç faktör? - bir, iki ve üç faktörlü çözüm
# ---------------------------------------------------------------------
# Artık = gerçek korelasyon - faktörlerin ürettiği korelasyon.
# Artıklar küçükse faktörler korelasyonları iyi açıklıyor demektir.
karsilastir <- do.call(rbind, lapply(1:3, function(m) {
  f <- temel_eksen(R, m)
  artik <- (R - f$yuk %*% t(f$yuk))[lower.tri(R)]
  data.frame(faktor = m,
             aciklanan_yuzde = round(100 * sum(f$h2) / p, 1),
             artik_ort = round(sqrt(mean(artik^2)), 3),
             artik_005_ustu = sum(abs(artik) > 0.05),
             artik_010_ustu = sum(abs(artik) > 0.10),
             en_yuksek_h2 = round(max(f$h2), 2))
}))
cat("\nToplam", sum(lower.tri(R)), "korelasyon var.\n")
print(karsilastir, row.names = FALSE)
write.csv(karsilastir, "cikti/faktor_karsilastirma.csv", row.names = FALSE,
          fileEncoding = "UTF-8")

# Üçüncü faktör yeni bir boyut ekliyor mu? Döndürülmüş yüklerine bakalım:
uc_faktor <- unclass(varimax(temel_eksen(R, 3)$yuk)$loadings)
print(round(sweep(uc_faktor, 2, sign(colSums(uc_faktor)), "*"), 2))

m <- 2                                  # KARAR: iki faktör (gerekçe notlarda)
fa <- temel_eksen(R, m)

# ---------------------------------------------------------------------
# ADIM 4: Varimax döndürme ve yorum
# ---------------------------------------------------------------------
# Döndürme açıklanan toplam varyansı ve h2'yi değiştirmez; yalnız yükleri
# faktörler arasında daha net paylaştırır. Varimax'ta faktörler ilişkisizdir.
don <- varimax(fa$yuk)
L <- unclass(don$loadings)
L <- L[, order(-colSums(L^2))]                 # 1. faktör en çok açıklayan olsun
L <- sweep(L, 2, sign(colSums(L)), "*")        # işaret keyfî: pozitif yön seçildi
colnames(L) <- c("F1", "F2")
stopifnot(all.equal(unname(rowSums(L^2)), unname(fa$h2), tolerance = 1e-6))

yukler <- data.frame(gosterge = adlar, F1 = round(L[, 1], 2), F2 = round(L[, 2], 2),
                     h2 = round(fa$h2, 2), ozgul = round(1 - fa$h2, 2),
                     row.names = NULL)
# Derste kullanılan kural: gösterge en büyük yükünün olduğu faktöre aittir;
# 0,40'ın altındaki yükler dikkate alınmaz.
esik <- 0.40
stopifnot(all(apply(abs(L), 1, max) >= esik))    # her gösterge bir faktöre giriyor
en_buyuk <- max.col(abs(L))
yukler$ait <- colnames(L)[en_buyuk]
# Öteki faktördeki yükü de 0,40'ı aşıyor mu? (çapraz yük)
yukler$capraz <- ifelse(rowSums(abs(L) >= esik) == 2, "evet", "")
yukler <- yukler[order(-L[, 1]), ]
print(yukler, row.names = FALSE)
write.csv(yukler, "cikti/faktor_yukler.csv", row.names = FALSE, fileEncoding = "UTF-8")
cat("Açıklanan varyans: F1 %", round(100 * sum(L[, 1]^2) / p, 1),
    ", F2 %", round(100 * sum(L[, 2]^2) / p, 1),
    ", toplam %", round(100 * sum(L^2) / p, 1), "\n", sep = "")

ciz_yukler <- function() {
  s <- order(L[, 1])
  par(mfrow = c(1, 2), mar = c(4, 7.5, 3, 1), oma = c(0, 0, 3.5, 0),
      mgp = c(2.4, 0.6, 0), family = "sans")
  baslik <- c("F1: Finansal erişim ve ekonomik düzey",
              "F2: Yabancı alıcı ve döviz")
  for (f in 1:2) {
    v <- L[s, f]
    plot(NA, xlim = c(0, 1.05), ylim = c(0.5, p + 0.5), yaxt = "n", bty = "n",
         xlab = "Faktör yükü", ylab = "", main = baslik[f], cex.main = 1)
    rect(0, 1:p - 0.32, v, 1:p + 0.32, border = NA,
         col = ifelse(en_buyuk[s] == f, "#257de0",
               ifelse(v >= esik, "#a9cbf3", "#dddddd")))
    axis(2, at = 1:p, labels = names(v), las = 1, tick = FALSE, line = -0.5)
    text(v, 1:p, sub(".", ",", sprintf("%.2f", v), fixed = TRUE),
         pos = 4, cex = 0.8, xpd = NA)
  }
  mtext("Hangi göstergeler hangi faktörde toplanıyor?", outer = TRUE, side = 3,
        line = 1.8, adj = 0.02, font = 2, cex = 1.2)
  mtext("Koyu mavi: göstergenin ait olduğu faktör. Açık mavi: öteki faktörde de 0,40 ve üstü. Gri: 0,40'ın altı.",
        outer = TRUE, side = 3, line = 0.5, adj = 0.02, cex = 0.85, col = "#555555")
}
png("cikti/faktor_yukler.png", width = 1900, height = 1100, res = 180)
ciz_yukler(); invisible(dev.off())

# ---------------------------------------------------------------------
# ADIM 5: Kontrol - faktörler gerçekten ilişkisiz mi? (promax)
# ---------------------------------------------------------------------
# Varimax faktörleri ilişkisiz sayar. Promax ilişkiye izin verir; faktörler
# arası korelasyon yüksekse bunu raporda belirtmek gerekir.
pro <- promax(fa$yuk)
donusum <- solve(pro$rotmat)
fi <- donusum %*% t(donusum)            # faktör korelasyon matrisi
fi <- cov2cor(fi)
cat("\nPromax: faktörler arası korelasyon =", round(abs(fi[1, 2]), 2), "\n")
pro_yuk <- unclass(pro$loadings)
pro_yuk <- sweep(pro_yuk, 2, sign(colSums(pro_yuk)), "*")   # pozitif yön
colnames(pro_yuk) <- c("F1", "F2")
print(round(pro_yuk, 2))

# ---------------------------------------------------------------------
# ADIM 6: Kontrol - en çok olabilirlik (ML) aynı faktörleri veriyor mu?
# ---------------------------------------------------------------------
# ML normallik varsayar, verimiz bunu sağlamıyor; bu yüzden ana yöntem değil.
# Testin H0'ı: "bu kadar faktör yeterli". Normallik olmadığı için p temkinli okunur.
ml_test <- do.call(rbind, lapply(1:4, function(m) {
  f <- factanal(X, factors = m, rotation = "none")
  data.frame(faktor = m, ki_kare = round(unname(f$STATISTIC), 1), sd = f$dof,
             p = signif(unname(f$PVAL), 2),
             en_yuksek_h2 = round(max(1 - f$uniquenesses), 3))
}))
cat("\nML: faktör sayısı yeterli mi?\n"); print(ml_test, row.names = FALSE)

ml <- unclass(varimax(unclass(factanal(X, factors = 2, rotation = "none")$loadings))$loadings)
ml <- ml[, order(-colSums(ml^2))]
ml <- sweep(ml, 2, sign(colSums(ml)), "*")
# Uyum katsayısı: 1'e yakınsa iki yöntem aynı faktörü buluyor.
uyum <- colSums(L * ml) / sqrt(colSums(L^2) * colSums(ml^2))
cat("Temel eksen - ML uyumu: F1 =", round(uyum[1], 3), ", F2 =", round(uyum[2], 3),
    "; en büyük yük farkı =", round(max(abs(L - ml)), 2), "\n")
cat("Aynı faktöre düşen gösterge:", sum(max.col(abs(L)) == max.col(abs(ml))), "/", p, "\n")
ml_tablo <- data.frame(gosterge = adlar, F1 = round(L[, 1], 2), F1_ml = round(ml[, 1], 2),
                       F2 = round(L[, 2], 2), F2_ml = round(ml[, 2], 2), row.names = NULL)
print(ml_tablo, row.names = FALSE)
write.csv(ml_tablo, "cikti/faktor_ml.csv", row.names = FALSE, fileEncoding = "UTF-8")

# ---------------------------------------------------------------------
# ADIM 7: İllerin faktör puanları (regresyon yöntemi)
# ---------------------------------------------------------------------
puan <- scale(X) %*% solve(R) %*% L
puanlar <- data.frame(il = analiz$il, buyuksehir = analiz$buyuksehir,
                      F1 = round(puan[, 1], 2), F2 = round(puan[, 2], 2),
                      row.names = NULL)
write.csv(puanlar, "cikti/faktor_puanlar.csv", row.names = FALSE, fileEncoding = "UTF-8")
for (f in c("F1", "F2")) {
  s <- order(-puanlar[[f]])
  cat(f, "en yüksek:", paste(puanlar$il[head(s, 6)], collapse = ", "), "\n")
  cat(f, "en düşük :", paste(puanlar$il[rev(tail(s, 6))], collapse = ", "), "\n")
}

if (interactive()) ciz_yukler()
cat("\nTamam: faktör analizi tabloları ve grafiği cikti/ klasöründe.\n")
