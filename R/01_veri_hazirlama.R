# =====================================================================
# 01 - VERİ HAZIRLAMA
# Girdi : veri/ham_veri.csv   (81 il, 11 ham gösterge)
# Çıktı : veri/analiz.csv     (sınıf değişkeni + 6 gösterge + log halleri)
#
# Çalıştırma: proje.Rproj dosyasını RStudio ile açın, sonra bu dosyayı
# baştan sona satır satır (Ctrl/Cmd + Enter) çalıştırın.
# Ek paket gerekmez. Gerekçeler: rapor/veri_hazirlama_notlari.md
# =====================================================================

# Çalışma klasörü doğru mu?
if (!file.exists("veri/ham_veri.csv")) {
  stop("veri/ham_veri.csv bulunamadı. Önce proje.Rproj dosyasını açın.")
}

# ---------------------------------------------------------------------
# ADIM 1: Veriyi oku ve kontrol et
# ---------------------------------------------------------------------
ham <- read.csv("veri/ham_veri.csv", fileEncoding = "UTF-8")

str(ham)

# Aşağıdaki koşullardan biri sağlanmazsa kod burada durur.
stopifnot(
  nrow(ham) == 81,                 # 81 il var
  !anyDuplicated(ham$il),          # tekrarlanan il yok
  !anyNA(ham),                     # eksik değer yok
  all(ham$nufus > 0),              # nüfusa böleceğiz, sıfır olamaz
  all(ham$satis > 0),              # satışa böleceğiz, sıfır olamaz
  all(ham$yabanci <= ham$satis)    # yabancıya satış toplamı aşamaz
)

# ---------------------------------------------------------------------
# ADIM 2: Sınıf değişkenini ekle (1 = büyükşehir, 0 = diğer)
# ---------------------------------------------------------------------
buyuksehirler <- c(
  "Adana", "Ankara", "Antalya", "Aydın", "Balıkesir", "Bursa", "Denizli",
  "Diyarbakır", "Erzurum", "Eskişehir", "Gaziantep", "Hatay", "İstanbul",
  "İzmir", "Kahramanmaraş", "Kayseri", "Kocaeli", "Konya", "Malatya",
  "Manisa", "Mardin", "Mersin", "Muğla", "Ordu", "Sakarya", "Samsun",
  "Şanlıurfa", "Tekirdağ", "Trabzon", "Van"
)

# Yazım hatası olursa eşleşmeyen il kalır; bunu kontrol ediyoruz.
stopifnot(length(buyuksehirler) == 30, all(buyuksehirler %in% ham$il))

ham$buyuksehir <- ifelse(ham$il %in% buyuksehirler, 1, 0)

table(ham$buyuksehir)              # beklenen: 0 -> 51, 1 -> 30

# Nüfus neden modele girmiyor? İki grubun nüfus aralığı neredeyse ayrık:
tapply(ham$nufus, ham$buyuksehir, range)

# ---------------------------------------------------------------------
# ADIM 3: Ham sayıları orana çevir
# ---------------------------------------------------------------------
analiz <- data.frame(
  il          = ham$il,
  buyuksehir  = ham$buyuksehir,
  # Finansal erişim
  sube_100b   = ham$sube / ham$nufus * 100000,       # 100 bin kişiye şube
  atm_100b    = ham$atm  / ham$nufus * 100000,       # 100 bin kişiye ATM
  mevduat_kb  = ham$mevduat * 1000000 / ham$nufus,   # kişi başı mevduat (TL)
  # Konut piyasası
  fiyat       = ham$fiyat,                           # TL/m2 (zaten birim fiyat)
  satis_1000  = ham$satis / ham$nufus * 1000,        # 1000 kişiye satış
  yabanci_pay = ham$yabanci / ham$satis * 100        # yabancı payı (%)
)

gostergeler <- c("sube_100b", "atm_100b", "mevduat_kb",
                 "fiyat", "satis_1000", "yabanci_pay")

summary(analiz[gostergeler])

# Oranın etkisi: ham sayı ile oran farklı şey söylüyor
data.frame(
  il        = ham$il,
  sube      = ham$sube,
  sube_100b = round(analiz$sube_100b, 1)
)[ham$il %in% c("İstanbul", "Artvin", "Şanlıurfa"), ]

# ---------------------------------------------------------------------
# ADIM 4: Log dönüşümü
# ---------------------------------------------------------------------
# Yabancı payı bazı illerde sıfır; log(0) tanımsız olduğu için
# o değişkende log1p(x) = log(1 + x) kullanıyoruz.
sum(analiz$yabanci_pay == 0)       # payı sıfır olan il sayısı

analiz$log_sube    <- log(analiz$sube_100b)
analiz$log_atm     <- log(analiz$atm_100b)
analiz$log_mevduat <- log(analiz$mevduat_kb)
analiz$log_fiyat   <- log(analiz$fiyat)
analiz$log_satis   <- log(analiz$satis_1000)
analiz$log_yabanci <- log1p(analiz$yabanci_pay)

log_gostergeler <- c("log_sube", "log_atm", "log_mevduat",
                     "log_fiyat", "log_satis", "log_yabanci")

# Log işe yaradı mı? Çarpıklık 0'a yaklaştıkça dağılım simetrikleşir.
carpiklik <- function(x) mean((x - mean(x))^3) / sd(x)^3

carpiklik_tablosu <- data.frame(
  gosterge = gostergeler,
  once     = round(sapply(analiz[gostergeler], carpiklik), 2),
  sonra    = round(sapply(analiz[log_gostergeler], carpiklik), 2),
  row.names = NULL
)
print(carpiklik_tablosu)
# Not: Şube oranında log çarpıklığı azaltmıyor (0.11 -> -0.63). Bütün
# göstergeler aynı ölçekte yorumlansın diye yine de log alıyoruz; log'suz
# hali de dosyada duruyor ve 9. görevde karşılaştırılacak.

# ---------------------------------------------------------------------
# ADIM 5: Son kontrol ve kaydet
# ---------------------------------------------------------------------
stopifnot(
  nrow(analiz) == 81,
  !anyNA(analiz),
  all(is.finite(as.matrix(analiz[c(gostergeler, log_gostergeler)])))
)

write.csv(analiz, "veri/analiz.csv", row.names = FALSE, fileEncoding = "UTF-8")

cat("Tamam: veri/analiz.csv yazıldı,", nrow(analiz), "il,",
    ncol(analiz), "sütun.\n")
