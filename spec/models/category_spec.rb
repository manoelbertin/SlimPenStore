# spec/models/category_spec.rb
require 'rails_helper'

RSpec.describe Category, type: :model do
  subject(:category) { build(:category) }

  describe "Factory" do
    it "possui uma factory válida" do
      expect(category).to be_valid
    end
  end

  describe "Associações" do
    it { is_expected.to have_many(:products).dependent(:restrict_with_error) }
  end

  describe "Validações" do
    context "para o campo name" do
      it { is_expected.to validate_presence_of(:name) }
      it { is_expected.to validate_uniqueness_of(:name).case_insensitive }
      it { is_expected.to validate_length_of(:name).is_at_least(2).is_at_most(80) }
    end

    context "para o campo position" do
      it { is_expected.to validate_numericality_of(:position).only_integer.is_greater_than_or_equal_to(0) }
    end
  end

  describe "FriendlyId (Slug)" do
    it "gera um slug parametrizado a partir do nome ao salvar" do
      cat = create(:category, name: "Canetas Emagrecedoras")
      expect(cat.slug).to eq("canetas-emagrecedoras")
    end

    it "atualiza o slug automaticamente quando o nome da categoria é alterado" do
      cat = create(:category, name: "Tratamentos Iniciais")
      cat.update(name: "Tratamentos Avancados")
      expect(cat.slug).to eq("tratamentos-avancados")
    end
  end

  describe "Ordenação (.default_scope)" do
    it "ordena as categorias pela coluna position crescentemente" do
      cat_high = create(:category, name: "B Categorias", position: 10)
      cat_low = create(:category, name: "A Categorias", position: 1)

      expect(described_class.all).to eq([cat_low, cat_high])
    end
  end
end
