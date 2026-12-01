class AddEditedAtToRepliesAndComments < ActiveRecord::Migration[8.2]
  def change
    add_column :replies, :edited_at, :datetime
    add_column :comments, :edited_at, :datetime
  end
end
