# (Público/Catálogo): focado em navegação, busca, filtro por categoria
#  e exibição com SEO (FriendlyId) e paginação (Pagy).
# Utilizando SERVICE
class ProductsController < ApplicationController
  # GET /products
  def index
    result = Products::CatalogSearchService.call(params)

    @pagy = result.pagy
    @products = result.products
    @categories = result.categories
  end

  # GET /products/:slug
  def show
    result = Products::SlugResolverService.call(params[:id] || params[:slug])

    if result.success?
      @product = result.product
      @related_products = result.related_products
    else
      redirect_to products_path, alert: result.error
    end
  end
end
