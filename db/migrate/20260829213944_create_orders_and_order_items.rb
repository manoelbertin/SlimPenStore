# db/migrate/20260829190000_create_orders_and_order_items.rb
class CreateOrdersAndOrderItems < ActiveRecord::Migration[8.0]
  def change
    create_enum :order_status, %w[pending paid preparing shipped delivered canceled]

    create_table :orders do |t|
      t.references :user, null: false, foreign_key: true
      t.string :order_number, null: false
      t.enum :status, enum_type: :order_status, default: "pending", null: false
      t.decimal :items_total, precision: 10, scale: 2, default: 0.0, null: false
      t.decimal :shipping_fee, precision: 10, scale: 2, default: 0.0, null: false
      t.decimal :discount_amount, precision: 10, scale: 2, default: 0.0, null: false
      t.decimal :grand_total, precision: 10, scale: 2, default: 0.0, null: false
      t.jsonb :shipping_snapshot, default: {}, null: false
      t.string :payment_method # "pix", "credit_card"
      t.text :notes

      t.timestamps
    end

    add_index :orders, :order_number, unique: true
    add_index :orders, :status
    add_index :orders, :shipping_snapshot, using: :gin

    create_table :order_items do |t|
      t.references :order, null: false, foreign_key: { on_delete: :cascade }
      t.references :product_variant, null: false, foreign_key: { on_delete: :restrict }
      t.string :product_name, null: false
      t.string :variant_name, null: false
      t.string :sku, null: false
      t.decimal :unit_price, precision: 10, scale: 2, null: false
      t.integer :quantity, default: 1, null: false
      t.decimal :subtotal, precision: 10, scale: 2, null: false

      t.timestamps
    end

    add_index :order_items, [:order_id, :product_variant_id]
  end
end
