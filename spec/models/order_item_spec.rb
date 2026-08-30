# spec/models/order_item_spec.rb
require 'rails_helper'

RSpec.describe OrderItem, type: :model do
  let(:product) { create(:product, name: "SlimPen Starter") }
  let(:variant) { create(:product_variant, product: product, option_label: "0.25mg", sku: "SP-025", price: 250.0) }
  let(:order) { create(:order) }

  describe "Factory" do
    it "possui uma factory válida" do
      item = build(:order_item, order: order, product_variant: variant)
      expect(item).to be_valid
    end
  end

  describe "Associações" do
    it { is_expected.to belong_to(:order) }
    it { is_expected.to belong_to(:product_variant) }
  end

  describe "Snapshot de Dados da Variante e Cálculos" do
    it "preenche automaticamente product_name, variant_name, sku e unit_price a partir da variante" do
      item = OrderItem.create!(order: order, product_variant: variant, quantity: 2)

      expect(item.product_name).to eq("SlimPen Starter")
      expect(item.variant_name).to eq("0.25mg")
      expect(item.sku).to eq("SP-025")
      expect(item.unit_price).to eq(250.0)
      expect(item.subtotal).to eq(500.0)
    end

    it "mantém o preço congelado mesmo se o preço da variante for alterado posteriormente" do
      item = OrderItem.create!(order: order, product_variant: variant, quantity: 1)

      variant.update!(price: 400.0)

      expect(item.reload.unit_price).to eq(250.0)
      expect(item.subtotal).to eq(250.0)
    end
  end

  describe "Validações" do
    it { is_expected.to validate_numericality_of(:quantity).only_integer.is_greater_than(0) }
    it { is_expected.to validate_numericality_of(:unit_price).is_greater_than(0) }
  end
end
