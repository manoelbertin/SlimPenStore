# spec/factories/categories.rb
FactoryBot.define do
  factory :category do
    name { "#{Faker::Commerce.unique.department(max: 1)} #{SecureRandom.hex(3)}" }
    position { 0 }
  end
end
