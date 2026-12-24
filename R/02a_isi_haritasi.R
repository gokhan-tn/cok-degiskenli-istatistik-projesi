# =====================================================================
# 02a - ISI HARİTALARI
# Girdi : veri/analiz.csv   (önce R/01_veri_hazirlama.R çalışmış olmalı)
# Çıktı : cikti/isi_haritasi_korelasyon.png  (göstergeler arası ilişki)
#         cikti/isi_haritasi_iller.png       (81 il x 10 gösterge)
# Ek paket gerekmez.
# =====================================================================

if (!file.exists("veri/analiz.csv")) {
  stop("veri/analiz.csv bulunamadı. Önce R/01_veri_hazirlama.R çalıştırın.")
}
analiz <- read.csv("veri/analiz.csv", fileEncoding = "UTF-8")
dir.create("cikti", showWarnings = FALSE)

# Modelde kullanılan 10 değişken ve grafikte görünecek adları
adlar <- c(
  sube_100b = "Şube", log_atm = "ATM", log_mevduat = "Mevduat",
  log_doviz = "Döviz bürosu",
  log_fiyat = "Konut fiyatı", log_satis = "Satış", log_yabanci = "Yabancı payı",
  log_gsyh = "GSYH", istihdam = "İstihdam", tasit_1000 = "Taşıt"
)
X <- as.matrix(analiz[names(adlar)])
dimnames(X) <- list(analiz$il, adlar)

# ---------------------------------------------------------------------
# 1) KORELASYON ISI HARİTASI
# Soru: Hangi göstergeler birlikte artıp azalıyor?
# ---------------------------------------------------------------------
R <- cor(X)                        # Pearson korelasyonu
print(round(R, 2))
stopifnot(all(R > 0))              # hepsi pozitif: tek renkli skala (0-1) yeterli

mavi <- colorRampPalette(c("#ffffff", "#cce3fd", "#84b9f3", "#338ced",
                           "#1b64be", "#0e3d7e"))(100)

ciz_korelasyon <- function() {
  p <- ncol(R)
  par(mar = c(1.5, 8, 6, 1), family = "sans")
  plot(NA, xlim = c(0.5, p + 0.5), ylim = c(p + 0.5, 1.1),
       axes = FALSE, xlab = "", ylab = "", xaxs = "i", yaxs = "i")
  for (i in 2:p) for (j in 1:(i - 1)) {      # yalnız alt üçgen (simetrik)
    r <- R[i, j]
    rect(j - 0.48, i - 0.48, j + 0.48, i + 0.48,
         col = mavi[max(1, ceiling(r * 100))], border = NA)
    text(j, i, sub(".", ",", sprintf("%.2f", r), fixed = TRUE),
         col = if (r > 0.55) "white" else "#222222", cex = 1)
  }
  axis(2, at = 2:p, labels = colnames(R)[2:p], las = 1, tick = FALSE, line = -0.6)
  text(1:(p - 1), 1:(p - 1) + 0.4, colnames(R)[1:(p - 1)],
       srt = 40, adj = c(0, 0), xpd = NA)
  mtext("Göstergeler arası korelasyon", side = 3, line = 4, adj = 0,
        at = -1.4, font = 2, cex = 1.35)
  mtext("81 il, Pearson. Koyu renk = daha güçlü ilişki. 0: ilişki yok, 1: tam ilişki",
        side = 3, line = 2.7, adj = 0, at = -1.4, cex = 0.95, col = "#555555")
}

# ---------------------------------------------------------------------
# 2) İLLER x GÖSTERGELER ISI HARİTASI
# Soru: Hangi il hangi göstergede ülke ortalamasının üstünde / altında?
# ---------------------------------------------------------------------
# Birimler farklı olduğu için standartlaştırıyoruz:
# 0 = il ortalaması, +1 = ortalamanın 1 standart sapma üstü.
Z <- scale(X)

# İller, 10 standart puanın ortalamasına göre sıralanır (yalnız görsel sıra).
Z <- Z[order(-rowMeans(Z)), ]

# Renk +-2,5 ile sınırlı; daha uç değerler en koyu renkle gösterilir.
sinir <- 2.5
print(sum(abs(Z) > sinir))         # sınırı aşan hücre sayısı
iki_yon <- colorRampPalette(c("#a11d1e", "#dc3c3d", "#f0a3a3", "#efefef",
                              "#84b9f3", "#257de0", "#0e3d7e"))(101)
renk <- function(z) {
  z <- pmax(-sinir, pmin(sinir, z))
  iki_yon[round((z + sinir) / (2 * sinir) * 100) + 1]
}

ciz_iller <- function() {
  n <- nrow(Z)
  # Boyutlar arasında küçük boşluk: 4 finansal, 3 konut, 3 ekonomik
  x <- c(1:4, 5:7 + 0.3, 8:10 + 0.6)
  par(mar = c(5, 8.5, 9.5, 1), family = "sans")
  plot(NA, xlim = c(0.5, 11.1), ylim = c(n + 0.5, 0.5),
       axes = FALSE, xlab = "", ylab = "", xaxs = "i", yaxs = "i")
  for (j in 1:10) {
    rect(x[j] - 0.48, 1:n - 0.46, x[j] + 0.48, 1:n + 0.46,
         col = renk(Z[, j]), border = NA)
  }
  axis(2, at = 1:n, labels = rownames(Z), las = 1, tick = FALSE,
       line = -0.7, cex.axis = 0.82, gap.axis = -1)
  text(x, -0.2, colnames(Z), srt = 40, adj = c(0, 0), xpd = NA, cex = 0.95)
  mtext(c("Finansal erişim", "Konut piyasası", "Ekonomik yapı"), side = 3,
        line = 4.1, at = c(2.5, 6.3, 9.6), font = 2, cex = 0.95)
  mtext("81 ilin finansal, konut ve ekonomik profili", side = 3, line = 7.4,
        adj = 0, at = -1.3, font = 2, cex = 1.35)
  mtext("Mavi: il ortalamasının üstü. Kırmızı: altı. İller ortalama puana göre sıralı.",
        side = 3, line = 5.9, adj = 0, at = -1.3, cex = 0.9, col = "#555555")
  # Renk anahtarı
  k <- seq(3, 8, length.out = 102)
  rect(k[-102], n + 2.2, k[-1], n + 3.4, col = iki_yon, border = NA, xpd = NA)
  text(c(3, 5.5, 8), n + 4.4, c("-2,5 ve altı", "0", "+2,5 ve üstü"),
       xpd = NA, cex = 0.85)
  text(5.5, n + 5.7, "Standart sapma", xpd = NA, cex = 0.85, col = "#555555")
}

# ---------------------------------------------------------------------
# 3) Dosyaya kaydet ve RStudio'da göster
# ---------------------------------------------------------------------
png("cikti/isi_haritasi_korelasyon.png", width = 1700, height = 1500, res = 180)
ciz_korelasyon()
dev.off()

png("cikti/isi_haritasi_iller.png", width = 1700, height = 3000, res = 180)
ciz_iller()
dev.off()

if (interactive()) ciz_korelasyon()  # iller haritası uzun: PNG dosyasından bakın
cat("Tamam: iki ısı haritası cikti/ klasörüne kaydedildi.\n")
