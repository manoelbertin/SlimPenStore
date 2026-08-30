# spec/models/order_spec.rb
require 'rails_helper'

RSpec.describe Order, type: :model do
  let(:user) { create(:user) }
  let(:address) { create(:address, user: user) }

  describe "Factory" do
    it "possui uma factory padrão válida" do
      order = build(:order, user: user)
      expect(order).to be_valid
    end

    it "gera pedido completo com itens através do trait :with_items" do
      order = create(:order, :with_items, user: user)
      expect(order.order_items.count).to eq(2)
      expect(order.grand_total).to be > 0
    end
  end

  describe "Associações" do
    it { is_expected.to belong_to(:user) }
    it { is_expected.to have_many(:order_items).dependent(:destroy) }
    it { is_expected.to have_many(:product_variants).through(:order_items) }
  end

  describe "Validações" do
    subject { build(:order, user: user) }

    it { is_expected.to validate_presence_of(:shipping_snapshot) }
    it { is_expected.to validate_numericality_of(:shipping_fee).is_greater_than_or_equal_to(0) }
    it { is_expected.to validate_numericality_of(:discount_amount).is_greater_than_or_equal_to(0) }
  end

  describe "Geração de Número de Pedido (order_number)" do
    it "gera automaticamente um order_number no formato SP-ANO-XXXXXX ao criar" do
      order = create(:order, user: user)
      expect(order.order_number).to match(/\ASP-#{Time.current.year}-[A-Z0-9]{6}\z/)
    end
  end

  describe "Snapshot de Entrega (#capture_shipping_address!)" do
    it "copia e congela os dados do endereço no JSON shipping_snapshot" do
      order = build(:order, user: user, shipping_snapshot: {})
      order.capture_shipping_address!(address)

      expect(order.shipping_snapshot["recipient_name"]).to eq(address.recipient_name)
      expect(order.shipping_snapshot["street"]).to eq(address.street)
      expect(order.shipping_snapshot["city"]).to eq(address.city)
      expect(order.shipping_snapshot["zipcode"]).to eq(address.formatted_zipcode)
    end

    it "formata o endereço completo de entrega a partir do snapshot" do
      order = build(:order, user: user)
      order.capture_shipping_address!(address)

      expect(order.formatted_shipping_address).to include(address.street)
      expect(order.formatted_shipping_address).to include(address.city)
      expect(order.formatted_shipping_address).to include(address.formatted_zipcode)
    end
  end

  describe "Cálculo de Totais" do
    let(:product) { create(:product) }
    let(:variant1) { create(:product_variant, product: product, option_label: "Dose 0.25mg", price: 100.0) }
    let(:variant2) { create(:product_variant, product: product, option_label: "Dose 0.50mg", price: 150.0) }

    it "calcula items_total e grand_total considerando frete e desconto" do
      order = build(:order, user: user, shipping_fee: 30.0, discount_amount: 20.0)
      order.order_items.build(product_variant: variant1, quantity: 2, unit_price: 100.0, subtotal: 200.0)
      order.order_items.build(product_variant: variant2, quantity: 1, unit_price: 150.0, subtotal: 150.0)

      order.save!

      expect(order.items_total).to eq(350.0)
      expect(order.grand_total).to eq(360.0)
    end
  end
end