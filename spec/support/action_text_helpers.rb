module ActionTextHelpers
  def embed_fixture(path)
    blob = ActiveStorage::Blob.create_and_upload!(io: Rails.root.join("spec/fixtures", path).open, filename: File.basename(path))
    ActionText::Attachment.from_attachable(blob).to_html
  end
end

RSpec.configure do |config|
  config.include ActionTextHelpers
end
