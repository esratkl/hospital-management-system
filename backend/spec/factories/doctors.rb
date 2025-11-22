# frozen_string_literal: true

FactoryBot.define do
  factory :doctor do
    association :user, factory: [:user, :doctor], strategy: :build
    branch { ['Cardiology', 'Neurology', 'Pediatrics', 'Orthopedics'].sample }
    available_times { ['09:00-12:00', '14:00-17:00'] }
  end
end
