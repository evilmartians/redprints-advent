class CreateReplies < ActiveRecord::Migration[8.2]
  def change
    create_table :replies do |t|
      t.references :question, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true

      # Localizable
      t.string :original_locale
      t.json :translations, default: [], null: false

      t.timestamps
    end

    add_index :replies, [:question_id, :user_id], unique: true
  end
end
