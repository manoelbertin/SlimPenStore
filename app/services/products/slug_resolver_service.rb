# app/services/products/slug_resolver_service.rb
module Products
  class SlugResolverService
    Result = Struct.new(:success, :product, :related_products, :error, keyword_init: true) do
      def success?
        success
      end
    end

    attr_reader :identifier, :scope

    def initialize(identifier, scope = Product.published)
      @identifier = identifier
      @scope = scope
    end

    def self.call(identifier, scope = Product.published)
      new(identifier, scope).call
    end

    def call
      product = scope.friendly.find(identifier)

      related = scope.where(category_id: product.category_id)
                     .where.not(id: product.id)
                     .limit(4)

      Result.new(
        success: true,
        product: product,
        related_products: related,
        error: nil
      )
    rescue ActiveRecord::RecordNotFound
      Result.new(
        success: false,
        product: nil,
        related_products: [],
        error: "Produto não encontrado ou indisponível."
      )
    end
  end
end
