class Appointment < ApplicationRecord
  belongs_to :doctor
  belongs_to :patient

  enum :status, { pending: 0, confirmed: 1, cancelled: 2, completed: 3 }

  validates :start_time, presence: true
  validates :end_time, presence: true
end
