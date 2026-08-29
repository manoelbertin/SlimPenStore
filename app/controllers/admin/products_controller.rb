# app/controllers/admin/products_controller.rb
module Admin
  class ProductsController < BaseController
    before_action :set_product, only: [:edit, :update, :destroy, :purge_image]
    before_action :load_categories, only: [:new, :create, :edit, :update]

    # GET /admin/products
    def index
      @products = Product.includes(:category).order(created_at: :desc)

      # Filtros rápidos no painel administrativo
      if params[:category_id].present?
        @products = @products.where(category_id: params[:category_id])
      end

      if params[:query].present?
        term = "%#{params[:query].to_s.strip}%"
        @products = @products.where("products.name ILIKE :t OR products.sku ILIKE :t", t: term)
      end

      @categories = Category.order(position: :asc, name: :asc)
    end

    # GET /admin/products/new
    def new
      @product = Product.new(published: true, stock_quantity: 10)
    end

    # POST /admin/products
    def create
      @product = Product.new(product_params)

      if @product.save
        redirect_to admin_products_path, notice: "Produto '#{@product.name}' cadastrado com sucesso."
      else
        render :new, status: :unprocessable_entity
      end
    end

    # GET /admin/products/:id/edit
    def edit
    end

    # PATCH/PUT /admin/products/:id
    def update
      # Se novas imagens forem enviadas, anexa sem sobrescrever as anteriores
      if params[:product][:images].present?
        @product.images.attach(params[:product][:images])
      end

      if @product.update(product_params.except(:images))
        redirect_to admin_products_path, notice: "Produto '#{@product.name}' atualizado com sucesso."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    # DELETE /admin/products/:id
    def destroy
      if @product.destroy
        redirect_to admin_products_path, notice: "Produto removido com sucesso."
      else
        redirect_to admin_products_path, alert: "Erro ao remover produto."
      end
    end

    # DELETE /admin/products/:id/purge_image?image_id=X
    def purge_image
      image = @product.images.find_by(id: params[:image_id])

      if image
        image.purge_later
        redirect_to edit_admin_product_path(@product), notice: "Imagem removida com sucesso."
      else
        redirect_to edit_admin_product_path(@product), alert: "Imagem não encontrada."
      end
    end

    private

    def set_product
      @product = Product.friendly.find(params[:id])
    rescue ActiveRecord::RecordNotFound
      redirect_to admin_products_path, alert: "Produto não encontrado."
    end

    def load_categories
      @categories = Category.order(position: :asc, name: :asc)
    end

    def product_params
      params.require(:product).permit(
        :name,
        :category_id,
        :sku,
        :description,
        :price,
        :promo_price,
        :on_sale,
        :published,
        :stock_quantity,
        images: []
      )
    end
  end
end
