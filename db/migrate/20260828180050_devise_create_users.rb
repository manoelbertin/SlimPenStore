# db/migrate/[TIMESTAMP]_devise_create_users.rb
class DeviseCreateUsers < ActiveRecord::Migration[7.1]
  def up
    # Cria o tipo ENUM nativo do PostgreSQL para role
    create_enum :role_user, ["user", "admin"]

    create_table :users do |t|
      ## Informações de Perfil SlimPen
      t.string :name,  null: false
      t.string :phone, limit: 20
      t.enum   :role,  enum_type: :role_user, default: "user", null: false

      ## Campos padrão do Devise (Database Authenticatable)
      t.string :email,              null: false, default: ""
      t.string :encrypted_password, null: false, default: ""

      ## Recoverable
      t.string   :reset_password_token
      t.datetime :reset_password_sent_at

      ## Rememberable
      t.datetime :remember_created_at

      ## Trackable (opcional - descomente se for usar)
      # t.integer  :sign_in_count, default: 0, null: false
      # t.datetime :current_sign_in_at
      # t.datetime :last_sign_in_at
      # t.string   :current_sign_in_ip
      # t.string   :last_sign_in_ip

      t.timestamps null: false
    end

    add_index :users, :email,                unique: true
    add_index :users, :reset_password_token, unique: true
  end

  def down
    drop_table :users
    execute <<-SQL
      DROP TYPE IF EXISTS role_user;
    SQL
  end
end
