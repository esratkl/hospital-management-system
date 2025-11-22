require 'rails_helper'

RSpec.describe 'Admin', type: :request do
  let(:admin) { User.create!(name: 'Admin', email: 'admin@example.com', password: 'password', role: :admin) }
  let(:token) { 
    post '/login', params: { user: { email: admin.email, password: admin.password } }
    response.headers['Authorization']
  }

  describe 'GET /admin/reports' do
    it 'returns system stats' do
      get '/admin/reports', headers: { 'Authorization' => token }
      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json).to have_key('users_count')
      expect(json).to have_key('appointments_count')
    end
  end
end
