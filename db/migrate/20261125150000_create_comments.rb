class CreateComments < ActiveRecord::Migration[8.2]
  def change
    create_table :comments do |t|
      t.references :reply, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.string :original_locale
      t.json :translations, default: [], null: false
      t.timestamps
    end
  end
end
