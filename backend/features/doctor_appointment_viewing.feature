# language: tr
Özellik: Doktor Randevu Görüntüleme
  Bir doktor olarak
  Kendi randevularımı görüntüleyebilmeliyim

  Senaryo: Doktor kendi randevularını görüntüler
    Diyelim ki kayıtlı bir doktor kullanıcısıyım
    Ve benim 3 randevum var
    When giriş yaptığımda
    Ve randevularımı görüntülediğimde
    O zaman 3 randevu görmeliyim
    Ve tüm randevular benim randevularım olmalı

  Senaryo: Doktor sadece kendi randevularını görür
    Diyelim ki kayıtlı bir doktor kullanıcısıyım
    Ve başka bir doktorun 2 randevusu var
    Ve benim 1 randevum var
    When giriş yaptığımda
    Ve randevularımı görüntülediğimde
    O zaman 1 randevu görmeliyim
    Ve görünen randevu benim randevum olmalı
