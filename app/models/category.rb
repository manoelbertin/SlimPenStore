# app/models/category.rb
class Category < ApplicationRecord
  extend FriendlyId
  friendly_id :name, use: :slugged

  # Relação com Products com proteção contra deleção acidental
  has_many :products, dependent: :restrict_with_error

  # Escopo padrão por ordem de exibição/posição e nome
  default_scope { order(position: :asc, name: :asc) }

  # Validações
  validates :name, presence: true,
                   uniqueness: { case_sensitive: false },
                   length: { minimum: 2, maximum: 80 }
  validates :position, numericality: { only_integer: true, greater_than_or_equal_to: 0 }

  # Regenera o slug quando o nome mudar
  def should_generate_new_friendly_id?
    name_changed? || super
  end
end
