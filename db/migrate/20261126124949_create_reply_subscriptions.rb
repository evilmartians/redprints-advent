class CreateReplySubscriptions < ActiveRecord::Migration[8.2]
  def change
    create_table :reply_subscriptions do |t|
      t.references :reply, null: false, foreign_key: true, index: false
      t.references :user, null: false, foreign_key: true
      t.boolean :active, null: false, default: true
      t.timestamps
    end

    add_index :reply_subscriptions, [:reply_id, :user_id], unique: true
  end
end
