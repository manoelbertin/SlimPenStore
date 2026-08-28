# spec/models/product_spec.rb
require 'rails_helper'

RSpec.describe Product, type: :model do
  subject(:product) { build(:product) }

  describe "Factory" do
    it "possui uma factory padrão válida" do
      expect(product).to be_valid
    end

    it "gera um produto em promoção válido" do
      promo_product = build(:product, :in_promotion)
      expect(promo_product).to be_valid
      expect(promo_product.current_price).to eq(199.90)
    end
  end

  describe "Associações" do
    it { is_expected.to belong_to(:category) }
  end

  describe "Validações" do
    context "para o campo name" do
      it { is_expected.to validate_presence_of(:name) }
      it { is_expected.to validate_length_of(:name).is_at_least(2).is_at_most(150) }
    end

    context "para o campo description" do
      it { is_expected.to validate_presence_of(:description) }
    end

    context "para o campo sku" do
      it { is_expected.to validate_uniqueness_of(:sku).case_insensitive.allow_blank }
    end

    context "para o campo stock_quantity" do
      it { is_expected.to validate_numericality_of(:stock_quantity).only_integer.is_greater_than_or_equal_to(0) }
    end

    context "para os campos de preço" do
      it { is_expected.to validate_numericality_of(:price).is_greater_than(0) }

      it "é inválido se o promo_price for maior ou igual ao price regular" do
        product.price = 100.00
        product.promo_price = 150.00
        product.on_sale = true
        expect(product).not_to be_valid
        expect(product.errors[:promo_price]).to be_present
      end

      it "exige promo_price quando on_sale for true" do
        product.on_sale = true
        product.promo_price = nil
        expect(product).not_to be_valid
        expect(product.errors[:promo_price]).to include("deve ser preenchido quando o produto estiver em promoção")
      end
    end
  end

  describe "FriendlyId (Slug)" do
    it "gera o slug automaticamente com base no name" do
      item = create(:product, name: "SlimPen Pro Max")
      expect(item.slug).to eq("slimpen-pro-max")
    end
  end

  describe "Métodos de Instância" do
    describe "#current_price" do
      it "retorna o promo_price quando on_sale é true" do
        item = build(:product, price: 300.00, promo_price: 250.00, on_sale: true)
        expect(item.current_price).to eq(250.00)
      end

      it "retorna o price regular quando on_sale é false" do
        item = build(:product, price: 300.00, promo_price: 250.00, on_sale: false)
        expect(item.current_price).to eq(300.00)
      end
    end

    describe "#in_stock?" do
      it "retorna true se houver estoque disponível" do
        expect(product.in_stock?).to be true
      end

      it "retorna false se o estoque for 0" do
        out_of_stock_item = build(:product, :out_of_stock)
        expect(out_of_stock_item.in_stock?).to be false
      end
    end
  end
end
