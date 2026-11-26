class AddNotificationBitsToUsers < ActiveRecord::Migration[8.2]
  def change
    add_column :users, :notification_bits, :integer, default: 0, null: false
  end
end
