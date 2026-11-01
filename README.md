# 3D Mobil Sıra Tabanlı RPG (Raid: Shadow Legends Tarzı)

Mobil cihazlar için geliştirilen; Giriş Ekranı, Ana Menü ve 3D Turn-Based (Sıra Tabanlı) Savaş Arenasına sahip RPG projesi.

> 📜 **Oyunun tüm mekanik ve kuralları için:** [GAME_RULES.md](file:///d:/ai%20projects/android%20projects/mobile%20game/GAME_RULES.md) dosyasını inceleyebilirsiniz.

---

## 🔐 Giriş Bilgileri (Giriş Ekranı)

Oyun açıldığında sizi karşılayan giriş ekranında:
* **Kullanıcı Adı:** `123`
* **Şifre:** `123`
* *(Ayrıca tek tıkla test etmek için "⚡ Test Bilgilerini Doldur" butonuna tıklayabilirsiniz).*

Doğru bilgiler girildiğinde oyuncu profili yüklenir ve **Ana Menü (Bastion / Lobby)** ekranına geçilir.

---

## 🏰 Ana Menü (Lobi)

* **Üst Bar:** Oyuncu Profili (`Komutan 123 - Lv. 1`), Enerji (`50/50 ⚡`), Altın (`2,500 💰`) ve Elmas (`120 💎`).
* **Savaş Takımı Kartları:** Aktif kadronuzdaki 3 kahraman (Şövalye, Büyücü, Okçu) ve temel istatistikleri.
* **🛡️ KAHRAMANLAR:** Kahraman yönetim paneli.
* **⚔️ SAVAŞA GİT:** 3D savaş arenasını başlatır.
* **🚪 Çıkış:** Giriş ekranına geri döner.

---

## ⚔️ Savaş Arenası ve Oynanış

1. **Hedef Seçimi (Targeting):** Düşmana dokunarak hedef belirleyin (üzerinde hedef çemberi parlar).
2. **Sıra & Hız Barı (Turn Meter):** Başların üzerindeki sarı bar dolduğunda karakterin sırası gelir.
3. **Yetenekler (A1, A2, A3):**
   * **A1 (Temel Saldırı):** Bekleme süresiz doğrudan kılıç darbesi.
   * **A2 (Güçlü Vuruş):** %180 ağır hasar (3 tur bekleme).
   * **A3 (Takım Desteği):** Tüm takıma şifa basar ve tüm düşmanlara alan hasarı vurur (4 tur bekleme).
4. **Auto & 2X Hız:** Sağ üstteki butonlarla otomatik savaş ve çift hız modu.
5. **Menüye Dönüş:** Savaş bittiğinde (Zafer/Yenilgi) "🏠 ANA MENÜYE DÖN" butonuyla lobiye geri dönebilirsiniz.

---

## 📁 Proje Dizin Yapısı

```
mobile game/
├── scenes/
│   ├── menu/
│   │   ├── login_screen.tscn  # Kullanıcı adı ve şifreli giriş ekranı
│   │   └── main_menu.tscn     # Profil, kaynaklar ve savaşa giriş lobisi
│   └── battle/
│       ├── main_battle.tscn   # 3D Savaş Arenası
│       ├── battle_unit.tscn   # Kahraman ve Düşman birim şablonu
│       ├── battle_hud.tscn    # Savaş yetenekleri ve durum paneli
│       └── floating_text.tscn # Uçan hasar sayıları
├── scripts/
│   ├── global/
│   │   └── player_data.gd     # Kalıcı oyuncu profili ve kaynaklar (Autoload)
│   ├── ui/
│   │   ├── login_screen.gd    # 123/123 doğrulama ve geçiş mantığı
│   │   └── main_menu.gd       # Lobi butonları ve profil gösterimi
│   └── battle/
│       ├── battle_manager.gd  # Sıra tabanlı savaş yapay zekası ve döngüsü
│       ├── battle_unit.gd     # Birim animasyonları ve dövüş mekanikleri
│       ├── battle_hud.gd      # Savaş arayüzü
│       └── floating_text.gd   # 3D hasar yazıları
└── project.godot
```
