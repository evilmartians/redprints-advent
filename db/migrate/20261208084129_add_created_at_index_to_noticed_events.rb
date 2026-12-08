class AddCreatedAtIndexToNoticedEvents < ActiveRecord::Migration[8.2]
  def change
    add_index :noticed_events, :created_at
  end
end
