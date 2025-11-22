Rails.application.routes.draw do
  # JWT Authentication routes
  post '/register', to: 'api/auth#register'
  post '/login', to: 'api/auth#login'
  get '/profile', to: 'api/auth#profile'

  # Admin routes
  get '/admin/users', to: 'api/v1/admin/users#index'
  get '/admin/appointments', to: 'api/v1/admin/appointments#index'
  get '/admin/reports', to: 'api/v1/admin/reports#index'

  # Appointment Management routes
  get '/doctors', to: 'api/v1/doctors#index'
  get '/doctors/:id/available', to: 'api/v1/doctor_availabilities#show'
  post '/appointments', to: 'api/v1/appointments#create'
  get '/appointments', to: 'api/v1/appointments#index'

  # Keep API namespace for future versioning/structure if needed, 
  # but mapped above for specific requirements.
  namespace :api do
    namespace :v1 do
      resources :appointments
      resources :doctors, only: [:index, :show] do
        resources :availabilities, only: [:index]
      end
      resources :availabilities, only: [:create, :destroy]
      
      namespace :admin do
        get 'users', to: 'dashboard#users'
        get 'stats', to: 'dashboard#stats'
      end
    end
  end

  get "up" => "rails/health#show", as: :rails_health_check
end
