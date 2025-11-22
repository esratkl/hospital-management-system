# frozen_string_literal: true

FactoryBot.define do
  factory :user do
    name { Faker::Name.name }
    email { Faker::Internet.unique.email }
    password { 'password123' }
    password_confirmation { 'password123' }
    role { :patient }

    trait :admin do
      role { :admin }
    end

    trait :doctor do
      role { :doctor }
      after(:create) do |user|
        create(:doctor, user: user)
      end
    end

    trait :patient do
      role { :patient }
      after(:create) do |user|
        create(:patient, user: user)
      end
    end
  end
end
