# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Api::V1::Admin', type: :request do
  let(:admin_user) { create(:user, :admin) }
  let(:patient_user) { create(:user, :patient) }
  let(:doctor_user) { create(:user, :doctor) }

  describe 'GET /admin/users' do
    context 'as admin' do
      it 'returns all users' do
        get '/admin/users', headers: auth_headers(admin_user)

        expect(response).to have_http_status(:ok)
        expect(json_response).to be_an(Array)
        expect(json_response.length).to eq(3)
      end
    end

    context 'as non-admin' do
      it 'returns forbidden' do
        get '/admin/users', headers: auth_headers(patient_user)

        expect(response).to have_http_status(:forbidden)
        expect(json_response[:error]).to include('Admin access required')
      end
    end
  end

  describe 'GET /admin/appointments' do
    let!(:appointment) { create(:appointment) }

    context 'as admin' do
      it 'returns all appointments' do
        get '/admin/appointments', headers: auth_headers(admin_user)

        expect(response).to have_http_status(:ok)
        expect(json_response).to be_an(Array)
        expect(json_response.first[:id]).to eq(appointment.id)
      end
    end

    context 'as non-admin' do
      it 'returns forbidden' do
        get '/admin/appointments', headers: auth_headers(doctor_user)

        expect(response).to have_http_status(:forbidden)
      end
    end
  end

  describe 'GET /admin/reports' do
    let!(:appointment) { create(:appointment) }

    context 'as admin' do
      it 'returns statistics' do
        get '/admin/reports', headers: auth_headers(admin_user)

        expect(response).to have_http_status(:ok)
        expect(json_response).to have_key(:total_appointments)
        expect(json_response).to have_key(:doctor_statistics)
        expect(json_response).to have_key(:daily_appointments)
        expect(json_response).to have_key(:status_breakdown)
        expect(json_response[:total_appointments]).to eq(1)
      end
    end

    context 'as non-admin' do
      it 'returns forbidden' do
        get '/admin/reports', headers: auth_headers(patient_user)

        expect(response).to have_http_status(:forbidden)
      end
    end
  end
end
