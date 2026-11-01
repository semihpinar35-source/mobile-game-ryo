# 3D Mobil Sıra Tabanlı RPG (Raid: Shadow Legends Tarzı)

Bu proje, **Raid: Shadow Legends** ve benzeri oyunlardan ilham alan; 3D arena düzeninde takımların sırayla çarpıştığı, sıra ve hız çubuğu (Turn Meter) mekaniğine sahip sıra tabanlı bir mobil RPG prototipidir.

---

## 🎮 Nasıl Oynanır?

1. **Hedef Seçimi (Targeting):**
   * Karşıdaki herhangi bir düşmana dokunarak hedef belirleyin (üzerinde sarı/kırmızı hedef halkası parlar).
2. **Sıra & Hız Barı (Turn Meter):**
   * Karakterlerin başlarının üzerindeki sarı bar dolduğunda onların sırası gelir.
   * Sırası gelen karakterin üzerinde altın bir ok parlar.
3. **Yetenek Kullanımı (A1, A2, A3):**
   * Ekranın altındaki yetenek butonlarına dokunarak saldırın:
     * **A1 (Temel Saldırı):** Bekleme süresiz doğrudan kılıç vuruşu.
     * **A2 (Güçlü Vuruş):** %180 ağır hasar (3 tur bekleme).
     * **A3 (Takım Desteği):** Tüm takıma şifa basar ve tüm düşmanlara alan hasarı vurur (4 tur bekleme).
4. **Auto (Otomatik Savaş) & 2X Hız:**
   * Sağ üstteki **"AUTO"** butonuna basarak yapay zekanın yetenekleri otomatik kullanmasını sağlayabilirsiniz.
   * **"2X HIZ"** butonuyla savaş temposunu iki katına çıkartabilirsiniz.

---

## 👥 Takımlar

* **Kahraman Takımı (Mavi Taraf):**
  * **Şövalye (Tank):** Yüksek can (260 HP) ve yüksek zırh.
  * **Büyücü (DPS):** Yüksek saldırı gücü (55 ATK), düşük can.
  * **Okçu (Hızlı):** Yüksek hız (28 SPD), turları daha çabuk gelir.

* **Düşman Takımı (Kırmızı Taraf):**
  * **Ork Reisi (Boss):** Güçlü ve dayanıklı.
  * **Karanlık Şaman:** Yüksek hasarlı büyücü düşman.
  * **Goblin Haydutu:** Seri saldıran hızlı minyon.

---

## 📁 Proje Dizin Yapısı

```
mobile game/
├── scenes/
│   └── battle/
│       ├── main_battle.tscn   # Ana 3D Savaş Sahnesi (Arena, Işık, Kamera, Takımlar)
│       ├── battle_unit.tscn   # Kahraman ve Düşman birim şablonu (3D model, can/hız barı, hedef halkası)
│       ├── battle_hud.tscn    # Yetenek butonları, hedef göstergesi, Auto ve Hız tuşları
│       └── floating_text.tscn # Uçan hasar sayıları (-45, CRIT!)
├── scripts/
│   └── battle/
│       ├── battle_manager.gd  # Savaş döngüsü, Turn Meter sistemi ve yapay zeka
│       ├── battle_unit.gd     # Birim istatistikleri, animasyon tweenleri ve hasar hesaplamaları
│       ├── battle_hud.gd      # Arayüz ve yetenek butonları yönetimi
│       └── floating_text.gd   # 3D dünyada süzülen hasar ve şifa yazıları
└── project.godot
```
