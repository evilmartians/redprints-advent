module Core
  class TokensPreview < ApplicationViewComponentPreview
    def colors = render_with(tokens: tokens("color"))

    def typography = render_with(fonts: tokens("font"), sizes: tokens("text").grep_v(/leading/))

    def spacing = render_with(tokens: tokens("space").grep(/\d/))

    def sizes = render_with(tokens: tokens("icon") + tokens("control") + tokens("badge") + tokens("indicator") + tokens("avatar"))

    def radius = render_with(tokens: tokens("radius"))

    private

    def tokens(group)
      Rails.root.join("app/assets/stylesheets/tokens.css").read.scan(/^\s+(--#{group}-[\w-]+):/).flatten.uniq
    end
  end
end
