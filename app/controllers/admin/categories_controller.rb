# app/controllers/admin/categories_controller.rb
module Admin
  class CategoriesController < BaseController
    before_action :set_category, only: [:edit, :update, :destroy]

    # GET /admin/categories
    def index
      @categories = Category.order(position: :asc, name: :asc)
    end

    # GET /admin/categories/new
    def new
      @category = Category.new(position: next_position)
    end

    # POST /admin/categories
    def create
      @category = Category.new(category_params)

      if @category.save
        redirect_to admin_categories_path, notice: "Categoria criada com sucesso."
      else
        render :new, status: :unprocessable_entity
      end
    end

    # GET /admin/categories/:id/edit
    def edit
    end

    # PATCH/PUT /admin/categories/:id
    def update
      if @category.update(category_params)
        redirect_to admin_categories_path, notice: "Categoria atualizada com sucesso."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    # DELETE /admin/categories/:id
    def destroy
      if @category.products.any?
        redirect_to admin_categories_path, alert: "Não é possível excluir uma categoria que possui produtos vinculados."
      elsif @category.destroy
        redirect_to admin_categories_path, notice: "Categoria excluída com sucesso."
      else
        redirect_to admin_categories_path, alert: "Erro ao excluir a categoria."
      end
    end

    private

    def set_category
      @category = Category.friendly.find(params[:id])
    rescue ActiveRecord::RecordNotFound
      redirect_to admin_categories_path, alert: "Categoria não encontrada."
    end

    def category_params
      params.require(:category).permit(:name, :position)
    end

    def next_position
      (Category.maximum(:position) || 0) + 1
    end
  end
end
