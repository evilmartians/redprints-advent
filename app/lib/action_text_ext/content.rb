module ActionTextExt
  module Content
    def to_text_excerpt(length:)
      excerpt = fragment.replace(ActionText::Attachment.tag_name) do |node|
        Nokogiri::XML::Text.new(Nokogiri::HTML5.fragment(node["content"].to_s).text, node.document)
      end

      excerpt.to_plain_text.squish.truncate(length)
    end
  end
end
