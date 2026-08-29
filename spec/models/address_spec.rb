# spec/models/address_spec.rb
require 'rails_helper'

RSpec.describe Address, type: :model do
  let(:user) { create(:user) }

  describe "Factory" do
    it "possui uma factory padrão válida" do
      address = build(:address, user: user)
      expect(address).to be_valid
    end
  end

  describe "Associações" do
    it { is_expected.to belong_to(:user) }
  end

  describe "Validações de Presença e Formato" do
    subject { build(:address, user: user) }

    it { is_expected.to validate_presence_of(:recipient_name) }
    it { is_expected.to validate_length_of(:recipient_name).is_at_least(2).is_at_most(120) }

    it { is_expected.to validate_presence_of(:street) }
    it { is_expected.to validate_presence_of(:number) }
    it { is_expected.to validate_presence_of(:neighborhood) }
    it { is_expected.to validate_presence_of(:city) }
    it { is_expected.to validate_presence_of(:zipcode) }
    it { is_expected.to validate_presence_of(:state) }

    context "validação do CEP brasileiro" do
      it "aceita CEP com máscara (ex: 24230-006)" do
        address = build(:address, user: user, zipcode: "24230-006")
        expect(address).to be_valid
      end

      it "aceita CEP apenas com números (ex: 24230006) e formata com hífen" do
        address = create(:address, user: user, zipcode: "24230006")
        expect(address).to be_valid
        expect(address.zipcode).to eq("24230-006")
      end

      it "rejeita CEP com letras ou tamanho inválido" do
        expect(build(:address, user: user, zipcode: "24230-00A")).to be_invalid
        expect(build(:address, user: user, zipcode: "1234")).to be_invalid
        expect(build(:address, user: user, zipcode: "123456789")).to be_invalid
      end
    end

    context "validação da UF (Estado)" do
      it "aceita estados brasileiros válidos" do
        %w[RJ SP MG RS BA PR SC].each do |uf|
          address = build(:address, user: user, state: uf)
          expect(address).to be_valid
        end
      end

      it "normaliza a UF para maiúsculo automaticamente" do
        address = create(:address, user: user, state: "rj")
        expect(address.state).to eq("RJ")
      end

      it "rejeita siglas de estados inexistentes" do
        address = build(:address, user: user, state: "XX")
        expect(address).to be_invalid
        expect(address.errors[:state]).to include("XX não é uma UF válida do Brasil")
      end
    end
  end

  describe "Regras de Endereço Padrão (default_address)" do
    it "define automaticamente como padrão o primeiro endereço cadastrado do usuário" do
      first_address = create(:address, user: user, default_address: false)
      expect(first_address.reload.default_address).to be true
    end

    it "permite cadastrar outros endereços como não padrão" do
      first_address = create(:address, user: user)
      second_address = create(:address, user: user, default_address: false)

      expect(first_address.reload.default_address).to be true
      expect(second_address.reload.default_address).to be false
    end

    it "desmarca os outros endereços quando um novo endereço é marcado como padrão" do
      first_address = create(:address, user: user, default_address: true)
      second_address = create(:address, user: user, default_address: true)

      expect(first_address.reload.default_address).to be false
      expect(second_address.reload.default_address).to be true
    end

    it "não afeta os endereços padrão de outros usuários" do
      other_user = create(:user)
      user_address = create(:address, user: user, default_address: true)
      other_user_address = create(:address, user: other_user, default_address: true)

      expect(user_address.reload.default_address).to be true
      expect(other_user_address.reload.default_address).to be true
    end
  end

  describe "Métodos de Instância" do
    let(:address) do
      create(:address,
        user: user,
        street: "Avenida Jornalista Alberto Francisco Torres",
        number: "340",
        address_detail: "Apto 802",
        neighborhood: "Icaraí",
        city: "Niterói",
        state: "RJ",
        zipcode: "24230006"
      )
    end

    describe "#formatted_zipcode" do
      it "retorna o CEP no padrão 00000-000" do
        expect(address.formatted_zipcode).to eq("24230-006")
      end
    end

    describe "#full_address" do
      it "monta a string completa de entrega com todos os campos preenchidos" do
        expected = "Avenida Jornalista Alberto Francisco Torres, 340, Apto 802, Icaraí, Niterói - RJ, CEP: 24230-006"
        expect(address.full_address).to eq(expected)
      end

      it "monta corretamente mesmo sem complemento" do
        address.address_detail = nil
        expected = "Avenida Jornalista Alberto Francisco Torres, 340, Icaraí, Niterói - RJ, CEP: 24230-006"
        expect(address.full_address).to eq(expected)
      end
    end
  end
end
