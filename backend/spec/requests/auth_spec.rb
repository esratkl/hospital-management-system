require 'rails_helper'

RSpec.describe 'Authentication', type: :request do
  let(:user) { User.create!(name: 'Test User', email: 'test@example.com', password: 'password', role: :patient) }

  describe 'POST /register' do
    it 'creates a new user' do
      expect {
        post '/register', params: { user: { name: 'New User', email: 'new@example.com', password: 'password', role: 'patient', birthdate: '1990-01-01', phone: '1234567890' } }
      }.to change(User, :count).by(1)
      expect(response).to have_http_status(:ok)
    end
  end

  describe 'POST /login' do
    it 'returns a JWT token' do
      post '/login', params: { user: { email: user.email, password: user.password } }
      expect(response).to have_http_status(:ok)
      expect(response.headers['Authorization']).to be_present
    end
  end
end
