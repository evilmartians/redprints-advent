class AddUISettingsToUsers < ActiveRecord::Migration[8.2]
  def change
    add_column :users, :ui_settings, :json, default: {}, null: false
  end
end
