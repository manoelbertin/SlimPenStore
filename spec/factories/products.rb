# spec/factories/products.rb
FactoryBot.define do
  factory :product do
    association :category
    name { "SlimPen #{Faker::Commerce.product_name} #{SecureRandom.hex(2)}" }
    description { Faker::Lorem.paragraph(sentence_count: 3) }
    sku { "SP-#{SecureRandom.alphanumeric(8).upcase}" }
    price { 249.90 }
    promo_price { nil }
    on_sale { false }
    published { true }
    stock_quantity { 25 }

    trait :in_promotion do
      on_sale { true }
      promo_price { 199.90 }
    end

    trait :out_of_stock do
      stock_quantity { 0 }
    end

    trait :draft do
      published { false }
    end
  end
end
