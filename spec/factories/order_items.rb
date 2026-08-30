# spec/factories/order_items.rb
FactoryBot.define do
  factory :order_item do
    association :order
    association :product_variant
    product_name { product_variant.product.name }
    variant_name { product_variant.option_label }
    sku { product_variant.sku }
    unit_price { product_variant.current_price }
    quantity { 1 }
    subtotal { unit_price * quantity }
  end
end
