# app/models/order_item.rb
class OrderItem < ApplicationRecord
  belongs_to :order, inverse_of: :order_items
  belongs_to :product_variant

  # Callbacks
  before_validation :populate_variant_snapshot, on: :create
  before_validation :calculate_subtotal

  # Validações
  validates :product_name, :variant_name, :sku, presence: true
  validates :quantity, presence: true, numericality: { only_integer: true, greater_than: 0 }
  validates :unit_price, presence: true, numericality: { greater_than: 0 }
  validates :subtotal, presence: true, numericality: { greater_than: 0 }

  private

  def populate_variant_snapshot
    return unless product_variant

    self.product_name ||= product_variant.product.name
    self.variant_name ||= product_variant.option_label
    self.sku          ||= product_variant.sku
    self.unit_price   ||= product_variant.current_price
  end

  def calculate_subtotal
    if unit_price.present? && quantity.present?
      self.subtotal = unit_price * quantity
    end
  end
end
