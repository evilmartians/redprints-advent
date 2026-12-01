require "rails_helper"

describe Editable do
  with_model :EditableNote do
    table do |t|
      t.string :title
      t.datetime :edited_at
      t.timestamps null: false
    end

    model do
      include Editable

      has_rich_text :body
    end
  end

  let!(:record) { EditableNote.create!(title: "Note", body: "<p>Draft</p>").reload }

  describe "#edited_at" do
    it "is empty for a new record" do
      expect(record.edited_at).to be_nil
    end

    it "is set when the body changes" do
      travel_to Time.zone.local(2026, 12, 5, 10) do
        record.update!(body: "<p>Final</p>")
      end

      expect(record.reload.edited_at).to eq(Time.zone.local(2026, 12, 5, 10))
    end

    it "is not set when other attributes change" do
      record.update!(title: "Renamed")

      expect(record.reload.edited_at).to be_nil
    end
  end
end
