# spec/requests/account/addresses_spec.rb
require 'rails_helper'

RSpec.describe "Account::Addresses", type: :request do
  include Devise::Test::IntegrationHelpers

  let!(:user) { create(:user) }
  let!(:other_user) { create(:user) }
  let!(:address) { create(:address, user: user, label: "Casa Icaraí", default_address: true) }

  context "quando o visitante não está autenticado" do
    it "redireciona para login ao tentar acessar endereços" do
      get account_addresses_path
      expect(response).to redirect_to(new_user_session_path)
    end
  end

  context "quando autenticado como cliente" do
    before { sign_in user }

    describe "GET /account/addresses" do
      it "retorna 200 OK e lista apenas os endereços do usuário atual" do
        other_address = create(:address, user: other_user, label: "Endereço Alheio")

        get account_addresses_path

        expect(response).to have_http_status(:ok)
        expect(response.body).to include("Casa Icaraí")
        expect(response.body).not_to include("Endereço Alheio")
      end
    end

    describe "POST /account/addresses" do
      it "cria um novo endereço com dados válidos" do
        expect {
          post account_addresses_path, params: {
            address: {
              label: "Trabalho",
              recipient_name: user.name,
              zipcode: "24230-061",
              street: "Rua Coronel Moreira César",
              number: "160",
              neighborhood: "Icaraí",
              city: "Niterói",
              state: "RJ",
              default_address: false
            }
          }
        }.to change(user.addresses, :count).by(1)

        expect(response).to redirect_to(account_addresses_path)
      end
    end

    describe "PATCH /account/addresses/:id/set_default" do
      it "marca o endereço selecionado como padrão de entrega" do
        second_address = create(:address, user: user, default_address: false)

        patch set_default_account_address_path(second_address)

        expect(response).to redirect_to(account_addresses_path)
        expect(second_address.reload.default_address).to be true
        expect(address.reload.default_address).to be false
      end
    end

    describe "DELETE /account/addresses/:id" do
      it "remove o endereço com sucesso" do
        expect {
          delete account_address_path(address)
        }.to change(user.addresses, :count).by(-1)

        expect(response).to redirect_to(account_addresses_path)
      end

      it "não permite remover endereço pertencente a outro usuário" do
        other_address = create(:address, user: other_user)

        delete account_address_path(other_address)

        expect(response).to redirect_to(account_addresses_path)
        expect(other_address.reload.persisted?).to be true
      end
    end
  end
end
