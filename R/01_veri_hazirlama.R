# =====================================================================
# 01 - VERİ HAZIRLAMA
# Girdi : veri/ham_veri.csv   (81 il, 11 ham gösterge)
# Çıktı : veri/analiz.csv     (sınıf değişkeni + 10 gösterge + log halleri)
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
# ADIM 3: 10 göstergeyi hazırla (il büyüklüğüne bağlı olanları orana çevir)
# ---------------------------------------------------------------------
analiz <- data.frame(
  il          = ham$il,
  buyuksehir  = ham$buyuksehir,
  # Finansal erişim (4)
  sube_100b   = ham$sube  / ham$nufus * 100000,      # 100 bin kişiye şube
  atm_100b    = ham$atm   / ham$nufus * 100000,      # 100 bin kişiye ATM
  mevduat_kb  = ham$mevduat * 1000000 / ham$nufus,   # kişi başı mevduat (TL)
  doviz_100b  = ham$doviz / ham$nufus * 100000,      # 100 bin kişiye döviz bürosu
  # Konut piyasası (3)
  fiyat       = ham$fiyat,                           # TL/m2 (zaten birim fiyat)
  satis_1000  = ham$satis / ham$nufus * 1000,        # 1000 kişiye satış
  yabanci_pay = ham$yabanci / ham$satis * 100,       # yabancı payı (%)
  # Ekonomik yapı (3)
  gsyh_kb     = ham$gsyh_kb,                         # TL/kişi (zaten kişi başı)
  istihdam    = ham$istihdam,                        # % (zaten oran)
  tasit_1000  = ham$tasit / ham$nufus * 1000         # 1000 kişiye taşıt
)

gostergeler <- c("sube_100b", "atm_100b", "mevduat_kb", "doviz_100b",
                 "fiyat", "satis_1000", "yabanci_pay",
                 "gsyh_kb", "istihdam", "tasit_1000")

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
# Kural: Log, çarpıklığı sıfıra yaklaştırıyorsa uygula, yoksa uygulama.
carpiklik <- function(x) mean((x - mean(x))^3) / sd(x)^3

# İçinde sıfır olan göstergede log(0) tanımsızdır; orada log1p = log(1 + x).
log_al <- function(x) if (any(x == 0)) log1p(x) else log(x)

colSums(analiz[gostergeler] == 0)  # sıfır içeren göstergeler

carpiklik_tablosu <- data.frame(
  gosterge = gostergeler,
  ozgun    = sapply(analiz[gostergeler], carpiklik),
  loglu    = sapply(analiz[gostergeler], function(x) carpiklik(log_al(x))),
  row.names = NULL
)
carpiklik_tablosu$karar <- ifelse(
  abs(carpiklik_tablosu$loglu) < abs(carpiklik_tablosu$ozgun),
  "log", "özgün"
)
print(carpiklik_tablosu, digits = 2)

# Beklenen karar: şube, istihdam ve taşıt özgün; diğer yedisi log'lu.
stopifnot(identical(
  carpiklik_tablosu$gosterge[carpiklik_tablosu$karar == "özgün"],
  c("sube_100b", "istihdam", "tasit_1000")
))

analiz$log_atm     <- log_al(analiz$atm_100b)
analiz$log_mevduat <- log_al(analiz$mevduat_kb)
analiz$log_doviz   <- log_al(analiz$doviz_100b)    # sıfır var: log1p
analiz$log_fiyat   <- log_al(analiz$fiyat)
analiz$log_satis   <- log_al(analiz$satis_1000)
analiz$log_yabanci <- log_al(analiz$yabanci_pay)   # sıfır var: log1p
analiz$log_gsyh    <- log_al(analiz$gsyh_kb)

# Sonraki bütün analizlerde kullanılacak 10 değişken:
model_degiskenleri <- c("sube_100b", "log_atm", "log_mevduat", "log_doviz",
                        "log_fiyat", "log_satis", "log_yabanci",
                        "log_gsyh", "istihdam", "tasit_1000")

# ---------------------------------------------------------------------
# ADIM 5: Son kontrol ve kaydet
# ---------------------------------------------------------------------
stopifnot(
  nrow(analiz) == 81,
  length(model_degiskenleri) == 10,
  !anyNA(analiz),
  all(is.finite(as.matrix(analiz[c(gostergeler, model_degiskenleri)])))
)

write.csv(analiz, "veri/analiz.csv", row.names = FALSE, fileEncoding = "UTF-8")

cat("Tamam: veri/analiz.csv yazıldı,", nrow(analiz), "il,",
    ncol(analiz), "sütun.\n")
