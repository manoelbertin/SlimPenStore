# spec/factories/addresses.rb
FactoryBot.define do
  factory :address do
    association :user
    label { "Residencial" }
    recipient_name { "Carlos Eduardo Silva" }
    street { "Avenida Jornalista Alberto Francisco Torres" }
    number { "340" }
    neighborhood { "Icaraí" }
    address_detail { "Apto 802" }
    zipcode { "24230-006" }
    city { "Niterói" }
    state { "RJ" }
    default_address { false }

    trait :default do
      default_address { true }
    end

    trait :commercial do
      label { "Comercial / Consultório" }
      address_detail { "Sala 504" }
    end
  end
end
