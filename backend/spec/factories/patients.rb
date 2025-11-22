# frozen_string_literal: true

FactoryBot.define do
  factory :patient do
    association :user, factory: [:user, :patient], strategy: :build
    birthdate { Faker::Date.birthday(min_age: 18, max_age: 80) }
    phone { Faker::PhoneNumber.cell_phone }
  end
end
