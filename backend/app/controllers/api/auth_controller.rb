# frozen_string_literal: true

module Api
  class AuthController < ApplicationController
    skip_before_action :authenticate_request!, only: [:register, :login]

    # POST /register
    def register
      user = User.new(user_params)
      
      if user.save
        # Create role-specific profile
        create_profile_for_user(user)
        
        token = JsonWebToken.encode(user_id: user.id)
        render json: {
          message: 'User created successfully',
          token: token,
          user: user_response(user)
        }, status: :created
      else
        render json: { errors: user.errors.full_messages }, status: :unprocessable_entity
      end
    end

    # POST /login
    def login
      user = User.find_by(email: params[:email])
      
      if user&.authenticate(params[:password])
        token = JsonWebToken.encode(user_id: user.id)
        render json: {
          message: 'Logged in successfully',
          token: token,
          user: user_response(user)
        }, status: :ok
      else
        render json: { error: 'Invalid email or password' }, status: :unauthorized
      end
    end

    # GET /profile
    def profile
      render json: {
        user: user_response(current_user)
      }, status: :ok
    end

    private

    def user_params
      params.require(:user).permit(:name, :email, :password, :password_confirmation, :role)
    end

    def create_profile_for_user(user)
      case user.role
      when 'doctor'
        Doctor.create!(
          user: user,
          branch: params[:user][:branch],
          available_times: params[:user][:available_times] || []
        )
      when 'patient'
        Patient.create!(
          user: user,
          birthdate: params[:user][:birthdate],
          phone: params[:user][:phone]
        )
      end
    rescue StandardError => e
      Rails.logger.error("Failed to create profile: #{e.message}")
    end

    def user_response(user)
      response = {
        id: user.id,
        name: user.name,
        email: user.email,
        role: user.role
      }

      case user.role
      when 'doctor'
        response[:doctor_profile] = user.doctor_profile.as_json(only: [:id, :branch, :available_times])
      when 'patient'
        response[:patient_profile] = user.patient_profile.as_json(only: [:id, :birthdate, :phone])
      end

      response
    end
  end
end
