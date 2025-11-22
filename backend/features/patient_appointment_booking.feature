# language: tr
Özellik: Hasta Randevu Oluşturma
  Bir hasta olarak
  Doktor listesini görüp randevu oluşturabilmeliyim

  Senaryo: Hasta başarılı bir şekilde randevu oluşturur
    Diyelim ki kayıtlı bir hasta kullanıcısıyım
    Ve sistemde kayıtlı bir doktor var
    When giriş yaptığımda
    Ve doktor listesini görüntülediğimde
    Ve bir doktor seçtiğimde
    Ve müsait bir zaman dilimi seçtiğimde
    O zaman randevu başarıyla oluşturulmalı
    Ve randevu durumu "pending" olmalı

  Senaryo: Hasta geçmiş tarihte randevu oluşturamaz
    Diyelim ki kayıtlı bir hasta kullanıcısıyım
    Ve sistemde kayıtlı bir doktor var
    When giriş yaptığımda
    Ve geçmiş bir tarih için randevu oluşturmaya çalıştığımda
    O zaman "Appointment date must be in the future" hatası almalıyım
