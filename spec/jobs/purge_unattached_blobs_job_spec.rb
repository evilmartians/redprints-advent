require "rails_helper"

describe PurgeUnattachedBlobsJob do
  let(:image) { Rails.root.join("spec/fixtures/images/pixel.jpeg") }

  it "purges unattached blobs older than two days" do
    old_blob = ActiveStorage::Blob.create_and_upload!(io: image.open, filename: "old.jpeg", record: nil).tap { it.update!(created_at: 3.days.ago) }
    fresh_blob = ActiveStorage::Blob.create_and_upload!(io: image.open, filename: "fresh.jpeg")
    used_blob = ActiveStorage::Blob.create_and_upload!(io: image.open, filename: "used.jpeg").tap { it.update!(created_at: 3.days.ago) }
    create(:user).avatar.attach(used_blob)

    expect do
      described_class.perform_now
    end.to enqueue_job.once

    perform_enqueued_jobs

    expect(ActiveStorage::Blob.where(id: [old_blob, fresh_blob, used_blob])).to contain_exactly(fresh_blob, used_blob)
  end
end
