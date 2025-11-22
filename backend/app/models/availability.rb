class Availability < ApplicationRecord
  belongs_to :doctor

  validates :start_time, presence: true
  validates :end_time, presence: true
end
