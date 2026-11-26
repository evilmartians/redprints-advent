class CreateUserFollows < ActiveRecord::Migration[8.2]
  def change
    create_table :user_follows do |t|
      t.references :follower, null: false, foreign_key: {to_table: :users}, index: false
      t.references :followee, null: false, foreign_key: {to_table: :users}
      t.timestamps
    end

    add_index :user_follows, [:follower_id, :followee_id], unique: true
  end
end
