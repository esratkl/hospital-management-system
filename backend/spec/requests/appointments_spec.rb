require 'rails_helper'

RSpec.describe 'Appointments', type: :request do
  let(:doctor_user) { User.create!(name: 'Dr. House', email: 'house@example.com', password: 'password', role: :doctor) }
  let(:doctor) { Doctor.create!(user: doctor_user, branch: 'Cardiology', available_times: '9-5') }
  let(:patient_user) { User.create!(name: 'Patient', email: 'patient@example.com', password: 'password', role: :patient) }
  let(:patient) { Patient.create!(user: patient_user, birthdate: '1990-01-01', phone: '1234567890') }
  let(:token) { 
    post '/login', params: { user: { email: patient_user.email, password: patient_user.password } }
    response.headers['Authorization']
  }

  describe 'POST /appointments' do
    it 'creates an appointment' do
      expect {
        post '/appointments', 
             params: { appointment: { doctor_id: doctor.id, start_time: Time.now + 1.day, end_time: Time.now + 1.day + 1.hour } },
             headers: { 'Authorization' => token }
      }.to change(Appointment, :count).by(1)
      expect(response).to have_http_status(:created)
    end
  end

  describe 'GET /appointments' do
    before do
      Appointment.create!(doctor: doctor, patient: patient, start_time: Time.now + 1.day, end_time: Time.now + 1.day + 1.hour)
    end

    it 'returns appointments for the user' do
      get '/appointments', headers: { 'Authorization' => token }
      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body).size).to eq(1)
    end
  end
end
