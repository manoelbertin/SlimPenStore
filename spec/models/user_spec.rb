# spec/models/user_spec.rb
require 'rails_helper'

RSpec.describe User, type: :model do
  subject(:user) { build(:user) }

  describe "Factory" do
    it "possui uma factory válida por padrão" do
      expect(user).to be_valid
    end

    it "gera um admin válido com o trait :admin" do
      admin = build(:user, :admin)
      expect(admin).to be_valid
      expect(admin.role).to eq("admin")
    end
  end

  describe "Associações" do
    it { is_expected.to have_many(:addresses).dependent(:destroy) }
  end

  describe "Validações" do
    context "para o campo name" do
      it { is_expected.to validate_presence_of(:name) }
      it { is_expected.to validate_length_of(:name).is_at_least(2).is_at_most(120) }
    end

    context "para o campo email (Devise)" do
      it { is_expected.to validate_presence_of(:email) }
      it { is_expected.to validate_uniqueness_of(:email).case_insensitive }
    end

    context "para o campo password (Devise)" do
      it { is_expected.to validate_presence_of(:password) }
      it { is_expected.to validate_length_of(:password).is_at_least(6) }
    end

    context "para o campo phone" do
      it { is_expected.to validate_length_of(:phone).is_at_most(20) }
      it { is_expected.to allow_value("", nil).for(:phone) }
    end
  end

  describe "Enums" do
    it do
      expect(user).to define_enum_for(:role)
        .with_values(user: "user", admin: "admin")
        .backed_by_column_of_type(:enum)
    end

    it "define 'user' como papel padrão" do
      new_user = described_class.new
      expect(new_user.role).to eq("user")
    end
  end

  describe "Métodos de Instância" do
    describe "#admin?" do
      it "retorna true quando o usuário possui role de admin" do
        admin_user = build(:user, :admin)
        expect(admin_user.admin?).to be true
      end

      it "retorna false quando o usuário é um cliente comum" do
        regular_user = build(:user, role: :user)
        expect(regular_user.admin?).to be false
      end
    end
  end
end
