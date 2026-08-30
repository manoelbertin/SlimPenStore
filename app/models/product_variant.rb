# app/models/product_variant.rb
class ProductVariant < ApplicationRecord
  belongs_to :product

  # Callbacks de normalização
  before_validation :normalize_attributes

  # Validações de Presença e Formato
  validates :sku, presence: true, uniqueness: { case_sensitive: false }, length: { minimum: 3, maximum: 50 }
  validates :option_label, presence: true, length: { minimum: 1, maximum: 100 }
  validates :option_label, uniqueness: { scope: :product_id, message: "já está cadastrado para este produto" }

  # Validações Numéricas e Estoque
  validates :stock_quantity, presence: true, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :weight_in_grams, presence: true, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :price, presence: true, numericality: { greater_than: 0 }
  validates :promo_price, numericality: { greater_than: 0 }, allow_nil: true

  # Regras de Negócio de Promoção
  validate :promo_price_must_be_lower_than_price
  validate :promo_price_presence_when_on_sale

  # Scopes
  scope :active, -> { where(active: true) }
  scope :in_stock, -> { where("stock_quantity > 0") }
  scope :on_sale, -> { where(on_sale: true) }

  # Métodos de Negócio
  def current_price
    on_sale? && promo_price.present? ? promo_price : price
  end

  def in_stock?
    stock_quantity.to_i.positive?
  end

  def discount_percentage
    return 0 unless on_sale? && promo_price.present? && price.positive?

    (((price - promo_price) / price) * 100).round
  end

  def full_name
    "#{product.name} - #{option_label}"
  end

  private

  def normalize_attributes
    self.sku = sku.to_s.strip.upcase if sku.present?
    self.option_label = option_label.to_s.strip if option_label.present?
  end

  def promo_price_must_be_lower_than_price
    return unless promo_price.present? && price.present?

    if promo_price >= price
      errors.add(:promo_price, "deve ser estritamente menor que o preço regular")
    end
  end

  def promo_price_presence_when_on_sale
    if on_sale? && promo_price.blank?
      errors.add(:promo_price, "deve ser preenchido quando o item estiver marcado em promoção")
    end
  end
end
