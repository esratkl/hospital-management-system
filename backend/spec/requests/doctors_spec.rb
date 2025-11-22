require 'rails_helper'

RSpec.describe 'Doctors', type: :request do
  let!(:doctor_user) { User.create!(name: 'Dr. House', email: 'house@example.com', password: 'password', role: :doctor) }
  let!(:doctor) { Doctor.create!(user: doctor_user, branch: 'Cardiology', available_times: '9-5') }
  let!(:patient_user) { User.create!(name: 'Patient', email: 'patient@example.com', password: 'password', role: :patient) }
  let!(:patient) { Patient.create!(user: patient_user, birthdate: '1990-01-01', phone: '1234567890') }

  describe 'GET /doctors' do
    it 'returns list of doctors' do
      get '/doctors'
      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body).size).to eq(1)
      expect(JSON.parse(response.body)[0]['user']['name']).to eq('Dr. House')
    end
  end

  describe 'GET /doctors/:id/available' do
    before do
      Availability.create!(doctor: doctor, start_time: Time.now + 1.hour, end_time: Time.now + 2.hours)
    end

    it 'returns doctor availability' do
      token = post('/login', params: { user: { email: patient_user.email, password: patient_user.password } })
      auth_header = response.headers['Authorization']
      
      get "/doctors/#{doctor.id}/available", headers: { 'Authorization' => auth_header }
      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body).size).to eq(1)
    end
  end
end
