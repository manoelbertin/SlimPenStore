# spec/services/products/catalog_search_service_spec.rb
require 'rails_helper'

RSpec.describe Products::CatalogSearchService, type: :service do
  let!(:category_a) { create(:category, name: "Fase Inicial") }
  let!(:category_b) { create(:category, name: "Dose Máxima") }
  let!(:product_a) { create(:product, name: "SlimPen Starter 0.25mg", category: category_a, published: true) }
  let!(:product_b) { create(:product, name: "SlimPen Ultra Max 2.4mg", category: category_b, published: true) }
  let!(:unpublished) { create(:product, name: "SlimPen Rascunho", category: category_a, published: false) }

  describe ".call" do
    it "retorna apenas produtos publicados" do
      result = described_class.call({})

      expect(result.products).to include(product_a, product_b)
      expect(result.products).not_to include(unpublished)
    end

    it "filtra corretamente por categoria" do
      result = described_class.call({ category: category_a.slug })

      expect(result.products).to include(product_a)
      expect(result.products).not_to include(product_b)
    end

    it "filtra por termo de busca" do
      result = described_class.call({ query: "Ultra" })

      expect(result.products).to include(product_b)
      expect(result.products).not_to include(product_a)
    end

    it "retorna a instância de paginação do Pagy" do
      result = described_class.call({})

      expect(result.pagy).to be_present
      expect(result.categories).to be_present
    end
  end
end
