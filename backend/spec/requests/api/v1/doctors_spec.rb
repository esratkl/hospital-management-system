# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Api::V1::Doctors', type: :request do
  let!(:doctor1) { create(:user, :doctor) }
  let!(:doctor2) { create(:user, :doctor) }

  describe 'GET /doctors' do
    it 'returns all doctors' do
      get '/doctors'

      expect(response).to have_http_status(:ok)
      expect(json_response).to be_an(Array)
      expect(json_response.length).to eq(2)
      expect(json_response.first).to have_key(:id)
      expect(json_response.first).to have_key(:name)
      expect(json_response.first).to have_key(:branch)
    end
  end

  describe 'GET /doctors/:id/available' do
    it 'returns available time slots for a doctor' do
      get "/doctors/#{doctor1.doctor_profile.id}/available"

      expect(response).to have_http_status(:ok)
      expect(json_response).to have_key(:doctor_id)
      expect(json_response).to have_key(:doctor_name)
      expect(json_response).to have_key(:available_slots)
      expect(json_response[:available_slots]).to be_an(Array)
    end

    it 'returns 404 for non-existent doctor' do
      get '/doctors/99999/available'

      expect(response).to have_http_status(:not_found)
      expect(json_response[:error]).to eq('Doctor not found')
    end
  end
end
