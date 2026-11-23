class RemoveBodyFromQuestions < ActiveRecord::Migration[8.2]
  def change
    remove_column :questions, :body, :text, null: false
  end
end
