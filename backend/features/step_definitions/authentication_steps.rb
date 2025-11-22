# frozen_string_literal: true

# Authentication Steps
Diyelim('kayıtlı bir {word} kullanıcısıyım') do |role|
  role_map = {
    'hasta' => 'patient',
    'doktor' => 'doctor',
    'admin' => 'admin'
  }
  
  @current_user = FactoryBot.create(:user, role_map[role].to_sym)
end

When('giriş yaptığımda') do
  post '/login', params: { 
    email: @current_user.email, 
    password: 'password123' 
  }, as: :json
  
  expect(response).to have_http_status(:ok)
  @auth_token = JSON.parse(response.body)['token']
  @auth_headers = { 'Authorization' => "Bearer #{@auth_token}" }
end

Diyelim('sistemde kayıtlı bir doktor var') do
  @doctor_user = FactoryBot.create(:user, :doctor)
  @doctor = @doctor_user.doctor_profile
end

Diyelim('sistemde {int} doktor var') do |count|
  count.times do
    FactoryBot.create(:user, :doctor)
  end
end
