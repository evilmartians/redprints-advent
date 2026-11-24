class CreateQuestionUserVisits < ActiveRecord::Migration[8.2]
  def change
    create_table :question_user_visits do |t|
      t.references :question, null: false, foreign_key: true, index: false
      t.references :user, null: false, foreign_key: true
      t.timestamps
    end

    add_index :question_user_visits, [:question_id, :user_id], unique: true
  end
end
