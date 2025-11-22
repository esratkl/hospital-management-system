# frozen_string_literal: true

require 'rails_helper'

RSpec.describe User, type: :model do
  describe 'validations' do
    subject { build(:user) }

    it { should validate_presence_of(:name) }
    it { should validate_presence_of(:email) }
    it { should validate_uniqueness_of(:email).case_insensitive }
    it { should validate_presence_of(:role) }
    it { should validate_length_of(:password).is_at_least(6).on(:create) }
    
    it 'validates email format' do
      user = build(:user, email: 'invalid_email')
      expect(user).not_to be_valid
      expect(user.errors[:email]).to include('is invalid')
    end
  end

  describe 'associations' do
    it { should have_one(:doctor_profile).class_name('Doctor').dependent(:destroy) }
    it { should have_one(:patient_profile).class_name('Patient').dependent(:destroy) }
  end

  describe 'enums' do
    it { should define_enum_for(:role).with_values(patient: 0, doctor: 1, admin: 2) }
  end

  describe 'password encryption' do
    it 'encrypts password using BCrypt' do
      user = create(:user, password: 'password123')
      expect(user.password_digest).not_to eq('password123')
      expect(user.authenticate('password123')).to eq(user)
    end

    it 'does not authenticate with wrong password' do
      user = create(:user, password: 'password123')
      expect(user.authenticate('wrong_password')).to be_falsey
    end
  end

  describe 'role-based profile creation' do
    it 'can have a doctor profile when role is doctor' do
      user = create(:user, :doctor)
      expect(user.doctor_profile).to be_present
      expect(user.doctor_profile).to be_a(Doctor)
    end

    it 'can have a patient profile when role is patient' do
      user = create(:user, :patient)
      expect(user.patient_profile).to be_present
      expect(user.patient_profile).to be_a(Patient)
    end

    it 'admin users have no profile' do
      user = create(:user, :admin)
      expect(user.doctor_profile).to be_nil
      expect(user.patient_profile).to be_nil
    end
  end
end
