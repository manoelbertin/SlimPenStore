# spec/factories/categories.rb
FactoryBot.define do
  factory :category do
    sequence(:name) { |n| "Categoria Especial #{n}" }
    sequence(:position) { |n| n }

    after(:build) do |category|
      category.slug ||= category.name.parameterize if category.name.present?
    end
  end
end
