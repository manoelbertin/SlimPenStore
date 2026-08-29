# spec/services/products/slug_resolver_service_spec.rb
require 'rails_helper'

RSpec.describe Products::SlugResolverService, type: :service do
  let!(:category) { create(:category, name: "Fase Inicial") }
  let!(:product) { create(:product, name: "SlimPen Starter 0.25mg", category: category, published: true) }
  let!(:related) { create(:product, name: "SlimPen Adapt 0.50mg", category: category, published: true) }
  let!(:unpublished) { create(:product, name: "SlimPen Inativo", category: category, published: false) }

  describe ".call" do
    it "resolve com sucesso ao buscar por slug válido" do
      result = described_class.call(product.slug)

      expect(result.success?).to be true
      expect(result.product).to eq(product)
      expect(result.related_products).to include(related)
    end

    it "retorna falha amigável quando o slug não existe" do
      result = described_class.call("slug-inexistente")

      expect(result.success?).to be false
      expect(result.product).to be_nil
      expect(result.error).to eq("Produto não encontrado ou indisponível.")
    end

    it "retorna falha quando o produto existe mas está despublicado" do
      result = described_class.call(unpublished.slug)

      expect(result.success?).to be false
      expect(result.product).to be_nil
    end
  end
end
