# spec/requests/admin/categories_spec.rb
require 'rails_helper'

RSpec.describe "Admin::Categories", type: :request do
  let!(:admin_user) { create(:user, :admin) }
  let!(:regular_user) { create(:user) }
  let!(:category) { create(:category, name: "Fase Inicial", position: 1) }

  context "quando o usuário não é administrador" do
    it "redireciona visitante não autenticado para a página de login" do
      get admin_categories_path
      expect(response).to redirect_to(new_user_session_path)
    end

    it "redireciona usuário comum para a home com alerta de acesso negado" do
      sign_in regular_user
      get admin_categories_path
      expect(response).to redirect_to(root_path)
      follow_redirect!
      expect(response.body).to include("Acesso restrito a administradores.")
    end
  end

  context "quando autenticado como administrador" do
    before { sign_in admin_user }

    describe "GET /admin/categories" do
      it "retorna 200 OK e lista as categorias cadastradas" do
        get admin_categories_path
        expect(response).to have_http_status(:ok)
        expect(response.body).to include("Fase Inicial")
      end
    end

    describe "POST /admin/categories" do
      it "cria uma nova categoria e redireciona para o índice" do
        expect {
          post admin_categories_path, params: { category: { name: "Nova Linha Max", position: 4 } }
        }.to change(Category, :count).by(1)

        expect(response).to redirect_to(admin_categories_path)
      end
    end

    describe "DELETE /admin/categories/:id" do
      it "não permite excluir categoria com produtos vinculados" do
        create(:product, category: category)

        expect {
          delete admin_category_path(category)
        }.not_to change(Category, :count)

        expect(response).to redirect_to(admin_categories_path)
        follow_redirect!
        expect(response.body).to include("Não é possível excluir uma categoria que possui produtos vinculados.")
      end

      it "exclui com sucesso quando não possui produtos" do
        empty_cat = create(:category, name: "Vazia")

        expect {
          delete admin_category_path(empty_cat)
        }.to change(Category, :count).by(-1)

        expect(response).to redirect_to(admin_categories_path)
      end
    end
  end
end