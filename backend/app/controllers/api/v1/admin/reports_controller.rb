# frozen_string_literal: true

module Api
  module V1
    module Admin
      class ReportsController < ApiController
        before_action :authorize_admin!

        # GET /admin/reports
        def index
          render json: {
            total_appointments: total_appointments,
            doctor_statistics: doctor_statistics,
            daily_appointments: daily_appointments,
            status_breakdown: status_breakdown
          }
        end

        private

        def total_appointments
          Appointment.count
        end

        def doctor_statistics
          Doctor.includes(:user, :appointments).map do |doctor|
            appointments = doctor.appointments
            
            {
              doctor_id: doctor.id,
              doctor_name: doctor.user.name,
              branch: doctor.branch,
              total_appointments: appointments.count,
              pending: appointments.where(status: :pending).count,
              confirmed: appointments.where(status: :confirmed).count,
              cancelled: appointments.where(status: :cancelled).count,
              completed: appointments.where(status: :completed).count
            }
          end
        end

        def daily_appointments
          # Get appointments from the last 30 days
          start_date = 30.days.ago.to_date
          end_date = Date.current

          appointments_by_date = Appointment
            .where(start_time: start_date.beginning_of_day..end_date.end_of_day)
            .group("DATE(start_time)")
            .count

          # Fill in missing dates with 0
          (start_date..end_date).map do |date|
            {
              date: date.to_s,
              count: appointments_by_date[date] || 0
            }
          end
        end

        def status_breakdown
          {
            pending: Appointment.where(status: :pending).count,
            confirmed: Appointment.where(status: :confirmed).count,
            cancelled: Appointment.where(status: :cancelled).count,
            completed: Appointment.where(status: :completed).count
          }
        end
      end
    end
  end
end
