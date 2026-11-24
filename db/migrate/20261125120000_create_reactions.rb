class CreateReactions < ActiveRecord::Migration[8.2]
  def change
    create_table :reactions do |t|
      t.references :user, null: false, foreign_key: true
      t.references :reactable, polymorphic: true, null: false, index: false
      t.string :kind, null: false
      t.timestamps
    end

    add_index :reactions, [:reactable_type, :reactable_id, :user_id, :kind], unique: true
  end
end
