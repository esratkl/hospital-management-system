# frozen_string_literal: true

# Admin Steps
Diyelim('sistemde {int} randevu var') do |count|
  count.times do
    doctor = FactoryBot.create(:user, :doctor)
    patient = FactoryBot.create(:user, :patient)
    FactoryBot.create(:appointment,
      doctor: doctor.doctor_profile,
      patient: patient.patient_profile
    )
  end
end

When('istatistik raporunu görüntülediğimde') do
  get '/admin/reports', headers: @auth_headers
  expect(response).to have_http_status(:ok)
  @reports = JSON.parse(response.body)
end

When('istatistik raporunu görüntülemeye çalıştığımda') do
  get '/admin/reports', headers: @auth_headers
  @response_body = JSON.parse(response.body)
end

Ozaman('toplam randevu sayısını görmeliyim') do
  expect(@reports).to have_key('total_appointments')
  expect(@reports['total_appointments']).to be > 0
end

Ozaman('doktor istatistiklerini görmeliyim') do
  expect(@reports).to have_key('doctor_statistics')
  expect(@reports['doctor_statistics']).to be_an(Array)
end

Ozaman('günlük randevu grafiğini görmeliyim') do
  expect(@reports).to have_key('daily_appointments')
  expect(@reports['daily_appointments']).to be_an(Array)
end

Ozaman('durum dağılımını görmeliyim') do
  expect(@reports).to have_key('status_breakdown')
  expect(@reports['status_breakdown']).to be_a(Hash)
end
