# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Api::Auth', type: :request do
  describe 'POST /register' do
    context 'with valid parameters' do
      it 'creates a new user and returns JWT token' do
        user_params = {
          user: {
            name: 'Test User',
            email: 'test@example.com',
            password: 'password123',
            password_confirmation: 'password123',
            role: 'patient',
            birthdate: '1990-01-01',
            phone: '05551234567'
          }
        }

        post '/register', params: user_params, as: :json

        expect(response).to have_http_status(:created)
        expect(json_response[:message]).to eq('User created successfully')
        expect(json_response[:token]).to be_present
        expect(json_response[:user][:email]).to eq('test@example.com')
        expect(json_response[:user][:role]).to eq('patient')
      end

      it 'creates doctor profile for doctor role' do
        user_params = {
          user: {
            name: 'Dr. Test',
            email: 'doctor@example.com',
            password: 'password123',
            password_confirmation: 'password123',
            role: 'doctor',
            branch: 'Cardiology',
            available_times: ['09:00-12:00']
          }
        }

        post '/register', params: user_params, as: :json

        expect(response).to have_http_status(:created)
        expect(json_response[:user][:doctor_profile]).to be_present
        expect(json_response[:user][:doctor_profile][:branch]).to eq('Cardiology')
      end
    end

    context 'with invalid parameters' do
      it 'returns errors for missing email' do
        user_params = {
          user: {
            name: 'Test User',
            password: 'password123',
            password_confirmation: 'password123',
            role: 'patient'
          }
        }

        post '/register', params: user_params, as: :json

        expect(response).to have_http_status(:unprocessable_entity)
        expect(json_response[:errors]).to be_present
      end

      it 'returns errors for password mismatch' do
        user_params = {
          user: {
            name: 'Test User',
            email: 'test@example.com',
            password: 'password123',
            password_confirmation: 'different',
            role: 'patient'
          }
        }

        post '/register', params: user_params, as: :json

        expect(response).to have_http_status(:unprocessable_entity)
      end
    end
  end

  describe 'POST /login' do
    let!(:user) { create(:user, email: 'test@example.com', password: 'password123') }

    context 'with valid credentials' do
      it 'returns JWT token' do
        post '/login', params: { email: 'test@example.com', password: 'password123' }, as: :json

        expect(response).to have_http_status(:ok)
        expect(json_response[:message]).to eq('Logged in successfully')
        expect(json_response[:token]).to be_present
        expect(json_response[:user][:email]).to eq('test@example.com')
      end
    end

    context 'with invalid credentials' do
      it 'returns error for wrong password' do
        post '/login', params: { email: 'test@example.com', password: 'wrong_password' }, as: :json

        expect(response).to have_http_status(:unauthorized)
        expect(json_response[:error]).to eq('Invalid email or password')
      end

      it 'returns error for non-existent email' do
        post '/login', params: { email: 'nonexistent@example.com', password: 'password123' }, as: :json

        expect(response).to have_http_status(:unauthorized)
        expect(json_response[:error]).to eq('Invalid email or password')
      end
    end
  end

  describe 'GET /profile' do
    let(:user) { create(:user, :patient) }

    context 'with valid token' do
      it 'returns user profile' do
        get '/profile', headers: auth_headers(user)

        expect(response).to have_http_status(:ok)
        expect(json_response[:user][:id]).to eq(user.id)
        expect(json_response[:user][:email]).to eq(user.email)
      end
    end

    context 'without token' do
      it 'returns unauthorized' do
        get '/profile'

        expect(response).to have_http_status(:unauthorized)
        expect(json_response[:error]).to eq('Unauthorized')
      end
    end

    context 'with invalid token' do
      it 'returns unauthorized' do
        get '/profile', headers: { 'Authorization' => 'Bearer invalid_token' }

        expect(response).to have_http_status(:unauthorized)
      end
    end
  end
end
