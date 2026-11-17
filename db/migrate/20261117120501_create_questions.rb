class CreateQuestions < ActiveRecord::Migration[8.2]
  def change
    create_table :questions do |t|
      t.string :title, null: false
      t.text :body, null: false
      t.date :publish_date, index: {unique: true, order: :asc}

      t.integer :replies_count, default: 0, null: false

      # Localizable
      t.string :original_locale
      t.json :translations, default: [], null: false

      t.timestamps
    end
  end
end
