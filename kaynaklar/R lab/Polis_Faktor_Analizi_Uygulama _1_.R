# IST 4037 - FAKTOR ANALIZI UYGULAMASI
# Veri seti: Polis
# Kodlama: ASCII

# Paketler kurulu degilse bu satiri bir kez calistirin:
# install.packages(c("readxl", "psych", "GPArotation", "MVN"))
library(readxl)
library(psych)
library(GPArotation)
library(MVN)

# 1. Veriyi okuyalim.
polis <- as.data.frame(read_excel(file.choose(), sheet = "Veri"))
names(polis) <- trimws(names(polis))
# Excel sutun adlarindaki Turkce harfleri ASCII karsiliklarina cevir.
names(polis) <- chartr(
  "\u00e7\u011f\u0131\u00f6\u015f\u00fc\u00c7\u011e\u0130\u00d6\u015e\u00dc",
  "cgiosuCGIOSU", names(polis)
)
head(polis)

# 2. Analizde kullanacagimiz sayisal degiskenleri secelim.
polis2 <- subset(polis, select = -c(No, mezun, cinsiyet, irk))
rownames(polis2) <- polis$No
dim(polis2)
names(polis2)
summary(polis2)
colSums(is.na(polis2))

# 3. Kovaryans ve korelasyon matrislerini inceleyelim.
S <- cov(polis2)
R <- cor(polis2)
round(S, 2)
round(R, 2)
corPlot(R, numbers = FALSE, main = "Korelasyon matrisi")
pairs(polis2[, c("boy", "kilo", "gogus", "yag")])

# 4. Aykiri gozlemleri inceleyelim. Gozlemleri otomatik olarak silmiyoruz.
boxplot(scale(polis2), las = 2, main = "Standartlastirilmis degiskenler")
boxplot(polis2$kilo, main = "Kilo")
boxplot.stats(polis2$kilo)$out
which(polis2$kilo %in% boxplot.stats(polis2$kilo)$out)

# 5. Cok degiskenli normalligi degerlendirelim.
# Bu komut MVN paketinin 6.3 surumundeki Mardia testidir.
MVN::mardia(polis2)
uzaklik <- sqrt(mahalanobis(polis2, colMeans(polis2), S))
kuramsal <- sqrt(qchisq(ppoints(nrow(polis2)), df = ncol(polis2)))
plot(kuramsal, sort(uzaklik), xlab = "Kuramsal uzaklik",
     ylab = "Mahalanobis uzakligi", main = "Normallik Q-Q grafigi")
abline(0, 1, col = "red")

# 6. Bartlett kuresellik testi ve KMO olcusune bakalim.
cortest.bartlett(R, n = nrow(polis2))
KMO(R)

# 7. Korelasyon matrisinin ozdeger ve ozvektorlerini elde edelim.
oz <- eigen(R)
oz$values
oz$vectors[, 1:5]

# 8. Faktor sayisini ozdegerler, yamac grafigi ve paralel analizle degerlendirelim.
sum(oz$values > 1)
plot(oz$values, type = "b", xlab = "Sira", ylab = "Ozdeger")
abline(h = 1, col = "red", lty = 2)
set.seed(2026)
fa.parallel(R, n.obs = nrow(polis2), fm = "ml", fa = "fa",
            n.iter = 200, quant = 0.95)

# 9. Temel bilesenler yaklasimiyla bes boyutlu cozumu gorelim.
tba <- principal(polis2, nfactors = 5, rotate = "none")
tba

# 10. Temel eksenler ve en cok olabilirlik yontemlerini uygulayalim.
polis_pa <- fa(polis2, nfactors = 5, fm = "pa", rotate = "none")
polis_pa
polis_pa$communality
polis_fctr <- fa(polis2, nfactors = 5, fm = "ml", rotate = "none",
                 scores = "regression")
polis_fctr
# Ayni ML cozumu factanal() ile de elde edilebilir:
# factanal(polis2, factors = 5, rotation = "none", scores = "regression")

# 11. Dondurulmemis faktor yuklerini inceleyelim.
L_mle <- unclass(polis_fctr$loadings)
round(L_mle, 3)

# 12. Ortak ve ozel varyanslari hesaplayalim.
communality <- rowSums(L_mle^2)
pissi <- polis_fctr$uniquenesses
round(cbind(Ortak_varyans = communality, Ozel_varyans = pissi), 4)
L_mle["kilo", ]^2
sum(L_mle["kilo", ]^2)
1 - sum(L_mle["kilo", ]^2)

# 13. Her faktorun toplam varyansa katkisini bulalim.
colSums(L_mle^2)
100 * colSums(L_mle^2) / ncol(polis2)
100 * sum(L_mle^2) / ncol(polis2)

# 14. Yeniden uretilen korelasyonlari ve artik matrisi bulalim.
Psi <- diag(pissi)
Reproduced <- L_mle %*% t(L_mle) + Psi
residual <- R - Reproduced
round(Reproduced, 3)
round(residual, 3)
R["kilo", "yag"]
Reproduced["kilo", "yag"]
residual["kilo", "yag"]

# 15. Modelin uyumunu degerlendirelim.
polis_fctr$STATISTIC
polis_fctr$dof
polis_fctr$PVAL
polis_fctr$rms
polis_fctr$RMSEA
polis_fctr$TLI
polis_fctr$BIC

# 16. Varimax, Equamax ve Promax dondurmelerini uygulayalim.
polis_varimax <- fa(polis2, nfactors = 5, fm = "ml", rotate = "varimax")
polis_equamax <- fa(polis2, nfactors = 5, fm = "ml", rotate = "equamax")
polis_promax <- fa(polis2, nfactors = 5, fm = "ml", rotate = "promax",
                   scores = "tenBerge")
print(polis_varimax$loadings, cutoff = 0, digits = 3)
print(polis_equamax$loadings, cutoff = 0, digits = 3)
print(polis_promax$loadings, cutoff = 0, digits = 3)

# 17. Varimax donusumunu L* = LT biciminde gosterelim.
dondurme <- varimax(L_mle)
T <- dondurme$rotmat
L_donmus <- L_mle %*% T
round(T, 3)
round(L_donmus, 3)
L_varimax <- unclass(polis_varimax$loadings)
h2_varimax <- rowSums(L_varimax^2)
round(cbind(Once = communality, Sonra = h2_varimax), 4)

# 18. Yuk grafiklerini karsilastiralim. Grafiklerde yalnizca ilk iki sutun var.
fa.plot(polis_fctr, labels = names(polis2), choose = c(1, 2),
        xlim = c(-1, 1), ylim = c(-1, 1), main = "Dondurme oncesi")
fa.plot(polis_varimax, labels = names(polis2), choose = c(1, 2),
        xlim = c(-1, 1), ylim = c(-1, 1), main = "Varimax sonrasi")
fa.plot(polis_equamax, labels = names(polis2), choose = c(1, 2),
        xlim = c(-1, 1), ylim = c(-1, 1), main = "Equamax sonrasi")

# 19. Biplotlarda gozlemler ile degiskenleri birlikte gorelim.
# cutl = 0.20, bu iki sutunda zayif kalan degiskenlerin etiketlerini gizler.
biplot(polis_fctr, choose = c(1, 2), main = "Dondurme oncesi biplot",
       cex = c(0.5, 0.7), cutl = 0.20)
biplot(polis_varimax, choose = c(1, 2), main = "Varimax biplot",
       cex = c(0.5, 0.7), cutl = 0.20)
biplot(polis_promax, choose = c(1, 2), main = "Promax biplot",
       cex = c(0.5, 0.7), cutl = 0.20,
       xlim.f = c(-1.3, 1.3), ylim.f = c(-1.3, 1.3))

# 20. Promax cozumunde faktorler arasi korelasyonlara bakalim.
round(polis_promax$Phi, 3)
polis_promax$communality
# Egik dondurmede ortak varyans, oruntu yuklerinin kareleri toplanarak bulunmaz.

# 21. Varimax yuklerine gore faktorlere ad verelim.
round(L_varimax, 3)
faktor_adlari <- c("Vucut yagliligi",
                   "Beden buyuklugu ve solunum kapasitesi",
                   "Reaksiyon ve koordinasyon",
                   "Kardiyovaskuler yanit",
                   "Gogus cevresi ve vucut kutlesi (gecici)")
names(faktor_adlari) <- colnames(L_varimax)
faktor_adlari

# 22. Diyagramda her degiskenin en buyuk yukunu gosterelim (|yuk| > 0.40).
fa.diagram(polis_varimax, cut = 0.40, simple = TRUE, digits = 2, cex = 0.7,
           rsize = 0.5,
           main = "Varimax faktor yapisi")

# 23. Faktor puanlarini inceleyelim ve kaydedelim.
puanlar <- polis_varimax$scores
head(puanlar)
plot(puanlar[, 1], puanlar[, 2], xlab = "Birinci faktor puani",
     ylab = "Ikinci faktor puani", main = "Gozlemlerin faktor puanlari")
text(puanlar[, 1], puanlar[, 2], labels = polis$No, pos = 3, cex = 0.6)
puanlar_promax <- factor.scores(polis2, polis_promax, method = "tenBerge")
head(puanlar_promax$scores)
round(cor(puanlar_promax$scores), 3)
write.csv(data.frame(No = polis$No, puanlar), "Polis_Faktor_Puanlari.csv",
          row.names = FALSE)

# 24. Iki tahmin yontemini ayni dondurmeyle karsilastiralim.
polis_pa_varimax <- fa(polis2, nfactors = 5, fm = "pa", rotate = "varimax")
factor.congruence(polis_pa_varimax, polis_varimax)
# Diger cikarim secenekleri ayni komutta fm = "ols", "uls", "minres" veya "alpha".

# 25. Bir degisken cikarildiginda cozumun degisimini inceleyelim.
# Bu ayri bir duyarlilik denemesidir; polis2 ve ana model korunur.
polis3 <- subset(polis2, select = -reaksiyon)
KMO(polis3)
polis3_fa <- fa(polis3, nfactors = 5, fm = "ml", rotate = "varimax")
polis3_fa
