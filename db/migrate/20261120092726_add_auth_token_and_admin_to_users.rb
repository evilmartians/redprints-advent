class AddAuthTokenAndAdminToUsers < ActiveRecord::Migration[8.2]
  def change
    add_column :users, :auth_token, :string
    add_column :users, :admin, :boolean, null: false, default: false

    add_index :users, :auth_token, unique: true, where: "auth_token IS NOT NULL"
  end
end
