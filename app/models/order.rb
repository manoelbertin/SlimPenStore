# app/models/order.rb
class Order < ApplicationRecord
  belongs_to :user
  has_many :order_items, dependent: :destroy, inverse_of: :order
  has_many :product_variants, through: :order_items

  enum :status, {
    pending: "pending",
    paid: "paid",
    preparing: "preparing",
    shipped: "shipped",
    delivered: "delivered",
    canceled: "canceled"
  }, default: :pending

  # Callbacks
  before_validation :generate_order_number, on: :create
  before_save :recalculate_totals

  # Validações
  validates :order_number, presence: true, uniqueness: { case_sensitive: false }
  validates :status, presence: true
  validates :items_total, :shipping_fee, :discount_amount, :grand_total,
            presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :shipping_snapshot, presence: true

  # Scopes
  scope :recent, -> { order(created_at: :desc) }
  scope :paid_or_processing, -> { where(status: [:paid, :preparing, :shipped]) }

  # Constrói o snapshot a partir de um objeto Address
  def capture_shipping_address!(address)
    self.shipping_snapshot = {
      recipient_name: address.recipient_name,
      street: address.street,
      number: address.number,
      address_detail: address.address_detail,
      neighborhood: address.neighborhood,
      city: address.city,
      state: address.state,
      zipcode: address.formatted_zipcode,
      label: address.label,
      captured_at: Time.current
    }
  end

  def formatted_shipping_address
    snap = shipping_snapshot.with_indifferent_access
    return "" if snap.blank?

    parts = ["#{snap[:street]}, #{snap[:number]}"]
    parts << snap[:address_detail] if snap[:address_detail].present?
    parts << snap[:neighborhood]
    parts << "#{snap[:city]} - #{snap[:state]}"
    parts << "CEP: #{snap[:zipcode]}"
    parts.join(", ")
  end

  def recalculate_totals
    self.items_total = order_items.sum(&:subtotal)
    self.grand_total = [ (items_total + (shipping_fee || 0.0)) - (discount_amount || 0.0), 0.0 ].max
  end

  private

  def generate_order_number
    return if order_number.present?

    loop do
      year = Time.current.year
      random_code = SecureRandom.hex(3).upcase # 6 caracteres alfanuméricos
      self.order_number = "SP-#{year}-#{random_code}"
      break unless Order.exists?(order_number: order_number)
    end
  end
end