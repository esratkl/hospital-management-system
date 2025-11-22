module Api
  module V1
    module Admin
      class DashboardController < ApiController
        before_action :ensure_admin

        def users
          @users = User.all
          render json: @users
        end

        def stats
          render json: {
            users_count: User.count,
            doctors_count: User.doctor.count,
            patients_count: User.patient.count,
            appointments_count: Appointment.count
          }
        end

        private

        def ensure_admin
          unless current_user.admin?
            render json: { error: 'Unauthorized' }, status: :unauthorized
          end
        end
      end
    end
  end
end
