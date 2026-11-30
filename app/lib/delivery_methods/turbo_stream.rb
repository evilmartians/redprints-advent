module DeliveryMethods
  class TurboStream < Noticed::DeliveryMethod
    required_options :stream, :partial

    def deliver
      I18n.with_locale(evaluate_option(:locale) || I18n.default_locale) do
        Turbo::StreamsChannel.broadcast_render_to(*Array(evaluate_option(:stream)), partial: evaluate_option(:partial), locals: evaluate_option(:locals) || {})
      end
    end
  end
end
