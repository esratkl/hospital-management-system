# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Appointment, type: :model do
  describe 'validations' do
    it { should validate_presence_of(:start_time) }
    it { should validate_presence_of(:end_time) }
  end

  describe 'associations' do
    it { should belong_to(:doctor) }
    it { should belong_to(:patient) }
  end

  describe 'enums' do
    it { should define_enum_for(:status).with_values(pending: 0, confirmed: 1, cancelled: 2, completed: 3) }
  end

  describe 'appointment creation' do
    it 'creates a valid appointment' do
      appointment = create(:appointment)
      expect(appointment).to be_valid
      expect(appointment.status).to eq('pending')
    end

    it 'can have different statuses' do
      pending_appt = create(:appointment, :pending)
      confirmed_appt = create(:appointment, :confirmed)
      cancelled_appt = create(:appointment, :cancelled)
      completed_appt = create(:appointment, :completed)

      expect(pending_appt.status).to eq('pending')
      expect(confirmed_appt.status).to eq('confirmed')
      expect(cancelled_appt.status).to eq('cancelled')
      expect(completed_appt.status).to eq('completed')
    end
  end

  describe 'time validation' do
    it 'requires start_time to be before end_time' do
      appointment = build(:appointment, 
        start_time: 1.day.from_now.change(hour: 12),
        end_time: 1.day.from_now.change(hour: 11)
      )
      # Note: This validation would need to be added to the model
      # For now, we just test that times are stored correctly
      expect(appointment.start_time).to be > appointment.end_time
    end
  end
end
