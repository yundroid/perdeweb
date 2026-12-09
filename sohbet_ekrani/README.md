# Sohbet Ekranı (Flutter)

Düzenlenebilir bir sohbet ekranı.

## Çalıştırma

```bash
cd sohbet_ekrani
flutter create .        # android/ios/web klasörlerini oluşturur (lib/ dosyalarına dokunmaz)
flutter pub get
flutter run
```

## Özellikler

- **Avatar** (üst sol): dokun → arka plan rengi, simge/harf rengi, simge seçimi ya da harf (en fazla 3) yazma.
- **Kişi adı/numara**: başlığa dokun → düzenle.
- **Mesaj ekleme**: yazı alanının sağındaki ok düğmesi gönderen (yeşil ↗, sağda) / alıcı (gri ↙, solda) arasında geçiş yapar.
- **Mesaj düzenleme / silme**: bir mesaja dokun → metin, gönderen/alıcı, tarih, saat, tik durumu (gönderildi / iletildi / okundu) ve sil.
- **Üstteki tarih göstergesi**: tarihe dokun → yeni tarih seç; istersen tüm mesajlar da o güne taşınır.
- **⋮ menü**: avatar, ad, tarih, şifreleme notunu gizle/göster, mesajları saate göre sırala, tümünü sil.
