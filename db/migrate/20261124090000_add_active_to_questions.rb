class AddActiveToQuestions < ActiveRecord::Migration[8.2]
  def change
    add_column :questions, :active, :boolean, default: false, null: false
  end
end
