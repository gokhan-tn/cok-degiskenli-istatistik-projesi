# IST4037 — Lab1: Matris işlemleri, vektörler ve uzaklıklar
# Dr. Hanife Taylan Selamlar | 2026–2027 Güz

eski_par <- par(no.readonly = TRUE)

# Yardımcı hesaplamalar
vektor_normu <- function(v) sqrt(sum(v^2))
vektor_kosinusu <- function(a, b) {
  stopifnot(length(a) == length(b), all(is.finite(a)), all(is.finite(b)))
  payda <- vektor_normu(a) * vektor_normu(b)
  if (payda == 0) stop("Sıfır vektörünün açısı tanımlı değildir.")
  max(-1, min(1, sum(a * b) / payda))
}
vektor_acisi <- function(a, b) acos(vektor_kosinusu(a, b)) # Radyan

# Üç bileşenin tümünü kullanan 3B vektör şeması (2B izdüşüm).
# Açılar şema üzerinden ölçülmez; gerçek 3B koordinatlardan hesaplanır.
vektorleri_ciz3 <- function(V, baslik) {
  stopifnot(is.matrix(V), nrow(V) == 3)
  P <- rbind(c(1, 0, -0.55), c(0, 1, -0.45))
  Q <- P %*% V
  eksen <- max(abs(V), 1) * 1.15
  U <- P %*% (diag(3) * eksen)
  renk <- c("#0072B2", "#D55E00")
  plot(0, 0, type = "n", asp = 1,
       xlim = range(c(0, Q[1, ], U[1, ])) * 1.3,
       ylim = range(c(0, Q[2, ], U[2, ])) * 1.3,
       axes = FALSE, xlab = "", ylab = "", main = baslik)
  arrows(0, 0, U[1, ], U[2, ], length = 0.08, col = "grey50")
  text(U[1, ], U[2, ], labels = c("Bileşen 1", "Bileşen 2", "Bileşen 3"), pos = 3, cex = 0.8)
  for (k in seq_len(ncol(V))) {
    arrows(0, 0, Q[1, k], Q[2, k], length = 0.12,
           lwd = 2, col = renk[(k - 1) %% 2 + 1])
  }
  ad <- colnames(V)
  if (is.null(ad)) ad <- paste("Vektör", seq_len(ncol(V)))
  legend("topleft", legend = ad, col = rep(renk, length.out = ncol(V)),
         lwd = 2, bty = "n", cex = 0.8)
  mtext("3B vektörlerin izdüşümü; açı hesabında üç bileşen de kullanılır.", side = 1, line = 0, cex = 0.7)
}



#Matrix Algebra in R

# Satır sayısı 10, sütun sayısı 3 olan dikdörtgen bir matris oluşturmak
set.seed(222)   # Her zaman rastgele bir başlangıç değeri ayarlayın (aynı değerleri elde edebilmek için)
A <- matrix(runif(30), nrow=10, ncol=3)
B <- matrix(runif(15), nrow=3, ncol=5)
C<-matrix(runif(16), nrow=4, ncol=4)
# Is A a matrix?
is.matrix(A)
# Dimensions of matrix A
dim(A) # Number of rows or columns of A
nrow(A)
ncol(A)
# Assign row and column names to A
rownames(A) <- 1:10
colnames(A) <- c("a1", "a2", "a3")
# Find the class of object 'A'
class(A) # "matrix" ve "array"
# Find the type of 'A'  (numeric or double)
typeof(A)
# Show the first few rows of 'A'
head(A)
# VERY useful!
# Show the last few rows of 'A'
tail(A)
# Summarize 'A'
summary(A)
# Show row '2' of 'A' (only)
A[2,] # Boyut bilgisi olmayan R vektörü
A[2, , drop = FALSE] # 1 × 3 satır matrisi
# Show columns 2 & 3 of 'A' (only)
A[,2:3]
# Matrix Multiplication: AB ()
 A %*% B # (10 × 3)(3 × 5) = 10 × 5
 # Eleman bazında çarpım ile matris çarpımı farklıdır.
 A * A              # 10 × 3; karşılıklı elemanların çarpımı
 A %*% t(A)         # 10 × 10; satır vektörlerinin iç çarpımları
 # Transpose of B: B'
 t(B)
 # Matrix Product: B'A'
 t(B) %*% t(A)
 # Scalar multiplication
 5 * B
 B * 5


 # Extract diagonal elements of a square matrix
 diag(C)  # C is a square matrix
 # Trace of a square matrix
 sum(diag(C))
 # Determinant of a square matrix
 det(C)
 # Create a 5x5 identity matrix
 I <- diag(5)
 # Inverse of a square matrix
 solve(C)
 # Singular value decomposition (SVD)
 svd(A)
 # Eigendecomposition (of a symmetric matrix)
 eigen( C %*% t(C))

 # Sum of elements by rows
 rowSums(A)
 # Sum of elements by columns
 colSums(A)
 # Mean of elements by rows
 rowMeans(A)
 # Mean of elements by columns
 colMeans(A)
 # Combine matrices (horiz)
 D <- matrix(1:20, nrow = 10, ncol = 2)
 cbind(A, D) # Satır sayıları eşit: 10 × 5
 # Combine matrices (vert)
 E <- matrix(1:6, nrow = 2, ncol = 3)
 rbind(A, E) # Sütun sayıları eşit: 12 × 3
 #Test if object is a matrix
 is.matrix(A)
 #Change type to Matrix
 as.matrix(A)
 # Center matrix A
 scale(A, scale=FALSE) # Centering, no scaling # Standardize A: variables with mean=0, var=1
 scale(A)  # Centering and scaling are defaults
 # Elements as fraction of the total sum
 prop.table(A)
 # Elements as fraction of rows margin
 prop.table(A, 1)
 # Elements as fraction of columns margin
 prop.table(A, 2)

 # Sum of elements by rows
 apply(A, 1, sum)
 # Sum of elements by columns
 apply(A, 2, sum)
 # Standard deviation of elements by rows
 apply(A, 1, sd)
 # Standard deviation of elements by columns
 apply(A, 2, sd)
 # Maximum of elements by rows
 apply(A, 1, max)
 # Minimum of elements by columns
 apply(A, 2, min)

 # Given a set of vectors a, b, c
 # Treating a, b, c as column vectors
 a <- c(1,2,3)
 b <- c(4,5,6)
 c_vec <- c(7,8,9)
 as.matrix(cbind(a,b,c_vec))

 # Given both dimensions
 mat = matrix(1:12,4,3)

 #.....................................................................................

 #Örnek 2

X=matrix(c(42,52,48,58,4,5,4,3),4,2)
Y=matrix(c(42,4,52,5,48,4,58,3),4,2,byrow = TRUE)
colnames(X)=c("KitapOdeme","KitapSayisi")
X


X[,1]
X[,2]


dim(X)


length(X[,1])


normx1=vektor_normu(X[,1])
normx1
#aşağıdaki gibide hesaplanabilir
sqrt(sum(X[,1]^2))

normx2=vektor_normu(X[,2])
normx2
sqrt(sum(X[,2]^2))


meansX=apply(X,2,mean)
meansX

cov(X)
#aşağıdaki gibide hesaplanabilir
Vektor1 <- c(rep(1, 4))
(t(X-matrix(Vektor1)%*% meansX))
varkov_m<-(1/3)*(t(X-(matrix(Vektor1)%*% meansX)))%*% (X-(matrix(Vektor1)%*% meansX))

cor(X)

anlam <- cor.test(X[,1], X[,2],
                  method = "pearson")

anlam


X=matrix(c(42,52,48,58,4,5,4,3),nrow=4,byrow=FALSE)
meansx=apply(X,2,mean)
Sigmax=cov(X)
cor(X)

meansmatx=matrix(1,nrow=4)%*%meansx
divideby=matrix(rep(sqrt(diag(Sigmax)),4),nrow=4,byrow=TRUE)

standardx=(X-meansmatx)/divideby

standardx

scale(X)

# Z skorları temel R ile hesaplanır. |z| > 3 yalnızca tarama kuralıdır;
# gözlemi otomatik silme gerekçesi değildir. Bu örnekte yalnızca 4 gözlem var.

z.skor1 <- as.numeric(scale(X[,1]))
summary(z.skor1)
#, z-skorlarının mutlak değeri 3'ten büyük olan gözlemleri seçer(Outliers)
which( abs(z.skor1) >3 )

z.skor2 <- as.numeric(scale(X[,2]))
summary(z.skor2)
which( abs(z.skor2) >3 )

#Ornek 3

X_cevre=matrix(c(4.8,2.8,5.4,72,75,59),3,2)
colnames(X_cevre)=c("Kirlilik","Derinlik")
X_cevre

dim(X_cevre)

# Veri uzayında noktalar: 3 gözlem, 2 değişken.
plot(X_cevre[,1], X_cevre[,2], pch = 19,
     xlab = "Kirlilik", ylab = "Derinlik", main = "Gözlemlerin saçılım grafiği")
text(X_cevre[,1], X_cevre[,2], labels = 1:3, pos = 3)
# Değişken vektörleri ise 3 bileşenlidir: her bileşen bir gözlemdir.
vektorleri_ciz3(X_cevre, "Ham değişken vektörleri")

normx_krl=vektor_normu(X_cevre[,1])
normx_krl


sqrt(sum(X_cevre[,1]^2))

normx_drn=vektor_normu(X_cevre[,2])
normx_drn


sqrt(sum(X_cevre[,2]^2))


normalize_krl=(X_cevre[,1])/ sqrt(sum(X_cevre[,1]^2))
e_krl<-normalize_krl


norm_normalizedkrl=vektor_normu(e_krl)
norm_normalizedkrl

normalize_drn=(X_cevre[,2])/ sqrt(sum(X_cevre[,2]^2))
e_drn<-normalize_drn

e<-cbind(e_krl,e_drn)

colnames(e) <- c("Kirlilik", "Derinlik")
vektorleri_ciz3(e, "Birim uzunluklu değişken vektörleri")

norm_normalizeddrn=vektor_normu(e_drn)
norm_normalizeddrn

euclidean <- function(e_krl, e_drn) sqrt(sum((e_krl - e_drn)^2))
euclidean(e_krl, e_drn)

theta1 <- vektor_acisi(e_krl, e_drn)
theta1*(180/pi)

#veya

theta2 <- vektor_acisi(e_krl, e_drn)
theta2*(180/pi)


#veya

# Kosinüs benzerliği: temel R ile aynı hesap

costheta<-vektor_kosinusu(e_krl, e_drn)
acos(costheta)*(180/pi)

meansX_cevre=apply(X_cevre,2,mean)
meansX_cevre
SigmaX_cevre=cov(X_cevre)

meansmatX_cevre=matrix(1,nrow=3)%*%meansX_cevre
divideby=matrix(rep(sqrt(diag(SigmaX_cevre)),3),nrow=3,byrow=TRUE)

standardX_cevre=(X_cevre-meansmatX_cevre)/divideby

z_skorc<-standardX_cevre

colnames(z_skorc) <- c("Kirlilik", "Derinlik")
vektorleri_ciz3(z_skorc, "Standartlaştırılmış değişken vektörleri")

norm_zskor1=vektor_normu(z_skorc[,1])
norm_zskor1


norm_zskor2=vektor_normu(z_skorc[,2])
norm_zskor2

a<-z_skorc[,1]

b<-z_skorc[,2]

euclidean_ab <- function(a,b) sqrt(sum((a - b)^2))
euclidean_ab(a, b)

# Ham/birim uzunluklu vektörlerin açısı ile standartlaştırılmış açı farklıdır.
theta_ham <- vektor_acisi(e_krl, e_drn)
theta_ham*(180/pi)

thetaz <- vektor_acisi(a, b)
thetaz*(180/pi)

#veya

thetaz2 <- vektor_acisi(a, b)
# Merkezlenmiş/standartlaştırılmış sütunlarda cos(açı) = Pearson korelasyonu.
# Beklenen açı yaklaşık 142.8889 derecedir.
vektor_kosinusu(a, b)
cor(X_cevre)[1, 2]
thetaz2*(180/pi)


#veya

# Kosinüs benzerliği: temel R ile aynı hesap

costhetaz<-vektor_kosinusu(a, b)
acos(costhetaz)*(180/pi)


cov(z_skorc)

cor(z_skorc)

cor(X_cevre)
cov(X_cevre)


#..................................................
A=matrix(c(3,1,6,7,4,5,2,-7,1),3,3,byrow = TRUE)


sum(diag(A))


det(A)


# Ters matris: temel R solve() ile hesaplanır.

solve(A)

#ya da

solve(A)



qr(A)$rank


# Bu örnekte sayısal rank için QR ayrışımı yeterlidir.
qr(A)$rank



B=matrix(c(1:9),3,3)
B
det(B)
# B tekildir: rank = 2; ters matris yoktur.
tryCatch(solve(B), error = function(e) message("B tekil: tersi yok."))
qr(B)$rank
round(eigen(B)$values,2)

#Örnek 6
X <- cbind(c(1, 1, 1),
           c(0, 1, -1),
           c(1, 4, -2))
Y <- c(0, 0, 0)

# Üçüncü sütun = birinci sütun + 3 × ikinci sütun.
qr(X)$rank # 2
X[,3] - (X[,1] + 3 * X[,2]) # Sıfır vektörü
# X beta = 0 sisteminin sonsuz çözümü: beta = t × (-1, -3, 1).
beta_ornek <- c(-1, -3, 1)
X %*% beta_ornek
# solve() benzersiz çözüm arar; bu sistemde beklenen hatayı gösterelim.
tryCatch(solve(X, Y), error = function(e)
  message("X tekil; homojen sistemin tek bir çözümü yoktur."))


X=matrix(c(0,1,1,1,1,-2,3,4,1),3,3)
det(X)
qr(X)$rank
eigen(X)


X=diag(1,3)
X
det(X)
sum(diag(X))
qr(X)$rank


# Gerçek simetrik bir matris, tüm özdeğerleri pozitifse pozitif tanımlıdır.
isSymmetric(X) && all(eigen(X, symmetric = TRUE)$values > 0)
eigen(X)


# Gerçek simetrik matrislerde farklı özdeğerlerin özvektörleri diktir.
# R özvektörleri birim uzunlukla verir; işaretleri (+/-) değişebilir.
A<-matrix(data = c(1, 0.5, 0.5, 1.25), nrow = 2,ncol = 2,byrow = TRUE)
dim(A)
sum(diag(A))
det(A)
eigen(A)
save.eig<-eigen(A)
save.eig

sqrt(sum(save.eig$vectors[,1]^2))
sqrt(sum(save.eig$vectors[,2]^2))

sum(save.eig$vectors[,1] * save.eig$vectors[,2]) # Yaklaşık 0


par(pty = "s")

b1<-c(-1,1)
b2<-c(-1,1)

plot(x = b1, y = b2, type = "n", main = expression(paste("Eigenvectors of ", A)), xlab =expression(b[1]), ylab = expression(b[2]) ,    panel.first=grid(col="gray", lty="dotted"))

abline(h = 0, lty = "solid", lwd = 2)
abline(v = 0, lty = "solid", lwd = 2)

arrows(x0 = 0, y0 = 0, x1 = save.eig$vectors[1,1], y1 =  save.eig$vectors[2,1], col = "red", lty = "solid")
arrows(x0 = 0, y0 = 0, x1 = save.eig$vectors[1,2], y1 =  save.eig$vectors[2,2], col = "red", lty = "solid")

eig1<-c(save.eig$vectors[1,1],save.eig$vectors[2,1])
eig2<-c(save.eig$vectors[1,2],save.eig$vectors[2,2])

theta3 <- vektor_acisi(eig1, eig2)
theta3
degree=(theta3*180)/pi
degree
cos(theta3)

A_ters<-solve(A)
eigen(A_ters)

set.seed(123)
x=rnorm(100,10,2)
y=rnorm(100,10,5)
# İki değişken vektörü arasındaki uzaklık (bir tek uzaklık):
dist(rbind(x, y), method = "euclidean")
sqrt(sum((x-y)^2))
# 100 gözlem arasındaki uzaklıklar: gözlemler satırlarda olmalıdır.
X=cbind(x,y)
D_gozlem <- dist(X, method = "euclidean")
as.matrix(D_gozlem)[1:5, 1:5]

plot(x,y,xlim=c(-10,30),ylim=c(-10,30))
xbar=mean(x)
ybar=mean(y)
sdx=sd(x)
sdy=sd(y)

points(xbar,ybar,pch=19,col="red")
points(xbar+10,ybar,pch=19,col="blue")
points(xbar,ybar+10,pch=19,col="blue")
ep1center=sqrt(sum((c(xbar+10,ybar)-c(xbar,ybar))^2))
ep2center=sqrt(sum((c(xbar,ybar+10)-c(xbar,ybar))^2))
ep1center
ep2center

stdp1center=sqrt(sum(((c(xbar+10,ybar)-c(xbar,ybar))/c(sdx,sdy))^2))
stdp2center=sqrt(sum(((c(xbar,ybar+10)-c(xbar,ybar))/c(sdx,sdy))^2))
# Yukarıdaki standartlaştırılmış Öklid hesabı kovaryansları kullanmaz.
stdp1center
stdp2center
# Genel Mahalanobis uzaklığı: örnek kovaryans matrisi de kullanılır.
merkez <- c(xbar, ybar)
S_xy <- cov(X)
P_xy <- rbind(c(xbar+10, ybar), c(xbar, ybar+10))
D2_xy <- mahalanobis(P_xy, center = merkez, cov = S_xy)
sqrt(D2_xy) # mahalanobis() uzaklığın KARESİNİ verir.



x1=rnorm(100,30,5)   # Ortalama 30; standart sapma 5, varyans 25.
x2=rnorm(100,500,12) # Ortalama 500; standart sapma 12, varyans 144.
x3=rexp(100,2)       # Üstel dağılım: hız 2, ortalama 1/2.
XX=cbind(x1,x2,x3)
means=apply(XX,2,mean)
means
p=ncol(XX)
n=nrow(XX)
meansmat=matrix(1,nrow=n)%*%means  # Ortalamaları n × p boyutuna getirir.
Diff=XX-meansmat
Sigma=t(Diff)%*%Diff/(n-1)
Sigma
cov(XX)
cor(XX)

#to find the sample squared mahalanobis distances of the experimental units to the center
D2=mahalanobis(XX,means,Sigma)
D2

# Grafik ayarlarını geri yükle.
par(eski_par)
