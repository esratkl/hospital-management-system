# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Patient, type: :model do
  describe 'validations' do
    it { should validate_presence_of(:birthdate) }
    it { should validate_presence_of(:phone) }
  end

  describe 'associations' do
    it { should belong_to(:user) }
    it { should have_many(:appointments) }
  end

  describe 'patient information' do
    it 'stores birthdate correctly' do
      patient = create(:patient, birthdate: Date.new(1990, 5, 15))
      expect(patient.birthdate).to eq(Date.new(1990, 5, 15))
    end

    it 'stores phone number' do
      patient = create(:patient, phone: '05551234567')
      expect(patient.phone).to eq('05551234567')
    end
  end
end
