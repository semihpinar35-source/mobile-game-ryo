# 📜 OYUN KURALLARI VE MEKANİKLERİ (GAME RULES)

Bu belge, oyunun tüm sistem kurallarını, savaş mekaniklerini, hesap akışını ve ceza/ödül mantığını içerir. Projenin Git deposunda geliştirme referansı olarak saklanır.

---

## 1. Giriş ve Hesap Sistemi

* **Giriş Şartı:** Oyuna erişmek için geçerli bir kullanıcı adı ve şifre girilmelidir.
* **Prototip Bilgileri:** Geliştirme aşamasında kullanıcı adı `123`, şifre `123` olarak sabitlenmiştir.
* **Oturum Yönetimi:** Giriş yapıldığında oyuncunun kimliği (`PlayerData`) aktif oturumda tutulur. Çıkış yapıldığında oturum sıfırlanır.

---

## 2. Lobi ve Kaynak Kuralları

Oyuncunun Ana Menü'de yönettiği temel kaynaklar şunlardır:

| Kaynak | Simge | Başlangıç | Açıklama |
| :--- | :---: | :---: | :--- |
| **Enerji** | ⚡ | 50 / 50 | Savaşlara katılmak için harcanır. |
| **Altın** | 💰 | 2,500 | Kahraman yükseltme ve market işlemleri için temel para birimi. |
| **Elmas** | 💎 | 120 | Özel kahraman çağırma (Gacha Summon) ve acil yenilemeler için prestij para birimi. |

---

## 3. Savaş Kuralları ve Mekanikleri

Savaş sistemi, **Raid: Shadow Legends** tarzı sıra tabanlı (turn-based) takım çarpışması mantığına dayanır.

### 3.1. Takım Düzeni
* **Kahraman Takımı (Bizim Takım):** 3 Birim (Şövalye [Tank], Büyücü [DPS], Okçu [Hızlı]).
* **Düşman Takımı:** 3 Birim (Ork Reisi [Boss], Karanlık Şaman, Goblin Haydutu).
* Karakterler savaş boyunca sabit pozisyonlarında bekler, hamle sıraları geldiğinde hedefe atılarak saldırı gerçekleştirirler.

### 3.2. Sıra & Hız (Turn Meter) Kuralı
* Her karakterin bir **Hız (Speed)** değeri vardır.
* Can barının altındaki sarı **Hız Çubuğu (Turn Meter)** dolana kadar zaman ilerler.
* Hız barı %100'e ilk ulaşan karakter hamle hakkı kazanır.
* Sırası gelen karakterin üzerinde altın bir ok göstergesi parlar.

### 3.3. Hedef Seçimi (Targeting)
* Oyuncu savaş alanındaki yaşayan herhangi bir düşmanın üzerine dokunarak/tıklayarak hedef belirleyebilir.
* Seçilen hedefin altında altın renkli hedef halkası belirir ve üst panelde hedef bilgisi gösterilir.
* Hedef seçilmezse yapay zeka otomatik olarak ilk yaşayan düşmanı odaklar.

### 3.4. Yetenekler ve Bekleme Süreleri (Cooldowns)
Her kahramanın 3 yeteneği bulunur:
* **A1 (Temel Saldırı):** Bekleme süresizdir. Tek hedefe standart fiziksel/büyüsel darbe vurur.
* **A2 (Güçlü Vuruş):** 3 Tur bekleme sürelidir. Tek hedefe %180 ağır hasar vurur.
* **A3 (Takım Desteği / Alan Saldırısı):** 4 Tur bekleme sürelidir. Tüm takıma şifa basar ve tüm düşmanlara alan hasarı bırakır.

### 3.5. Hasar ve Savunma Formülü
* **Net Hasar:** `Gerçek Hasar = max(5.0, Ham Hasar - (Hedef Savunması * 0.4))`
* **Kritik Vuruş:** Her karakterin taban %25 kritik şansı bulunur. Kritik gerçekleştiğinde hasar x1.5 ile çarpılır ve havada sarı renkli **`CRIT!`** yazısı çıkar.

---

## 4. ⚠️ ÖNEMLİ KURAL: Savaştan Çıkış ve Teslim Olma Şartı

> **Kural:** Savaş bir kez başladıktan sonra oyuncu savaşı serbestçe terk edip cezasız ana menüye dönemez.

1. **Kaçış Yasaktır:** Savaş esnasında menüye dönüş butonu bulunmaz.
2. **Teslim Olma (Surrender):** Oyuncu savaşı erken bitirmek isterse sağ üstteki **"🏳️ Teslim Ol"** butonunu kullanmak zorundadır.
3. **Hükmen Yenilgi:** 
   * Teslim ol butonuna basıldığında oyuncuya onay penceresi gösterilir: *"Savaşı terk ederseniz takımınız KESİN YENİLMİŞ sayılacaktır."*
   * Onay verildiğinde oyuncunun tüm kahramanları yere yığılır, savaş derhal **"💀 HÜKMEN YENİLGİ"** olarak sonuçlandırılır.
   * Oyuncu ancak bu yenilgi ekranı üzerinden lobiye dönebilir.

---

## 5. Zafer ve Yenilgi Şartları

* **🏆 Zafer:** Karşı takımdaki tüm düşman birimlerinin canı 0'a indirildiğinde elde edilir.
* **💀 Yenilgi:** 
  1. Takımınızdaki tüm kahramanlar düşman darbeleriyle öldüğünde, VEYA
  2. Oyuncu savaştan çekilip teslim olduğunda gerçekleşir.

---

## 6. Otomatik Savaş (Auto) ve 2X Hız Kuralları

* **AUTO:** Oyuncu dilediğinde otomatik savaşı açabilir. Yapay zeka, hazır olan en güçlü yeteneği (A3 > A2 > A1) sırasıyla seçerek hedefe vurur.
* **2X HIZ:** Oyun motorunun zaman ölçeğini (`Engine.time_scale`) 2 katına çıkarır. Animasyonlar ve sıra döngüsü hızlanır.
