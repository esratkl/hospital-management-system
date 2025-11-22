# language: tr
Özellik: Admin İstatistik Görüntüleme
  Bir admin olarak
  Sistem istatistiklerini görüntüleyebilmeliyim

  Senaryo: Admin tüm istatistikleri görüntüler
    Diyelim ki kayıtlı bir admin kullanıcısıyım
    Ve sistemde 5 randevu var
    Ve sistemde 2 doktor var
    When giriş yaptığımda
    Ve istatistik raporunu görüntülediğimde
    O zaman toplam randevu sayısını görmeliyim
    Ve doktor istatistiklerini görmeliyim
    Ve günlük randevu grafiğini görmeliyim
    Ve durum dağılımını görmeliyim

  Senaryo: Admin olmayan kullanıcı istatistiklere erişemez
    Diyelim ki kayıtlı bir hasta kullanıcısıyım
    When giriş yaptığımda
    Ve istatistik raporunu görüntülemeye çalıştığımda
    O zaman "Forbidden - Admin access required" hatası almalıyım
