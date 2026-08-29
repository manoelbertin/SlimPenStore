# spec/requests/admin/products_spec.rb
require 'rails_helper'

RSpec.describe "Admin::Products", type: :request do
  let!(:admin_user) { create(:user, :admin) }
  let!(:regular_user) { create(:user) }
  let!(:category) { create(:category, name: "Tratamento Contínuo") }
  let!(:product) { create(:product, name: "SlimPen Pro Balance 1.0mg", category: category) }

  context "quando o usuário não é administrador" do
    it "redireciona visitante não autenticado para login" do
      get admin_products_path
      expect(response).to redirect_to(new_user_session_path)
    end

    it "redireciona usuário comum para a raiz com alerta" do
      sign_in regular_user
      get admin_products_path
      expect(response).to redirect_to(root_path)
      follow_redirect!
      expect(response.body).to include("Acesso restrito a administradores.")
    end
  end

  context "quando autenticado como administrador" do
    before { sign_in admin_user }

    describe "GET /admin/products" do
      it "retorna 200 OK e lista os produtos cadastrados" do
        get admin_products_path
        expect(response).to have_http_status(:ok)
        expect(response.body).to include("SlimPen Pro Balance 1.0mg")
      end
    end

    describe "POST /admin/products" do
      it "cria um novo produto com sucesso" do
        expect {
          post admin_products_path, params: {
            product: {
              name: "SlimPen Nova Dosagem 2.0mg",
              category_id: category.id,
              sku: "SP-TEST-200",
              description: "Nova dosagem calibrada para emagrecimento.",
              price: 499.90,
              stock_quantity: 15,
              published: true
            }
          }
        }.to change(Product, :count).by(1)

        expect(response).to redirect_to(admin_products_path)
      end
    end

    describe "PATCH /admin/products/:id" do
      it "atualiza os dados do produto" do
        patch admin_product_path(product), params: { product: { price: 349.90 } }

        expect(response).to redirect_to(admin_products_path)
        expect(product.reload.price).to eq(349.90)
      end
    end

    describe "DELETE /admin/products/:id" do
      it "remove o produto com sucesso" do
        expect {
          delete admin_product_path(product)
        }.to change(Product, :count).by(-1)

        expect(response).to redirect_to(admin_products_path)
      end
    end
  end
end