# app/models/user.rb
class User < ApplicationRecord
  # Módulos Devise padrão
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  # Associações com endereços
  has_many :addresses, dependent: :destroy

  has_many :orders, dependent: :restrict_with_error

  def default_address
    addresses.find_by(default_address: true) || addresses.first
  end

  # Enum mapeado para o tipo PostgreSQL
  enum :role, { user: "user", admin: "admin" }, default: :user

  # Validações de integridade
  validates :name, presence: true, length: { minimum: 2, maximum: 120 }
  validates :phone, length: { maximum: 20 }, allow_blank: true

  # Método utilitário para checagem rápida de privilégios
  def admin?
    role == "admin"
  end
end
