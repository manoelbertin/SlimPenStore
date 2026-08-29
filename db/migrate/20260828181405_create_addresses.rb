# db/migrate/20260828181405_create_addresses.rb
class CreateAddresses < ActiveRecord::Migration[8.0]
  def change
    create_table :addresses do |t|
      t.references :user, null: false, foreign_key: true
      t.string :label, default: "Residencial"
      t.string :recipient_name, null: false
      t.string :street, null: false
      t.string :number, null: false
      t.string :neighborhood, null: false
      t.string :address_detail
      t.string :zipcode, null: false
      t.string :city, null: false
      t.string :state, limit: 2, null: false
      t.boolean :default_address, default: false, null: false

      t.timestamps
    end

    add_index :addresses, [:user_id, :default_address]
  end
end
