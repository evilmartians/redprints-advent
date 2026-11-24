class AddLastReplyAtToQuestions < ActiveRecord::Migration[8.2]
  def change
    add_column :questions, :last_reply_at, :datetime
  end
end
