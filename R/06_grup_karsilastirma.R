# =====================================================================
# 06 - GRUP KARŞILAŞTIRMASI (H0 testi)
# H0: Büyükşehirlerin ve diğer illerin ortalama vektörleri eşittir.
# H1: Ortalama vektörler en az bir gösterge (ya da birleşimi) için farklıdır.
# Anlamlılık düzeyi: 0,05
# Girdi : veri/analiz.csv   (önce R/01_veri_hazirlama.R çalışmış olmalı)
# Çıktı : cikti/grup_varsayim.csv, cikti/grup_test.csv,
#         cikti/grup_tek_degiskenli.csv, cikti/grup_etki.png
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
X <- scale(as.matrix(analiz[names(adlar)]))
colnames(X) <- adlar
buyuk <- analiz$buyuksehir == 1        # sınıf analizden önce belli
cat("Büyükşehir:", sum(buyuk), " Diğer:", sum(!buyuk), "\n")

# İki değişken seti: 10 göstergenin tamamı ve H0'da adı geçen
# finansal erişim + konut piyasası göstergeleri (ilk 7).
setler <- list("10 gösterge" = 1:10, "7 gösterge (finans + konut)" = 1:7)

# p değerini okunur yazar: 0,001'den küçükse "<0.001".
p_yaz <- function(p) ifelse(is.na(p), "", ifelse(p < 0.001, "<0.001", sprintf("%.3f", p)))

# ---------------------------------------------------------------------
# ADIM 1: Varsayımlar
# ---------------------------------------------------------------------
# Mardia: H0 = grup çok değişkenli normal dağılıyor.
mardia <- function(x) {
  n <- nrow(x); p <- ncol(x)
  x <- scale(x, scale = FALSE)
  D <- x %*% solve(crossprod(x) / n) %*% t(x)
  carpiklik <- n * mean(D^3) / 6
  basiklik  <- (mean(diag(D)^2) - p * (p + 2)) / sqrt(8 * p * (p + 2) / n)
  c(pchisq(carpiklik, p * (p + 1) * (p + 2) / 6, lower.tail = FALSE),
    2 * pnorm(-abs(basiklik)))
}
# Box M: H0 = iki grubun kovaryans matrisleri eşit.
box_m <- function(x, g) {
  n1 <- sum(g); n2 <- sum(!g); p <- ncol(x); N <- n1 + n2
  S1 <- cov(x[g, ]); S2 <- cov(x[!g, ])
  S  <- ((n1 - 1) * S1 + (n2 - 1) * S2) / (N - 2)
  ld <- function(m) as.numeric(determinant(m)$modulus)
  M  <- (N - 2) * ld(S) - (n1 - 1) * ld(S1) - (n2 - 1) * ld(S2)
  c1 <- (2 * p^2 + 3 * p - 1) / (6 * (p + 1)) *
        (1 / (n1 - 1) + 1 / (n2 - 1) - 1 / (N - 2))
  ki <- M * (1 - c1); sd <- p * (p + 1) / 2
  c(ki, sd, pchisq(ki, sd, lower.tail = FALSE))
}
varsayim <- do.call(rbind, lapply(names(setler), function(s) {
  x <- X[, setler[[s]]]
  mb <- mardia(x[buyuk, ]); md <- mardia(x[!buyuk, ]); b <- box_m(x, buyuk)
  data.frame(set = s,
             test = c("Mardia çarpıklık, büyükşehir", "Mardia basıklık, büyükşehir",
                      "Mardia çarpıklık, diğer", "Mardia basıklık, diğer",
                      sprintf("Box M (ki-kare = %.1f, sd = %d)", b[1], as.integer(b[2]))),
             p = p_yaz(c(mb, md, b[3])))
}))
cat("\nVarsayımlar (p < 0,05: varsayım bozuluyor)\n")
print(varsayim, row.names = FALSE)
write.csv(varsayim, "cikti/grup_varsayim.csv", row.names = FALSE, fileEncoding = "UTF-8")

# ---------------------------------------------------------------------
# ADIM 2: Ana test - eşit kovaryans varsaymayan T2, permütasyonla
# ---------------------------------------------------------------------
# T2 = d' (S1/n1 + S2/n2)^-1 d ; d: iki grubun ortalama farkı.
# Permütasyon: Büyükşehir etiketlerini 9.999 kez rastgele dağıtıp T2'yi
# yeniden hesaplıyoruz. p = gerçek T2 kadar büyük olanların oranı.
# Normal dağılım tablosuna gerek kalmıyor.
t2 <- function(x, g) {
  d <- colMeans(x[g, ]) - colMeans(x[!g, ])
  V <- cov(x[g, ]) / sum(g) + cov(x[!g, ]) / sum(!g)
  sum(d * solve(V, d))
}
tekrar <- 9999
set.seed(123)
etiketler <- replicate(tekrar, sample(buyuk))

test <- do.call(rbind, lapply(names(setler), function(s) {
  x <- X[, setler[[s]]]
  gercek <- t2(x, buyuk)
  perm   <- apply(etiketler, 2, function(g) t2(x, g))
  man    <- summary(manova(x ~ factor(buyuk)), test = "Pillai")$stats[1, ]
  data.frame(set = s, T2 = round(gercek, 2),
             p_permutasyon = (1 + sum(perm >= gercek)) / (tekrar + 1),
             Pillai = round(man[["Pillai"]], 3), F = round(man[["approx F"]], 2),
             sd1 = man[["num Df"]], sd2 = man[["den Df"]],
             p_manova = round(man[["Pr(>F)"]], 4))
}))
cat("\nÇok değişkenli testler (", tekrar, " permütasyon)\n", sep = "")
print(test, row.names = FALSE)
write.csv(test, "cikti/grup_test.csv", row.names = FALSE, fileEncoding = "UTF-8")

# ---------------------------------------------------------------------
# ADIM 3: Fark hangi göstergelerden geliyor?
# ---------------------------------------------------------------------
# Welch t testi (eşit varyans istemez) + Holm düzeltmesi. 10 test birden
# yapınca rastlantıyla anlamlı çıkma olasılığı artar; Holm bunu düzeltir.
# d: ortalama farkın standart sapma cinsinden büyüklüğü.
# Mann-Whitney, normal dağılmayan göstergeler için kontroldür.
n1 <- sum(buyuk); n2 <- sum(!buyuk)
tek <- do.call(rbind, lapply(adlar, function(a) {
  b <- X[buyuk, a]; o <- X[!buyuk, a]
  tt <- t.test(b, o)
  s  <- sqrt(((n1 - 1) * var(b) + (n2 - 1) * var(o)) / (n1 + n2 - 2))
  data.frame(gosterge = a, d = (mean(b) - mean(o)) / s,
             alt = tt$conf.int[1] / s, ust = tt$conf.int[2] / s,
             p = tt$p.value, p_mw = wilcox.test(b, o, exact = FALSE)$p.value)
}))
tek$p_holm  <- p.adjust(tek$p, "holm")
tek$p_holm7 <- c(p.adjust(tek$p[1:7], "holm"), NA, NA, NA)
tek$p_mw_holm <- p.adjust(tek$p_mw, "holm")

ozgun <- c("sube_100b", "atm_100b", "mevduat_kb", "doviz_100b", "fiyat",
           "satis_1000", "yabanci_pay", "gsyh_kb", "istihdam", "tasit_1000")
tek$ortanca_buyuksehir <- sapply(analiz[ozgun][buyuk, ], median)
tek$ortanca_diger      <- sapply(analiz[ozgun][!buyuk, ], median)
yaz <- tek
yaz[c("d", "alt", "ust")] <- round(yaz[c("d", "alt", "ust")], 2)
pler <- c("p", "p_mw", "p_holm", "p_holm7", "p_mw_holm")
yaz[pler] <- lapply(yaz[pler], p_yaz)
yaz[c("ortanca_buyuksehir", "ortanca_diger")] <-
  round(yaz[c("ortanca_buyuksehir", "ortanca_diger")], 2)
yaz <- yaz[order(-abs(tek$d)), ]
cat("\nTek değişkenli karşılaştırmalar\n"); print(yaz, row.names = FALSE)
write.csv(yaz, "cikti/grup_tek_degiskenli.csv", row.names = FALSE, fileEncoding = "UTF-8")

ciz_etki <- function() {
  e <- tek[order(tek$d), ]
  y <- seq_len(nrow(e))
  renk <- ifelse(e$p_holm < 0.05, "#257de0", "#999999")
  par(mar = c(4.4, 7.5, 4.8, 1), mgp = c(2.7, 0.6, 0), family = "sans")
  plot(NA, xlim = range(e$alt, e$ust, 0), ylim = c(0.5, nrow(e) + 0.5), yaxt = "n",
       bty = "n", ylab = "",
       xlab = "Fark, standart sapma (sağ: büyükşehirler daha yüksek)")
  abline(v = 0, col = "#555555")
  segments(e$alt, y, e$ust, y, col = renk, lwd = 2)
  points(e$d, y, pch = 16, cex = 1.5, col = renk)
  axis(2, at = y, labels = e$gosterge, las = 1, tick = FALSE, line = -0.5)
  mtext("Büyükşehirler hangi göstergelerde farklı?", side = 3, line = 3, adj = 0,
        font = 2, cex = 1.2)
  mtext("Mavi: Holm düzeltmesinden sonra anlamlı. Çizgi: düzeltmesiz %95 güven aralığı.",
        side = 3, line = 1.6, adj = 0, cex = 0.85, col = "#555555")
}
png("cikti/grup_etki.png", width = 1700, height = 1150, res = 180)
ciz_etki(); invisible(dev.off())
if (interactive()) ciz_etki()

cat("\nTamam: grup karşılaştırması tabloları ve grafiği cikti/ klasöründe.\n")
