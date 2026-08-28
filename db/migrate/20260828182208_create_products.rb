# db/migrate/[TIMESTAMP]_create_products.rb
class CreateProducts < ActiveRecord::Migration[7.1]
  def change
    create_table :products do |t|
      t.references :category, null: false, foreign_key: { on_delete: :restrict }
      t.string :name, null: false
      t.string :slug, null: false
      t.string :sku
      t.text :description, null: false
      t.decimal :price, precision: 10, scale: 2, null: false
      t.decimal :promo_price, precision: 10, scale: 2
      t.boolean :on_sale, default: false, null: false
      t.boolean :published, default: false, null: false
      t.integer :stock_quantity, default: 0, null: false

      t.timestamps
    end

    add_index :products, :slug, unique: true
    add_index :products, :sku, unique: true
    add_index :products, :published
  end
end
