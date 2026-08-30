# spec/factories/product_variants.rb
FactoryBot.define do
  factory :product_variant do
    association :product
    sequence(:sku) { |n| "SP-VAR-#{n}" }
    option_label { "0.25mg Starter" }
    price { 299.90 }
    promo_price { nil }
    on_sale { false }
    stock_quantity { 15 }
    weight_in_grams { 150 }
    active { true }

    trait :in_promotion do
      on_sale { true }
      promo_price { 249.90 }
    end

    trait :out_of_stock do
      stock_quantity { 0 }
    end

    trait :inactive do
      active { false }
    end

    trait :size_gg do
      option_label { "Tamanho GG" }
      sku { "CLOTH-TSHIRT-GG" }
      weight_in_grams { 250 }
    end
  end
end
