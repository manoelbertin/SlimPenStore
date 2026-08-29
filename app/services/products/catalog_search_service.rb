# app/services/products/catalog_search_service.rb
module Products
  class CatalogSearchService
    include Pagy::Backend

    Result = Struct.new(:pagy, :products, :categories, keyword_init: true)

    attr_reader :params, :scope

    def initialize(params = {}, scope = Product.published)
      @params = params
      @scope = scope
    end

    def self.call(params = {}, scope = Product.published)
      new(params, scope).call
    end

    def call
      products_scope = scope.includes(:category).order(created_at: :desc)
      products_scope = filter_by_category(products_scope)
      products_scope = filter_by_query(products_scope)

      pagy_instance, paginated_products = pagy(products_scope, limit: 12, page: params[:page])

      Result.new(
        pagy: pagy_instance,
        products: paginated_products,
        categories: Category.order(position: :asc, name: :asc)
      )
    end

    private

    def filter_by_category(relation)
      return relation if params[:category].blank?

      relation.joins(:category).where(categories: { slug: params[:category] })
    end

    def filter_by_query(relation)
      return relation if params[:query].blank?

      term = "%#{params[:query].to_s.strip}%"
      relation.where("products.name ILIKE :term OR products.description ILIKE :term", term: term)
    end
  end
end
