FactoryBot.define do
  factory :user do
    sequence(:username) { |n| "user#{n}" }
    first_name { Faker::Name.first_name }
    last_name { Faker::Name.last_name }
    password { "pAssword1234567" }

    trait :admin do
      role { "admin" }
    end
  end
end
