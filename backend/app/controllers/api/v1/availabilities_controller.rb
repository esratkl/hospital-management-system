module Api
  module V1
    class AvailabilitiesController < ApiController
      def index
        doctor_id = params[:doctor_id] || params[:id]
        @doctor = Doctor.find(doctor_id)
        @availabilities = @doctor.availabilities.where('start_time > ?', Time.current)
        render json: @availabilities
      end

      def create
        return render json: { error: 'Unauthorized' }, status: :unauthorized unless current_user.doctor?

        @availability = current_user.doctor_profile.availabilities.build(availability_params)
        if @availability.save
          render json: @availability, status: :created
        else
          render json: @availability.errors, status: :unprocessable_entity
        end
      end

      def destroy
        @availability = current_user.doctor_profile.availabilities.find(params[:id])
        @availability.destroy
        head :no_content
      end

      private

      def availability_params
        params.require(:availability).permit(:start_time, :end_time)
      end
    end
  end
end
