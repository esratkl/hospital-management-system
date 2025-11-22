# frozen_string_literal: true

FactoryBot.define do
  factory :appointment do
    association :doctor
    association :patient
    start_time { 1.day.from_now.change(hour: 10, min: 0) }
    end_time { 1.day.from_now.change(hour: 11, min: 0) }
    status { :pending }

    trait :confirmed do
      status { :confirmed }
    end

    trait :cancelled do
      status { :cancelled }
    end

    trait :completed do
      status { :completed }
    end
  end
end
