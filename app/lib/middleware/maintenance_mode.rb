class MaintenanceMode
  READ_METHODS = %w[GET HEAD OPTIONS QUERY].freeze

  def initialize(app)
    @app = app
  end

  def call(env)
    return @app.call(env) unless Rails.env.maintenance?

    request = ActionDispatch::Request.new(env)
    return reject(request) unless READ_METHODS.include?(request.request_method) || sign_in?(request)

    begin
      ActiveRecord::Base.while_preventing_writes { @app.call(env) }
    rescue ActiveRecord::ReadOnlyError, SolidQueue::Job::EnqueueError => error
      Rails.error.report(error, handled: true, severity: :warning)
      reject(request)
    end
  end

  private

  def sign_in?(request)
    request.path.match?(%r{\A/auth/(#{OmniAuth.providers.map { Regexp.escape(it) }.join("|")})(/callback)?\z})
  end

  def reject(request)
    return unavailable unless request.accepts.any?(&:html?)

    locale = HttpAcceptLanguage::Parser.new(request.headers["Accept-Language"]).compatible_language_from(I18n.available_locales) || I18n.default_locale
    request.flash[:alert] = I18n.t("maintenance.unavailable", locale:)
    request.commit_flash

    back = request.referer if request.referer&.start_with?("#{request.base_url}/")
    [303, {"location" => back || "/"}, []]
  end

  def unavailable
    [503, {"content-type" => "text/html; charset=utf-8", "retry-after" => "600"}, [Rails.public_path.join("maintenance.html").read]]
  end
end
