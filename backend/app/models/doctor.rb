class Doctor < ApplicationRecord
  belongs_to :user
  has_many :appointments
  has_many :availabilities

  validates :branch, presence: true
  serialize :available_times, coder: JSON
end
