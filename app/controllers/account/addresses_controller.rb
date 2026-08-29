# app/controllers/account/addresses_controller.rb
module Account
  class AddressesController < ApplicationController
    before_action :authenticate_user!
    before_action :set_address, only: [:edit, :update, :destroy, :set_default]

    # GET /account/addresses
    def index
      @addresses = current_user.addresses.ordered
    end

    # GET /account/addresses/new
    def new
      @address = current_user.addresses.build(
        recipient_name: current_user.name,
        label: "Residencial",
        default_address: current_user.addresses.none?
      )
    end

    # POST /account/addresses
    def create
      @address = current_user.addresses.build(address_params)

      if @address.save
        redirect_to account_addresses_path, notice: "Endereço cadastrado com sucesso."
      else
        render :new, status: :unprocessable_entity
      end
    end

    # GET /account/addresses/:id/edit
    def edit
    end

    # PATCH/PUT /account/addresses/:id
    def update
      if @address.update(address_params)
        redirect_to account_addresses_path, notice: "Endereço atualizado com sucesso."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    # DELETE /account/addresses/:id
    def destroy
      was_default = @address.default_address?
      @address.destroy

      if was_default && current_user.addresses.any?
        current_user.addresses.first.update(default_address: true)
      end

      redirect_to account_addresses_path, notice: "Endereço removido com sucesso."
    end

    # PATCH /account/addresses/:id/set_default
    def set_default
      @address.update(default_address: true)
      redirect_to account_addresses_path, notice: "Endereço padrão atualizado para entrega."
    end

    private

    def set_address
      @address = current_user.addresses.find(params[:id])
    rescue ActiveRecord::RecordNotFound
      redirect_to account_addresses_path, alert: "Endereço não encontrado."
    end

    def address_params
      params.require(:address).permit(
        :label,
        :recipient_name,
        :zipcode,
        :street,
        :number,
        :address_detail,
        :neighborhood,
        :city,
        :state,
        :default_address
      )
    end
  end
end
