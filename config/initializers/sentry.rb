if ENV["SENTRY_DSN"] && defined?(Sentry)
  Sentry.init do |config|
    config.dsn = ENV["SENTRY_DSN"]
    config.breadcrumbs_logger = [:active_support_logger, :http_logger]

    config.data_collection.user_info = true
    config.data_collection.http_bodies = [:incoming_request, :outgoing_request]

    trace_rate = Float(ENV["SENTRY_TRACE_RATE"] || 0.5)

    config.traces_sampler = lambda do |sampling_context|
      next 0.0 if sampling_context.dig(:env, "PATH_INFO") == "/up"
      next sampling_context[:parent_sampled] unless sampling_context[:parent_sampled].nil?

      trace_rate
    end

    config.profiles_sample_rate = Float(ENV["SENTRY_PROFILE_RATE"] || 0.5)

    require "vernier"
    config.profiler_class = Sentry::Vernier::Profiler

    # Rails integration is disabled by default: https://github.com/rails/rails/pull/43625
    config.rails.register_error_subscriber = true
  end

  # SQL spans on Rails 8.2: https://github.com/getsentry/sentry-ruby/pull/3241
  ActiveSupport::Notifications::Instrumenter.prepend(Module.new do
    def build_handle(name, payload)
      if payload.is_a?(Hash) && Sentry::Rails::Tracing.subscribed_tracing_events.include?(name)
        payload[Sentry::Rails::Tracing::START_TIMESTAMP_NAME] = Time.now.utc.to_f
      end

      super
    end
  end)

  # Agent tracing: RubyLLM events as Sentry gen_ai spans (https://docs.sentry.io/product/agents/).
  # The attributes come from RubyLLM's OpenTelemetry mapping (GenAI semantic conventions).
  RubyLLM::Support::Instrumentation.subscribe(Module.new do
    module_function

    def instrument(name, payload)
      operation = RubyLLM::OpenTelemetry::Attributes::OPERATIONS[name]
      return yield unless operation

      attributes = RubyLLM::OpenTelemetry::Attributes
      content = RubyLLM::OpenTelemetry::Content

      Sentry.with_child_span(op: "gen_ai.#{operation}", description: attributes.span_name(operation, payload), origin: "auto.ai.ruby_llm") do |span|
        safely(span) do
          span.set_data("gen_ai.conversation.id", (payload[:chat_id] || payload[:workflow_id]).to_s) if payload[:chat_id] || payload[:workflow_id]
          attributes.request(operation, payload, event: name).merge(content.request(operation, payload)).each { span.set_data(_1, _2) }
        end

        yield
      ensure
        safely(span) do
          attributes.response(payload).merge(content.response(operation, payload)).each { span.set_data(_1, _2) }
        end
      end
    end

    def safely(span)
      yield if span
    rescue => e
      Rails.logger.warn("Sentry agent tracing failed (#{e.class}: #{e.message})")
    end
  end)
end
