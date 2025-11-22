# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Api::V1::Appointments', type: :request do
  let(:doctor_user) { create(:user, :doctor) }
  let(:patient_user) { create(:user, :patient) }
  let(:doctor) { doctor_user.doctor_profile }
  let(:patient) { patient_user.patient_profile }

  describe 'POST /appointments' do
    context 'as a patient' do
      it 'creates an appointment with valid data' do
        appointment_params = {
          doctor_id: doctor.id,
          date: 1.day.from_now.to_date.to_s,
          start_time: '10:00',
          end_time: '11:00'
        }

        post '/appointments', params: appointment_params, headers: auth_headers(patient_user), as: :json

        expect(response).to have_http_status(:created)
        expect(json_response[:id]).to be_present
        expect(json_response[:status]).to eq('pending')
      end

      it 'rejects appointment in the past' do
        appointment_params = {
          doctor_id: doctor.id,
          date: 1.day.ago.to_date.to_s,
          start_time: '10:00',
          end_time: '11:00'
        }

        post '/appointments', params: appointment_params, headers: auth_headers(patient_user), as: :json

        expect(response).to have_http_status(:unprocessable_entity)
        expect(json_response[:error]).to include('must be in the future')
      end

      it 'rejects appointment when doctor not available' do
        appointment_params = {
          doctor_id: doctor.id,
          date: 1.day.from_now.to_date.to_s,
          start_time: '20:00',  # Outside available hours
          end_time: '21:00'
        }

        post '/appointments', params: appointment_params, headers: auth_headers(patient_user), as: :json

        expect(response).to have_http_status(:unprocessable_entity)
        expect(json_response[:error]).to include('not available')
      end
    end

    context 'as a non-patient' do
      it 'rejects appointment creation' do
        appointment_params = {
          doctor_id: doctor.id,
          date: 1.day.from_now.to_date.to_s,
          start_time: '10:00',
          end_time: '11:00'
        }

        post '/appointments', params: appointment_params, headers: auth_headers(doctor_user), as: :json

        expect(response).to have_http_status(:forbidden)
        expect(json_response[:error]).to include('Only patients')
      end
    end
  end

  describe 'GET /appointments' do
    let!(:appointment) { create(:appointment, doctor: doctor, patient: patient) }

    context 'as a patient' do
      it 'returns patient appointments' do
        get '/appointments', headers: auth_headers(patient_user)

        expect(response).to have_http_status(:ok)
        expect(json_response).to be_an(Array)
        expect(json_response.first[:id]).to eq(appointment.id)
      end
    end

    context 'as a doctor' do
      it 'returns doctor appointments' do
        get '/appointments', headers: auth_headers(doctor_user)

        expect(response).to have_http_status(:ok)
        expect(json_response).to be_an(Array)
        expect(json_response.first[:id]).to eq(appointment.id)
      end
    end
  end
end
