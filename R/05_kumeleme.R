# =====================================================================
# 05 - KÜMELEME
# Araştırma sorusu: İller finansal erişim ve konut piyasası göstergeleri
#                   bakımından nasıl gruplanıyor?
# Girdi : veri/analiz.csv   (önce R/01_veri_hazirlama.R çalışmış olmalı)
# Çıktı : cikti/kume_sayisi.csv/.png, cikti/kume_dendrogram.png,
#         cikti/kume_uyelik.csv, cikti/kume_profil.csv/.png,
#         cikti/kume_siluet.png
# Paket : cluster (R ile birlikte gelir, kurmak gerekmez)
# =====================================================================

library(cluster)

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
# ADIM 1: Standartlaştırma ve uzaklık
# ---------------------------------------------------------------------
# Büyükşehir statüsü kümelemede KULLANILMIYOR; yalnız 10 gösterge var.
Z <- scale(as.matrix(analiz[names(adlar)]))
dimnames(Z) <- list(analiz$il, adlar)
uzaklik <- dist(Z, method = "euclidean")

# ---------------------------------------------------------------------
# ADIM 2: Hiyerarşik kümeleme (Ward)
# ---------------------------------------------------------------------
# Ward her adımda küme içi değişkenliği en az artıran iki kümeyi birleştirir.
ward <- hclust(uzaklik, method = "ward.D2")

# Neden Ward? Birleştirme (aglomeratif) katsayısı 1'e ne kadar yakınsa
# kümelenme yapısı o kadar belirgindir; dört yöntemi karşılaştırıyoruz.
yontemler <- c(tek = "single", ortalama = "average", tam = "complete", ward = "ward")
cat("Birleştirme katsayıları:\n")
print(round(sapply(yontemler, function(y) agnes(Z, method = y)$ac), 2))

# ---------------------------------------------------------------------
# ADIM 3: Kaç küme? - dirsek ve silüet
# ---------------------------------------------------------------------
kort <- function(k) {
  set.seed(123)
  kmeans(Z, centers = k, nstart = 100, iter.max = 100)
}
sayi <- do.call(rbind, lapply(2:6, function(k) {
  km <- kort(k); w <- cutree(ward, k)
  data.frame(kume = k,
             kume_ici_kt = round(km$tot.withinss, 1),
             aciklanan_yuzde = round(100 * km$betweenss / km$totss, 1),
             siluet_kort = round(mean(silhouette(km$cluster, uzaklik)[, 3]), 2),
             siluet_ward = round(mean(silhouette(w, uzaklik)[, 3]), 2),
             boyut_kort = paste(sort(km$size, decreasing = TRUE), collapse = "/"),
             boyut_ward = paste(sort(table(w), decreasing = TRUE), collapse = "/"))
}))
print(sayi, row.names = FALSE)
write.csv(sayi, "cikti/kume_sayisi.csv", row.names = FALSE, fileEncoding = "UTF-8")

# Boşluk (gap) istatistiği: Kümeler, hiç küme olmayan rastgele veriye göre
# belirgin mi? 1 çıkarsa iller keskin gruplar değil, kademeli bir geçiş
# oluşturuyor demektir.
set.seed(123)
bosluk <- clusGap(Z, FUNcluster = kmeans, K.max = 6, B = 100, nstart = 10,
                  iter.max = 50, verbose = FALSE)$Tab
cat("Boşluk istatistiğinin önerdiği küme sayısı:",
    maxSE(bosluk[, "gap"], bosluk[, "SE.sim"], method = "Tibs2001SEmax"), "\n")

k <- 3                                  # KARAR: üç küme (gerekçe notlarda)

ciz_sayi <- function() {
  par(mfrow = c(1, 2), mar = c(4.2, 4.4, 3, 1), oma = c(0, 0, 3, 0),
      mgp = c(2.7, 0.6, 0), family = "sans")
  toplam <- c(sum(Z^2), sayi$kume_ici_kt)
  plot(1:6, toplam, type = "b", pch = 16, lwd = 2, col = "#257de0", las = 1,
       bty = "l", ylim = c(0, max(toplam)), xlab = "Küme sayısı",
       ylab = "Küme içi kareler toplamı", main = "Dirsek grafiği", cex.main = 1)
  points(k, toplam[k], cex = 2.4, lwd = 2, col = "#222222")
  plot(sayi$kume, sayi$siluet_kort, type = "b", pch = 16, lwd = 2, col = "#257de0",
       las = 1, bty = "l", ylim = c(0, 0.5), xlab = "Küme sayısı",
       ylab = "Ortalama silüet", main = "Silüet", cex.main = 1)
  lines(sayi$kume, sayi$siluet_ward, type = "b", pch = 1, lwd = 1.5, lty = 2,
        col = "#777777")
  points(k, sayi$siluet_kort[sayi$kume == k], cex = 2.4, lwd = 2, col = "#222222")
  legend("bottomleft", bty = "n", cex = 0.9, pch = c(16, 1), lty = c(1, 2),
         col = c("#257de0", "#777777"), legend = c("k-ortalamalar", "Ward"))
  mtext("Kaç küme? Siyah halka: seçilen sayı", outer = TRUE, side = 3,
        line = 1, adj = 0.02, font = 2, cex = 1.2)
}
png("cikti/kume_sayisi.png", width = 1900, height = 950, res = 180)
ciz_sayi(); invisible(dev.off())

# ---------------------------------------------------------------------
# ADIM 4: Son kümeler (k-ortalamalar) ve Ward ile karşılaştırma
# ---------------------------------------------------------------------
# Küme numaraları keyfîdir. 1 = en düşük, 3 = en yüksek genel düzey
# olacak biçimde, küme ortalamalarına göre yeniden numaralıyoruz.
sirala <- function(c) match(c, order(tapply(rowMeans(Z), c, mean)))
kume      <- sirala(kort(k)$cluster)
kume_ward <- sirala(cutree(ward, k))
names(kume) <- names(kume_ward) <- analiz$il

kume_adi <- c("1: Düşük", "2: Orta", "3: Yüksek")
kume_renk <- c("#f47230", "#00b894", "#257de0")

cat("\nKüme büyüklükleri:\n"); print(table(kume))
for (j in 1:k) cat("\nKüme", kume_adi[j], "-", paste(names(kume)[kume == j], collapse = ", "), "\n")

cat("\nİki yöntemin karşılaştırması:\n")
print(table(Ward = kume_ward, k_ortalamalar = kume))
farkli <- names(kume)[kume != kume_ward]
cat("Aynı kümede:", sum(kume == kume_ward), "/ 81. Farklı", length(farkli), "il:\n")
for (i in farkli) cat("  ", i, ": k-ortalamalar", kume[i], ", Ward", kume_ward[i], "\n")

# Uç değerlere daha dayanıklı PAM (k-medoids) ile de bakıyoruz
pam_sonuc <- pam(uzaklik, k)
kume_pam <- sirala(pam_sonuc$clustering)
cat("\nPAM ile aynı kümede:", sum(kume == kume_pam), "/ 81. PAM silüeti:",
    round(pam_sonuc$silinfo$avg.width, 2), "\n")
print(table(PAM = kume_pam, k_ortalamalar = kume))

# Dendrogram: yapraklar son kümelere göre renklendirilir
ciz_dendrogram <- function() {
  boya <- function(d) {
    if (is.leaf(d)) {
      r <- kume_renk[kume[attr(d, "label")]]
      attr(d, "nodePar") <- list(pch = NA, lab.col = r, lab.cex = 0.62)
    }
    d
  }
  par(mar = c(6.5, 4.2, 4.5, 0.5), mgp = c(2.7, 0.6, 0), family = "sans")
  plot(dendrapply(as.dendrogram(ward), boya), las = 1, ylab = "Birleşme uzaklığı")
  h <- sort(ward$height, decreasing = TRUE)
  abline(h = mean(h[c(k - 1, k)]), lty = 2, col = "#555555")
  legend("topright", bty = "n", cex = 0.9, text.col = kume_renk,
         legend = paste("Küme", kume_adi))
  mtext("Ward dendrogramı", side = 3, line = 2.8, adj = 0, font = 2, cex = 1.2)
  mtext("Kesik çizgi üç kümeye ayırır. Yazı rengi k-ortalamalar kümesidir; renk karışıyorsa iki yöntem ayrışmıştır.",
        side = 3, line = 1.4, adj = 0, cex = 0.85, col = "#555555")
}
png("cikti/kume_dendrogram.png", width = 2600, height = 1250, res = 180)
ciz_dendrogram(); invisible(dev.off())

# ---------------------------------------------------------------------
# ADIM 5: Küme profilleri
# ---------------------------------------------------------------------
ozgun <- c("sube_100b", "atm_100b", "mevduat_kb", "doviz_100b", "fiyat",
           "satis_1000", "yabanci_pay", "gsyh_kb", "istihdam", "tasit_1000")
birim <- c("100 bin kişiye", "100 bin kişiye", "TL/kişi", "100 bin kişiye", "TL/m2",
           "1000 kişiye", "%", "TL/kişi", "%", "1000 kişiye")
ortanca <- sapply(1:k, function(j) sapply(analiz[ozgun][kume == j, ], median))
ortalama <- sapply(1:k, function(j) colMeans(analiz[ozgun][kume == j, ]))
profil <- data.frame(gosterge = adlar, birim = birim, round(ortalama, 2),
                     round(ortanca, 2), row.names = NULL)
names(profil)[3:8] <- c("ort_dusuk", "ort_orta", "ort_yuksek",
                        "ortanca_dusuk", "ortanca_orta", "ortanca_yuksek")
cat("\nKüme ortalamaları ve ortancaları (özgün birimler):\n")
print(profil[c(1, 3:5)], row.names = FALSE); print(profil[c(1, 6:8)], row.names = FALSE)
write.csv(profil, "cikti/kume_profil.csv", row.names = FALSE, fileEncoding = "UTF-8")

merkez <- t(sapply(1:k, function(j) colMeans(Z[kume == j, ])))
ciz_profil <- function() {
  par(mar = c(4.2, 7.5, 5, 1), mgp = c(2.6, 0.6, 0), family = "sans")
  y <- ncol(Z):1
  plot(NA, xlim = range(merkez) * 1.1, ylim = c(0.5, ncol(Z) + 0.5), yaxt = "n",
       bty = "n", xlab = "Küme ortalaması (standart puan, 0 = 81 ilin ortalaması)", ylab = "")
  segments(min(merkez) * 1.1, y, max(merkez) * 1.1, y, col = "#eeeeee")
  abline(v = 0, col = "#999999")
  for (j in 1:k) points(merkez[j, ], y, pch = c(15, 16, 17)[j], cex = 1.6, col = kume_renk[j])
  axis(2, at = y, labels = colnames(Z), las = 1, tick = FALSE, line = -0.5)
  legend("top", horiz = TRUE, bty = "n", inset = c(0, -0.09), xpd = NA,
         pch = c(15, 16, 17), col = kume_renk, cex = 0.95,
         legend = paste0("Küme ", kume_adi, " (", table(kume), " il)"))
  mtext("Kümelerin profili", side = 3, line = 3.2, adj = 0, font = 2, cex = 1.2)
}
png("cikti/kume_profil.png", width = 1700, height = 1250, res = 180)
ciz_profil(); invisible(dev.off())

# ---------------------------------------------------------------------
# ADIM 6: Silüet - iller kümesine ne kadar uyuyor?
# ---------------------------------------------------------------------
# 1'e yakın: kümesine iyi oturuyor. 0 civarı: iki kümenin sınırında.
# Negatif: komşu kümeye daha yakın.
sil <- silhouette(kume, uzaklik)
uyelik <- data.frame(il = analiz$il, buyuksehir = analiz$buyuksehir, kume = kume,
                     kume_ward = kume_ward, siluet = round(sil[, 3], 2),
                     komsu_kume = sil[, 2], row.names = NULL)
write.csv(uyelik, "cikti/kume_uyelik.csv", row.names = FALSE, fileEncoding = "UTF-8")
cat("\nOrtalama silüet:", round(mean(sil[, 3]), 2), "\n")
print(round(tapply(sil[, 3], kume, mean), 2))
cat("Silüeti negatif iller:\n")
print(uyelik[sil[, 3] < 0, c("il", "kume", "siluet", "komsu_kume")], row.names = FALSE)

ciz_siluet <- function() {
  s <- order(kume, -sil[, 3])
  par(mar = c(6, 4.2, 4.5, 0.5), mgp = c(2.7, 0.6, 0), family = "sans")
  bosluklar <- c(0.2, ifelse(diff(kume[s]) > 0, 2.2, 0.2))
  x <- barplot(sil[s, 3], col = kume_renk[kume[s]], border = NA, space = bosluklar,
               las = 1, ylim = c(-0.15, 0.7), ylab = "Silüet")
  text(x, par("usr")[3], analiz$il[s], srt = 90, adj = c(1.05, 0.5), xpd = NA, cex = 0.62)
  abline(h = mean(sil[, 3]), lty = 2, col = "#555555")
  orta <- tapply(x, kume[s], mean)
  text(orta, 0.67, paste0("Küme ", kume_adi, "\nort. ",
       sub(".", ",", sprintf("%.2f", tapply(sil[, 3], kume, mean)), fixed = TRUE)), cex = 0.9)
  mtext("İller kümelerine ne kadar uyuyor?", side = 3, line = 2.8, adj = 0, font = 2, cex = 1.2)
  mtext("Kesik çizgi genel ortalama. Negatif değer: il komşu kümeye daha yakın.",
        side = 3, line = 1.4, adj = 0, cex = 0.85, col = "#555555")
}
png("cikti/kume_siluet.png", width = 2600, height = 1150, res = 180)
ciz_siluet(); invisible(dev.off())

# ---------------------------------------------------------------------
# ADIM 7: Küme x büyükşehir (yalnız betimsel)
# ---------------------------------------------------------------------
# Bu tablo kümeleri "doğrulamaz"; yalnız dağılımı gösterir.
cat("\nKüme x büyükşehir:\n")
print(table(kume = kume, buyuksehir = analiz$buyuksehir))

if (interactive()) ciz_profil()
cat("\nTamam: kümeleme tabloları ve grafikleri cikti/ klasöründe.\n")
