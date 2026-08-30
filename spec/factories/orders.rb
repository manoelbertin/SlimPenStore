# spec/factories/orders.rb
FactoryBot.define do
  factory :order do
    association :user
    status { :pending }
    shipping_fee { 25.00 }
    discount_amount { 0.0 }
    payment_method { "pix" }
    shipping_snapshot do
      {
        recipient_name: "Manoel Carlo Bertin",
        street: "Avenida Jornalista Alberto Francisco Torres",
        number: "340",
        address_detail: "Apto 802",
        neighborhood: "Icaraí",
        city: "Niterói",
        state: "RJ",
        zipcode: "24230-006",
        label: "Residencial",
        captured_at: Time.current
      }
    end

    trait :paid do
      status { :paid }
    end

    trait :shipped do
      status { :shipped }
    end

    trait :with_items do
      transient do
        items_count { 2 }
      end

      after(:build) do |order, evaluator|
        order.order_items = build_list(:order_item, evaluator.items_count, order: order)
        order.recalculate_totals
      end
    end
  end
end