# db/migrate/20260829181500_create_product_variants.rb
class CreateProductVariants < ActiveRecord::Migration[8.0]
  def change
    create_table :product_variants do |t|
      t.references :product, null: false, foreign_key: { on_delete: :cascade }
      t.string :sku, null: false # sua etiqueta própria de código de barras (SKU)
      t.string :option_label, null: false # ex: "0.25mg", "Tamanho GG", "Caixa com 100un"
      t.decimal :price, precision: 10, scale: 2, null: false
      t.decimal :promo_price, precision: 10, scale: 2
      t.boolean :on_sale, default: false, null: false
      t.integer :stock_quantity, default: 0, null: false # quantidade de peças contadas no inventário
      t.integer :weight_in_grams, default: 0, null: false # Peso na balança em gramas para cálculo de frete
      t.boolean :active, default: true, null: false

      t.timestamps
    end

    add_index :product_variants, :sku, unique: true
    add_index :product_variants, [:product_id, :option_label], unique: true
    add_index :product_variants, :active
  end
end
