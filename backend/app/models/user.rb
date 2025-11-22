class User < ApplicationRecord
  has_secure_password

  enum :role, { patient: 0, doctor: 1, admin: 2 }

  has_one :doctor_profile, class_name: 'Doctor', dependent: :destroy
  has_one :patient_profile, class_name: 'Patient', dependent: :destroy

  validates :name, presence: true
  validates :email, presence: true, uniqueness: { case_sensitive: false }, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :role, presence: true
  validates :password, length: { minimum: 6 }, if: -> { new_record? || !password.nil? }
end
