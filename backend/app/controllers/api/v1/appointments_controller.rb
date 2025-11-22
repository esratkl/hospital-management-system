# frozen_string_literal: true

module Api
  module V1
    class AppointmentsController < ApiController
      # GET /appointments
      def index
        appointments = case current_user.role
                      when 'doctor'
                        current_user.doctor_profile.appointments
                      when 'patient'
                        current_user.patient_profile.appointments
                      when 'admin'
                        Appointment.all
                      else
                        []
                      end

        render json: appointments.includes(doctor: :user, patient: :user).map { |appt| appointment_json(appt) }
      end

      # POST /appointments
      def create
        # Only patients can create appointments
        unless current_user.patient?
          return render json: { error: 'Only patients can create appointments' }, status: :forbidden
        end

        doctor = Doctor.find_by(id: params[:doctor_id])
        unless doctor
          return render json: { error: 'Doctor not found' }, status: :not_found
        end

        start_time = parse_datetime(params[:date], params[:start_time])
        end_time = parse_datetime(params[:date], params[:end_time])

        # Validate date is in future
        if start_time < Time.current
          return render json: { error: 'Appointment date must be in the future' }, status: :unprocessable_entity
        end

        # Validate end time is after start time
        if end_time <= start_time
          return render json: { error: 'End time must be after start time' }, status: :unprocessable_entity
        end

        # Check doctor availability
        unless doctor_available?(doctor, start_time, end_time)
          return render json: { error: 'Doctor is not available at this time' }, status: :unprocessable_entity
        end

        # Check for conflicting appointments
        if appointment_conflict?(doctor, start_time, end_time)
          return render json: { error: 'This time slot is already booked' }, status: :unprocessable_entity
        end

        appointment = Appointment.new(
          doctor: doctor,
          patient: current_user.patient_profile,
          start_time: start_time,
          end_time: end_time,
          status: :pending
        )

        if appointment.save
          render json: appointment_json(appointment), status: :created
        else
          render json: { errors: appointment.errors.full_messages }, status: :unprocessable_entity
        end
      rescue ArgumentError => e
        render json: { error: "Invalid date/time format: #{e.message}" }, status: :unprocessable_entity
      end

      private

      def parse_datetime(date, time)
        Time.zone.parse("#{date} #{time}")
      end

      def doctor_available?(doctor, start_time, end_time)
        available_times = doctor.available_times
        
        # Parse if it's a JSON string
        if available_times.is_a?(String)
          available_times = JSON.parse(available_times) rescue []
        end
        
        return false unless available_times.is_a?(Array)

        # Check if the requested time falls within any of the doctor's available time ranges
        available_times.any? do |available_range|
          range_start, range_end = available_range.split('-')
          next unless range_start && range_end
          
          available_start = Time.zone.parse("#{start_time.to_date} #{range_start}")
          available_end = Time.zone.parse("#{start_time.to_date} #{range_end}")
          
          # Check if appointment time is within available range
          start_time >= available_start && end_time <= available_end
        end
      end

      def appointment_conflict?(doctor, start_time, end_time)
        doctor.appointments
              .where.not(status: :cancelled)
              .where('start_time < ? AND end_time > ?', end_time, start_time)
              .exists?
      end

      def appointment_json(appointment)
        {
          id: appointment.id,
          doctor: {
            id: appointment.doctor.id,
            name: appointment.doctor.user.name,
            branch: appointment.doctor.branch
          },
          patient: {
            id: appointment.patient.id,
            name: appointment.patient.user.name,
            phone: appointment.patient.phone
          },
          date: appointment.start_time.to_date.to_s,
          start_time: appointment.start_time.strftime('%H:%M'),
          end_time: appointment.end_time.strftime('%H:%M'),
          status: appointment.status,
          created_at: appointment.created_at.iso8601
        }
      end
    end
  end
end
