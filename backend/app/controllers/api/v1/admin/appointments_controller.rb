# frozen_string_literal: true

module Api
  module V1
    module Admin
      class AppointmentsController < ApiController
        before_action :authorize_admin!

        # GET /admin/appointments
        def index
          appointments = Appointment.includes(doctor: :user, patient: :user).all
          
          # Optional filtering by status
          if params[:status].present?
            appointments = appointments.where(status: params[:status])
          end

          # Optional filtering by date range
          if params[:start_date].present? && params[:end_date].present?
            start_date = Date.parse(params[:start_date])
            end_date = Date.parse(params[:end_date])
            appointments = appointments.where(start_time: start_date.beginning_of_day..end_date.end_of_day)
          end

          render json: appointments.order(start_time: :desc).map { |appt| appointment_json(appt) }
        end

        private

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
              email: appointment.patient.user.email,
              phone: appointment.patient.phone
            },
            date: appointment.start_time.to_date.to_s,
            start_time: appointment.start_time.strftime('%H:%M'),
            end_time: appointment.end_time.strftime('%H:%M'),
            status: appointment.status,
            created_at: appointment.created_at.iso8601,
            updated_at: appointment.updated_at.iso8601
          }
        end
      end
    end
  end
end
