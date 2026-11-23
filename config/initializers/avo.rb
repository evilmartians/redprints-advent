# Admin panel. See https://docs.avohq.io/4.0/
Avo.configure do |config|
  ## == Routing ==
  config.root_path = "/admin"
  config.home_path = "/admin/resources/questions"

  ## == Authentication ==
  config.current_user_method = :current_user

  config.authenticate_with do
    raise ActionController::RoutingError.new("Not Found") unless current_user&.admin?
  end

  ## == Authorization ==
  config.authorization_client = nil
  config.explicit_authorization = true

  ## == Customization ==
  config.click_row_to_view_record = true
  config.app_name = -> { I18n.t("app.name") }

  ## == Appearance ==
  # The accent is the festive color of the app theme.
  # Keep it in sync with `--theme-festive-*` in app/assets/stylesheets/theme.css
  config.appearance = {
    accent: :brand,
    accent_colors: {
      color: "oklch(42% 0.08 195)",
      content: "oklch(50% 0.08 195)",
      foreground: "oklch(99% 0 0)"
    },
    chart_colors: ["#0B8AE2", "#34C683", "#2AB1EE", "#34C6A8"],
    logo: "/icon.png",
    logomark: "/icon.png",
    favicon: "/icon.png"
  }
end

Rails.configuration.to_prepare do
  Avo::ApplicationController.include Authenticated
end
