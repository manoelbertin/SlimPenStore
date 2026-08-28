# spec/factories/users.rb
FactoryBot.define do
  factory :user do
    name { Faker::Name.name }
    email { Faker::Internet.unique.email }
    phone { Faker::PhoneNumber.cell_phone_in_e164.first(20) }
    password { "Password@123" }
    password_confirmation { "Password@123" }
    role { :user }

    trait :admin do
      role { :admin }
    end
  end
end
