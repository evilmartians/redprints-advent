class AddCommentsCountToReplies < ActiveRecord::Migration[8.2]
  def change
    add_column :replies, :comments_count, :integer, default: 0, null: false
  end
end
