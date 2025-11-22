module Api
  module V1
    class DoctorsController < ApiController
      skip_before_action :authenticate_request!, only: [:index, :show]

      def index
        doctors = Doctor.includes(:user).all
        render json: doctors.map { |doctor| doctor_json(doctor) }
      end

      def show
        doctor = Doctor.includes(:user).find(params[:id])
        render json: doctor_json(doctor)
      end

      private

      def doctor_json(doctor)
        {
          id: doctor.id,
          name: doctor.user.name,
          email: doctor.user.email,
          branch: doctor.branch,
          available_times: doctor.available_times
        }
      end
    end
  end
end
