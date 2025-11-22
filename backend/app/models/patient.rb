class Patient < ApplicationRecord
  belongs_to :user
  has_many :appointments

  validates :birthdate, presence: true
  validates :phone, presence: true
end
