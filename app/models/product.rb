# app/models/product.rb
class Product < ApplicationRecord
  extend FriendlyId
  friendly_id :name, use: :slugged

  # Associações
  belongs_to :category
  has_many :variants, class_name: "ProductVariant", dependent: :destroy

  # Active Storage (se for anexar imagens dos produtos)
  has_many_attached :images

  # Escopos para consultas no catálogo
  scope :published, -> { where(published: true) }
  scope :on_sale, -> { where(published: true, on_sale: true) }
  scope :in_stock, -> { where("stock_quantity > 0") }

  # Validações de presença e formato
  validates :name, presence: true, length: { minimum: 2, maximum: 150 }
  validates :description, presence: true
  validates :sku, uniqueness: { case_sensitive: false }, allow_blank: true
  validates :stock_quantity, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :price, numericality: { greater_than: 0 }
  validates :promo_price, numericality: { greater_than: 0, less_than: :price }, allow_nil: true

  validate :promo_price_consistency

  # Retorna o preço real cobrado no checkout
  def current_price
    on_sale? && promo_price.present? ? promo_price : price
  end

  # Verifica disponibilidade
  def in_stock?
    stock_quantity.positive?
  end

  def should_generate_new_friendly_id?
    name_changed? || super
  end

  # Métodos delegados e auxiliares para variantes
  def total_stock
    variants.any? ? variants.sum(:stock_quantity) : stock_quantity
  end

  def default_variant
    variants.active.first
  end

  def has_multiple_variants?
    variants.active.count > 1
  end

  private

  def promo_price_consistency
    if on_sale? && promo_price.blank?
      errors.add(:promo_price, "deve ser preenchido quando o produto estiver em promoção")
    end
  end
end
