# frozen_string_literal: true

module Api
  module V1
    module Admin
      class UsersController < ApiController
        before_action :authorize_admin!

        # GET /admin/users
        def index
          users = User.includes(:doctor_profile, :patient_profile).all
          
          render json: users.map { |user| user_json(user) }
        end

        private

        def user_json(user)
          response = {
            id: user.id,
            name: user.name,
            email: user.email,
            role: user.role,
            created_at: user.created_at.iso8601
          }

          case user.role
          when 'doctor'
            if user.doctor_profile
              response[:profile] = {
                id: user.doctor_profile.id,
                branch: user.doctor_profile.branch,
                available_times: parse_available_times(user.doctor_profile.available_times)
              }
            end
          when 'patient'
            if user.patient_profile
              response[:profile] = {
                id: user.patient_profile.id,
                birthdate: user.patient_profile.birthdate,
                phone: user.patient_profile.phone
              }
            end
          end

          response
        end

        def parse_available_times(available_times)
          if available_times.is_a?(String)
            JSON.parse(available_times) rescue []
          else
            available_times
          end
        end
      end
    end
  end
end
