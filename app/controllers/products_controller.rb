# app/controllers/products_controller.rb
class ProductsController < ApplicationController
  def index
    @pagy, @products = pagy(Product.published.order(created_at: :desc))
  end
end
