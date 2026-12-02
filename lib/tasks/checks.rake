namespace :checks do
  desc "Send a test email to the given address"
  task :send_email, [:email] => [:environment] do |_t, args|
    email = args.fetch(:email)
    body = "Testing the email configuration on #{Date.current} [#{Rails.env}]"

    $stdout.puts "### Sending a test email to #{email}:\n\n#{body}"

    ApplicationMailer.check(email, body).deliver_now
  end

  desc "Send a test broadcast to the AnyCable server (AnyCable.config.http_broadcast_url) and print the response"
  task cable: :environment do
    adapter = AnyCable.broadcast_adapter
    abort "### The broadcast adapter is #{adapter.class.name}, not HTTP: nothing to check" unless adapter.respond_to?(:headers)

    uri = URI.parse(adapter.url)
    request = Net::HTTP::Post.new(uri, {"Content-Type" => "application/json"}.merge(adapter.headers))
    request.body = {stream: "checks", data: {message: "Testing the AnyCable configuration on #{Time.current} [#{Rails.env}]"}.to_json}.to_json

    $stdout.puts "### Broadcast URL: #{adapter.url} (#{adapter.authorization || "no authorization"})"

    response = Net::HTTP.start(uri.host, uri.port, use_ssl: uri.scheme == "https") { it.request(request) }

    $stdout.puts "### Response: #{response.code} #{response.message}#{" (OK)" if response.is_a?(Net::HTTPCreated)}"
  rescue SystemCallError, SocketError, Timeout::Error => e
    abort "### Broadcast failed: #{e.class}: #{e.message}"
  end

  desc "Write, read, and delete a test file in the S3 bucket (S3Config, the `s3` service in config/storage.yml)"
  task s3: :environment do
    abort "### S3 is not configured: set AWS_BUCKET, AWS_ACCESS_KEY_ID, AWS_SECRET_ACCESS_KEY" unless S3Config.configured?

    service = ActiveStorage::Blob.services.fetch(:s3)
    key = "checks/#{SecureRandom.uuid}.txt"
    body = "Testing the S3 configuration on #{Time.current} [#{Rails.env}]"

    $stdout.puts "### Bucket #{S3Config.bucket} (#{S3Config.endpoint_url || "AWS"}), key #{key}"
    $stdout.puts "### Active Storage service: #{Rails.configuration.active_storage.service}"

    service.upload(key, StringIO.new(body))
    $stdout.puts "### Upload: OK"

    downloaded = service.download(key)
    $stdout.puts "### Download: #{(downloaded == body) ? "OK" : "the content does not match"}"

    service.delete(key)
    $stdout.puts "### Delete: #{service.exist?(key) ? "the file is still there" : "OK"}"
  end

  desc "Print an imgproxy URL for the cover of the last question, resized to fill [width,height]"
  task :imgproxy, [:width, :height] => [:environment] do |_t, args|
    abort "### imgproxy is not configured: set IMGPROXY_ENDPOINT (or `endpoint` in config/imgproxy.yml)" if Imgproxy.config.endpoint.blank?

    question = Question.joins(:cover_attachment).order(:publish_date).last
    abort "### No question has a cover" unless question

    routes = Rails.application.routes
    routes.default_url_options = Rails.application.config.action_controller.default_url_options.to_h if routes.default_url_options.blank?

    size = [Integer(args.fetch(:width)), Integer(args.fetch(:height))]
    url = Imgproxy.url_for(question.cover.blob, ImgproxyRails::Transformer.call(resize_to_fill: size))

    $stdout.puts "### Active Storage route: #{ActiveStorage.resolve_model_to_route}"
    $stdout.puts "### Endpoint #{Imgproxy.config.endpoint}, question #{question.id} (#{question.publish_date}), #{size.join("x")}:\n\n#{url}"
  end

  namespace :llm do
    desc "Check the cover model (LLMConfig.cover_*) with a short text request, no image generation"
    task :cover, [:prompt] => [:environment] do |_t, args|
      message = RubyLLM.chat(model: LLMConfig.cover_model).with_max_output_tokens(10).ask(
        args.fetch(:prompt) + "\n" \
       "Respond with a single word (10 chars max)"
      )

      $stdout.puts "### #{message.model}: #{message.content}"
    end

    desc "Ask the translation model (LLMConfig.translation_*)"
    task :translate, [:prompt, :locale] => [:environment] do |_t, args|
      message = TranslatorAgent.new(fields: [{name: "test", value: args.fetch(:prompt)}], target_locales: args.fetch(:locale)).translate

      $stdout.puts "### #{message.model}:\n\n#{message.content}"
    end
  end
end
