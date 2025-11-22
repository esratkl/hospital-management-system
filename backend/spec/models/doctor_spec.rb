# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Doctor, type: :model do
  describe 'validations' do
    it { should validate_presence_of(:branch) }
  end

  describe 'associations' do
    it { should belong_to(:user) }
    it { should have_many(:appointments) }
    it { should have_many(:availabilities) }
  end

  describe 'available_times' do
    it 'can store available times as JSONB' do
      doctor = create(:doctor, available_times: ['09:00-12:00', '14:00-17:00'])
      expect(doctor.available_times).to eq(['09:00-12:00', '14:00-17:00'])
    end

    it 'can handle JSON string format' do
      doctor = create(:doctor)
      doctor.update_column(:available_times, '["09:00-12:00", "14:00-17:00"]')
      doctor.reload
      expect(doctor.available_times).to be_a(String)
    end
  end
end
