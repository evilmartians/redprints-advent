class AddNicknameToUsers < ActiveRecord::Migration[8.2]
  def change
    add_column :users, :nickname, :string, null: false
    add_index :users, :nickname, unique: true
  end
end
