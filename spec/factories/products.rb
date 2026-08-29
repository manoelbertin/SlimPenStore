# spec/factories/products.rb
FactoryBot.define do
  factory :product do
    association :category
    sequence(:name) { |n| "SlimPen #{n} Regular" }
    sequence(:sku) { |n| "SP-SKU-#{n}" }
    description { "Dispositivo dosador de precisão para controle metabólico." }
    price { 299.90 }
    promo_price { nil }
    on_sale { false }
    published { true }
    stock_quantity { 20 }

    after(:build) do |product|
      product.slug ||= product.name.parameterize if product.name.present?
    end

    # usar as traits :in_promotion (ou :on_sale) e :out_of_stock:

    # Trait para produto despublicado
    trait :unpublished do
      published { false }
    end

    # Trait para produto em promoção (compatível com :in_promotion e :on_sale)
    trait :in_promotion do
      on_sale { true }
      promo_price { 199.90 }
    end

    trait :on_sale do
      in_promotion
    end

    # Trait para produto sem estoque
    trait :out_of_stock do
      stock_quantity { 0 }
    end
  end
end
