namespace :checks do
  desc "Send a test email to the given address"
  task :send_email, [:email] => [:environment] do |_t, args|
    email = args.fetch(:email)
    body = "Testing the email configuration on #{Date.current} [#{Rails.env}]"

    $stdout.puts "### Sending a test email to #{email}:\n\n#{body}"

    ApplicationMailer.check(email, body).deliver_now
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
