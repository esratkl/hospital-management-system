# frozen_string_literal: true

module Api
  module V1
    class DoctorAvailabilitiesController < ApiController
      skip_before_action :authenticate_request!, only: [:show]

      # GET /doctors/:id/available
      def show
        doctor = Doctor.find(params[:id])
        
        # Get available time slots from doctor's available_times JSONB field
        available_slots = parse_available_times(doctor.available_times)
        
        # Get existing appointments for this doctor
        existing_appointments = doctor.appointments
                                      .where('start_time >= ?', Time.current)
                                      .pluck(:start_time, :end_time)
        
        # Filter out booked slots
        available_slots = filter_booked_slots(available_slots, existing_appointments)
        
        render json: {
          doctor_id: doctor.id,
          doctor_name: doctor.user.name,
          branch: doctor.branch,
          available_slots: available_slots
        }
      rescue ActiveRecord::RecordNotFound
        render json: { error: 'Doctor not found' }, status: :not_found
      end

      private

      def parse_available_times(available_times)
        # Parse if it's a JSON string
        if available_times.is_a?(String)
          available_times = JSON.parse(available_times) rescue []
        end
        
        return [] unless available_times.is_a?(Array)
        
        slots = []
        # Generate slots for the next 7 days
        7.times do |day_offset|
          date = Date.current + day_offset.days
          
          available_times.each do |time_range|
            start_time, end_time = time_range.split('-')
            next unless start_time && end_time
            
            slot_start = Time.zone.parse("#{date} #{start_time}")
            slot_end = Time.zone.parse("#{date} #{end_time}")
            
            # Skip past times
            next if slot_start < Time.current
            
            slots << {
              date: date.to_s,
              start_time: slot_start.strftime('%H:%M'),
              end_time: slot_end.strftime('%H:%M'),
              datetime: slot_start.iso8601
            }
          end
        end
        
        slots
      end

      def filter_booked_slots(available_slots, existing_appointments)
        available_slots.reject do |slot|
          slot_start = Time.zone.parse("#{slot[:date]} #{slot[:start_time]}")
          slot_end = Time.zone.parse("#{slot[:date]} #{slot[:end_time]}")
          
          # Check if this slot overlaps with any existing appointment
          existing_appointments.any? do |appt_start, appt_end|
            (slot_start < appt_end) && (slot_end > appt_start)
          end
        end
      end
    end
  end
end
