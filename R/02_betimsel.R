# =====================================================================
# 02 - BETİMSEL ANALİZ
# Girdi : veri/analiz.csv   (önce R/01_veri_hazirlama.R çalışmış olmalı)
# Çıktı : cikti/ozet_tablo.csv          (10 değişkenin özeti)
#         cikti/grup_ortancalari.csv    (büyükşehir / diğer)
#         cikti/histogramlar.png        (log öncesi ve sonrası)
#         cikti/kutu_grafikleri.png     (büyükşehir / diğer)
#         cikti/uc_iller.csv, cikti/uc_iller.png  (Mahalanobis)
# Isı haritaları ayrı dosyada: R/02a_isi_haritasi.R
# Ek paket gerekmez.
# =====================================================================

if (!file.exists("veri/analiz.csv")) {
  stop("veri/analiz.csv bulunamadı. Önce R/01_veri_hazirlama.R çalıştırın.")
}
analiz <- read.csv("veri/analiz.csv", fileEncoding = "UTF-8")
dir.create("cikti", showWarnings = FALSE)
options(scipen = 999)              # sayılar 1e+05 gibi değil, açık yazılsın

# Özgün birimlerle 10 gösterge (tablo ve yorum için)
ozgun <- c("sube_100b", "atm_100b", "mevduat_kb", "doviz_100b",
           "fiyat", "satis_1000", "yabanci_pay",
           "gsyh_kb", "istihdam", "tasit_1000")

# Analizlerde kullanılan 10 değişken (7'si log'lu)
model <- c("sube_100b", "log_atm", "log_mevduat", "log_doviz",
           "log_fiyat", "log_satis", "log_yabanci",
           "log_gsyh", "istihdam", "tasit_1000")

etiket <- c("Şube (100 bin kişiye)", "ATM (100 bin kişiye)",
            "Mevduat (TL/kişi)", "Döviz bürosu (100 bin kişiye)",
            "Konut fiyatı (TL/m2)", "Satış (1000 kişiye)",
            "Yabancı payı (%)", "GSYH (TL/kişi)",
            "İstihdam (%)", "Taşıt (1000 kişiye)")

carpiklik <- function(x) mean((x - mean(x))^3) / sd(x)^3

# Tablolarda sayı sütunlarını 2 basamağa yuvarlar
yuvarla <- function(t) {
  sayi <- sapply(t, is.numeric)
  t[sayi] <- lapply(t[sayi], round, 2)
  t
}

# ---------------------------------------------------------------------
# ADIM 1: Özet tablo (özgün birimlerle)
# ---------------------------------------------------------------------
ozet <- data.frame(
  gosterge  = etiket,
  ortalama  = sapply(analiz[ozgun], mean),
  ortanca   = sapply(analiz[ozgun], median),
  std_sapma = sapply(analiz[ozgun], sd),
  en_kucuk  = sapply(analiz[ozgun], min),
  en_kucuk_il = sapply(analiz[ozgun], function(x) {
    if (sum(x == min(x)) > 1) paste(sum(x == min(x)), "il") else analiz$il[which.min(x)]
  }),
  en_buyuk  = sapply(analiz[ozgun], max),
  en_buyuk_il = sapply(analiz[ozgun], function(x) analiz$il[which.max(x)]),
  # Değişim katsayısı: standart sapma ortalamanın yüzde kaçı?
  # Birimden bağımsız olduğu için göstergeler arasında karşılaştırılabilir.
  degisim_katsayisi = sapply(analiz[ozgun], function(x) sd(x) / mean(x) * 100),
  carpiklik = sapply(analiz[ozgun], carpiklik),
  row.names = NULL
)
ozet <- yuvarla(ozet)
print(ozet[1:4], row.names = FALSE)          # merkez ve yayılım
print(ozet[c(1, 5:8)], row.names = FALSE)    # en küçük ve en büyük
print(ozet[c(1, 9:10)], row.names = FALSE)   # değişkenlik ve çarpıklık
write.csv(ozet, "cikti/ozet_tablo.csv", row.names = FALSE, fileEncoding = "UTF-8")

# ---------------------------------------------------------------------
# ADIM 2: Histogramlar - log öncesi ve sonrası
# ---------------------------------------------------------------------
# Mavi = analizde kullandığımız hal, gri = kullanmadığımız hal.
log_al <- function(x) if (any(x == 0)) log1p(x) else log(x)

ciz_histogram <- function() {
  par(mfrow = c(5, 4), mar = c(2.6, 2.6, 3, 0.8), oma = c(0, 1.5, 4, 0),
      mgp = c(1.6, 0.5, 0), family = "sans")
  for (i in seq_along(ozgun)) {
    x <- analiz[[ozgun[i]]]
    log_kullanildi <- grepl("^log_", model[i])
    for (hal in c("özgün", "log")) {
      deger <- if (hal == "log") log_al(x) else x
      secili <- (hal == "log") == log_kullanildi
      if (hal == "özgün" && max(deger) > 10000) deger <- deger / 1000
      hist(deger, breaks = 12, main = "", xlab = "", ylab = "", las = 1,
           col = if (secili) "#257de0" else "#cfcfcf", border = "white",
           cex.axis = 0.85)
      ad <- sub(" \\(.*", "", etiket[i])
      birim <- if (hal == "özgün" && max(x) > 10000) "özgün, bin TL" else hal
      title(main = paste0(ad, " (", birim, ")"), cex.main = 1, line = 1.4)
      mtext(paste("çarpıklık", sub(".", ",", sprintf("%.2f", carpiklik(deger)),
                                   fixed = TRUE)),
            side = 3, line = 0.2, cex = 0.62, col = "#555555")
    }
  }
  mtext("Dağılımlar: log öncesi ve sonrası", outer = TRUE, side = 3,
        line = 2, adj = 0, font = 2, cex = 1.15)
  mtext("Mavi: analizde kullanılan hal. Gri: kullanılmayan hal. Çarpıklık 0'a yakınsa dağılım simetriktir.",
        outer = TRUE, side = 3, line = 0.5, adj = 0, cex = 0.75, col = "#555555")
  mtext("İl sayısı", outer = TRUE, side = 2, line = 0, cex = 0.75, col = "#555555")
}
png("cikti/histogramlar.png", width = 1900, height = 2100, res = 180)
ciz_histogram()
dev.off()

# ---------------------------------------------------------------------
# ADIM 3: Büyükşehir ve diğer iller - ortancalar ve kutu grafikleri
# ---------------------------------------------------------------------
grup <- factor(analiz$buyuksehir, levels = c(0, 1), labels = c("Diğer", "Büyükşehir"))
print(table(grup))

ortancalar <- data.frame(
  gosterge   = etiket,
  diger      = sapply(analiz[ozgun], function(x) median(x[grup == "Diğer"])),
  buyuksehir = sapply(analiz[ozgun], function(x) median(x[grup == "Büyükşehir"])),
  row.names  = NULL
)
ortancalar$fark_yuzde <- (ortancalar$buyuksehir / ortancalar$diger - 1) * 100
ortancalar <- yuvarla(ortancalar)
print(ortancalar, row.names = FALSE)
write.csv(ortancalar, "cikti/grup_ortancalari.csv", row.names = FALSE,
          fileEncoding = "UTF-8")

# Log'lu değişkenlerde kutular log ölçeğinde, eksen yazıları özgün birimde.
isaretler <- list(
  c(4, 8, 12, 16), c(20, 40, 80, 120), c(25, 50, 100, 200, 500) * 1000,
  c(0, 0.5, 1, 2, 3.5), c(15, 20, 30, 50, 70) * 1000, c(6, 10, 20, 40, 60),
  c(0, 0.5, 1, 3, 7), c(200, 300, 500, 800) * 1000, c(35, 40, 45, 50, 55),
  c(100, 300, 500, 700)
)

ciz_kutu <- function() {
  par(mfrow = c(2, 5), mar = c(2.6, 3.6, 3, 0.6), oma = c(0, 1, 4, 0),
      mgp = c(2, 0.6, 0), family = "sans")
  set.seed(123)                    # noktaların yatay dağılımı hep aynı olsun
  for (i in seq_along(model)) {
    y <- analiz[[model[i]]]
    x <- analiz[[ozgun[i]]]
    boxplot(y ~ grup, outline = FALSE, col = c("#e3e3e3", "#cce3fd"),
            border = c("#777777", "#1b64be"), axes = FALSE, xlab = "", ylab = "",
            ylim = range(y), boxwex = 0.6)
    stripchart(y ~ grup, vertical = TRUE, method = "jitter", jitter = 0.16,
               add = TRUE, pch = 16, cex = 0.7,
               col = c("#77777799", "#1b64be99"))
    t <- isaretler[[i]]
    yer <- if (!grepl("^log_", model[i])) t else if (any(x == 0)) log1p(t) else log(t)
    yazi <- if (max(t) >= 10000) paste(t / 1000, "bin") else
      format(t, decimal.mark = ",", drop0trailing = TRUE, trim = TRUE)
    axis(2, at = yer, labels = yazi, las = 1, cex.axis = 0.85, col = "#aaaaaa")
    axis(1, at = 1:2, labels = levels(grup), tick = FALSE, cex.axis = 0.95)
    title(main = sub(" \\(", "\n(", etiket[i]), cex.main = 0.95, line = 0.6)
  }
  mtext("Büyükşehirler (30) ve diğer iller (51)", outer = TRUE, side = 3,
        line = 2, adj = 0, font = 2, cex = 1.15)
  mtext("Her nokta bir il. Kutunun ortasındaki çizgi ortanca. Log alınan 7 değişkende ölçek log'ludur.",
        outer = TRUE, side = 3, line = 0.4, adj = 0, cex = 0.75, col = "#555555")
}
png("cikti/kutu_grafikleri.png", width = 2300, height = 1500, res = 180)
ciz_kutu()
dev.off()

# ---------------------------------------------------------------------
# ADIM 4: Çok değişkenli uç iller (Mahalanobis uzaklığı)
# ---------------------------------------------------------------------
# Bir ilin 10 değişkene BİRLİKTE bakıldığında merkeze uzaklığıdır.
# Değişkenler arası korelasyonu hesaba katar.
X  <- as.matrix(analiz[model])
d2 <- mahalanobis(X, center = colMeans(X), cov = cov(X))

# Veri çok değişkenli normal olsa uzaklıklar yaklaşık ki-kare(10) dağılır.
sinir_975 <- qchisq(0.975, df = 10)   # dikkat çeken
sinir_999 <- qchisq(0.999, df = 10)   # belirgin uç
cat("Sınırlar:", round(sinir_975, 2), "ve", round(sinir_999, 2), "\n")

# Uç olan ilde hangi değişkenler sıra dışı? (standart puanı en büyük 3 tanesi)
Z <- scale(X)
kisa <- sub(" \\(.*", "", etiket)
neden <- apply(Z, 1, function(z) {
  s <- order(-abs(z))[1:3]
  paste0(kisa[s], " ", sprintf("%+.1f", z[s]), collapse = "; ")
})
uc <- data.frame(il = analiz$il, uzaklik = round(d2, 1),
                 p = signif(pchisq(d2, df = 10, lower.tail = FALSE), 2),
                 duzey = ifelse(d2 > sinir_999, "belirgin uç",
                         ifelse(d2 > sinir_975, "dikkat çeken", "")),
                 en_farkli_3_degisken = neden)
uc <- uc[order(-uc$uzaklik), ]
uc <- uc[uc$duzey != "", ]
print(uc, row.names = FALSE)
write.csv(uc, "cikti/uc_iller.csv", row.names = FALSE, fileEncoding = "UTF-8")

ciz_uc <- function() {
  n <- length(d2)
  s <- order(d2)
  q <- qchisq(ppoints(n), df = 10)
  par(mar = c(4.2, 4.2, 5, 1.5), mgp = c(2.6, 0.6, 0), family = "sans")
  plot(q, d2[s], pch = 16, col = ifelse(d2[s] > sinir_975, "#1b64be", "#9a9a9a"),
       las = 1, bty = "l", xlim = c(0, max(q) * 1.08), ylim = c(0, max(d2) * 1.05),
       xlab = "Normal dağılımda beklenen uzaklık (ki-kare, sd = 10)",
       ylab = "Mahalanobis uzaklığı (kare)")
  abline(0, 1, col = "#777777")
  abline(h = c(sinir_975, sinir_999), lty = 2, col = "#dc3c3d")
  text(0, c(sinir_975, sinir_999), c("%97,5 sınırı", "%99,9 sınırı"),
       adj = c(0, -0.4), cex = 0.8, col = "#555555")
  ust <- which(d2[s] > sinir_975)
  # Yazılar çakışmasın: bazı iller sağa (4), Antalya üste (3), diğerleri sola (2)
  yon <- ifelse(analiz$il[s][ust] %in% c("İstanbul", "Şırnak", "Artvin"), 4,
         ifelse(analiz$il[s][ust] == "Antalya", 3, 2))
  text(q[ust], d2[s][ust], analiz$il[s][ust], pos = yon, cex = 0.85)
  mtext("10 değişkene birlikte bakıldığında uç iller", side = 3, line = 3,
        adj = 0, font = 2, cex = 1.2)
  mtext("Noktalar çizgiden yukarı ayrıldıkça veri normal dağılımdan uzaklaşır.",
        side = 3, line = 1.6, adj = 0, cex = 0.85, col = "#555555")
}
png("cikti/uc_iller.png", width = 1700, height = 1350, res = 180)
ciz_uc()
dev.off()

# RStudio'da çalıştırıyorsanız grafikleri ekranda da gösterir.
if (interactive()) {
  ciz_uc()
}
cat("Tamam: betimsel analiz tabloları ve grafikleri cikti/ klasöründe.\n")
