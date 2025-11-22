# frozen_string_literal: true

# Appointment Steps
When('doktor listesini görüntülediğimde') do
  get '/doctors', headers: @auth_headers
  expect(response).to have_http_status(:ok)
  @doctors = JSON.parse(response.body)
end

When('bir doktor seçtiğimde') do
  @selected_doctor = @doctors.first || { 'id' => @doctor.id }
end

When('müsait bir zaman dilimi seçtiğimde') do
  @appointment_date = 1.day.from_now.to_date.to_s
  @start_time = '10:00'
  @end_time = '11:00'
end

Ozaman('randevu başarıyla oluşturulmalı') do
  post '/appointments', params: {
    doctor_id: @selected_doctor['id'] || @doctor.id,
    date: @appointment_date,
    start_time: @start_time,
    end_time: @end_time
  }, headers: @auth_headers, as: :json
  
  expect(response).to have_http_status(:created)
  @created_appointment = JSON.parse(response.body)
end

Ozaman('randevu durumu {string} olmalı') do |status|
  expect(@created_appointment['status']).to eq(status)
end

When('geçmiş bir tarih için randevu oluşturmaya çalıştığımda') do
  post '/appointments', params: {
    doctor_id: @doctor.id,
    date: 1.day.ago.to_date.to_s,
    start_time: '10:00',
    end_time: '11:00'
  }, headers: @auth_headers, as: :json
  
  @response_body = JSON.parse(response.body)
end

Ozaman('{string} hatası almalıyım') do |error_message|
  expect(@response_body['error']).to include(error_message)
end

# Doctor appointment viewing
Diyelim('benim {int} randevum var') do |count|
  count.times do
    patient = FactoryBot.create(:user, :patient)
    FactoryBot.create(:appointment, 
      doctor: @current_user.doctor_profile,
      patient: patient.patient_profile
    )
  end
end

Diyelim('başka bir doktorun {int} randevusu var') do |count|
  other_doctor = FactoryBot.create(:user, :doctor)
  count.times do
    patient = FactoryBot.create(:user, :patient)
    FactoryBot.create(:appointment,
      doctor: other_doctor.doctor_profile,
      patient: patient.patient_profile
    )
  end
end

When('randevularımı görüntülediğimde') do
  get '/appointments', headers: @auth_headers
  expect(response).to have_http_status(:ok)
  @appointments = JSON.parse(response.body)
end

Ozaman('{int} randevu görmeliyim') do |count|
  expect(@appointments.length).to eq(count)
end

Ozaman('tüm randevular benim randevularım olmalı') do
  @appointments.each do |appointment|
    expect(appointment['doctor']['id']).to eq(@current_user.doctor_profile.id)
  end
end

Ozaman('görünen randevu benim randevum olmalı') do
  expect(@appointments.first['doctor']['id']).to eq(@current_user.doctor_profile.id)
end
