# spec/models/product_variant_spec.rb
require 'rails_helper'

RSpec.describe ProductVariant, type: :model do
  let(:product) { create(:product) }

  describe "Factory" do
    it "possui uma factory padrão válida" do
      variant = build(:product_variant, product: product)
      expect(variant).to be_valid
    end

    it "gera uma variante em promoção válida" do
      variant = build(:product_variant, :in_promotion, product: product)
      expect(variant).to be_valid
      expect(variant.current_price).to eq(249.90)
    end
  end

  describe "Associações" do
    it { is_expected.to belong_to(:product) }
  end

  describe "Validações de Presença e Formato" do
    subject { build(:product_variant, product: product) }

    it { is_expected.to validate_presence_of(:sku) }
    it { is_expected.to validate_uniqueness_of(:sku).case_insensitive }
    it { is_expected.to validate_length_of(:sku).is_at_least(3).is_at_most(50) }

    it { is_expected.to validate_presence_of(:option_label) }
    it { is_expected.to validate_length_of(:option_label).is_at_least(1).is_at_most(100) }

    it "não permite option_label duplicado dentro do mesmo produto" do
      create(:product_variant, product: product, option_label: "Tamanho GG", sku: "SKU-1")
      duplicate = build(:product_variant, product: product, option_label: "Tamanho GG", sku: "SKU-2")

      expect(duplicate).to be_invalid
      expect(duplicate.errors[:option_label]).to include("já está cadastrado para este produto")
    end

    it "permite o mesmo option_label em produtos diferentes" do
      other_product = create(:product)
      create(:product_variant, product: product, option_label: "Tamanho GG", sku: "SKU-1")
      other_variant = build(:product_variant, product: other_product, option_label: "Tamanho GG", sku: "SKU-2")

      expect(other_variant).to be_valid
    end

    it { is_expected.to validate_numericality_of(:stock_quantity).only_integer.is_greater_than_or_equal_to(0) }
    it { is_expected.to validate_numericality_of(:weight_in_grams).only_integer.is_greater_than_or_equal_to(0) }
    it { is_expected.to validate_numericality_of(:price).is_greater_than(0) }
  end

  describe "Regras de Preço Promocional" do
    it "é inválido se o promo_price for maior ou igual ao price regular" do
      variant = build(:product_variant, price: 200.0, promo_price: 200.0, on_sale: true)
      expect(variant).to be_invalid
      expect(variant.errors[:promo_price]).to include("deve ser estritamente menor que o preço regular")
    end

    it "exige promo_price preenchido quando on_sale for true" do
      variant = build(:product_variant, price: 200.0, promo_price: nil, on_sale: true)
      expect(variant).to be_invalid
      expect(variant.errors[:promo_price]).to include("deve ser preenchido quando o item estiver marcado em promoção")
    end
  end

  describe "Normalizações automáticas" do
    it "converte o SKU para maiúsculo e remove espaços em branco" do
      variant = create(:product_variant, product: product, sku: " sp-sku-025 ")
      expect(variant.sku).to eq("SP-SKU-025")
    end
  end

  describe "Métodos de Instância" do
    let(:variant) { create(:product_variant, product: product, price: 300.0, promo_price: 240.0, on_sale: true, stock_quantity: 10, option_label: "0.25mg") }

    describe "#current_price" do
      it "retorna promo_price quando on_sale é true" do
        expect(variant.current_price).to eq(240.0)
      end

      it "retorna price regular quando on_sale é false" do
        variant.update(on_sale: false)
        expect(variant.current_price).to eq(300.0)
      end
    end

    describe "#in_stock?" do
      it "retorna true quando houver estoque" do
        expect(variant.in_stock?).to be true
      end

      it "retorna false quando o estoque for zero" do
        variant.stock_quantity = 0
        expect(variant.in_stock?).to be false
      end
    end

    describe "#discount_percentage" do
      it "calcula a porcentagem correta de desconto" do
        # (300 - 240) / 300 = 20%
        expect(variant.discount_percentage).to eq(20)
      end
    end

    describe "#full_name" do
      it "concatena o nome do produto com o rótulo da variante" do
        expect(variant.full_name).to eq("#{product.name} - 0.25mg")
      end
    end
  end
end
