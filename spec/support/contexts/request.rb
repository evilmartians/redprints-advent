# Default configuration for request specs:
#   - an authenticated user (unless noauth: true specified)
#   - default subject (request; response)
RSpec.shared_context "shared:request" do
  let_it_be(:user) { create(:user) }

  let(:request) { raise NotImplementedError, "Please, define `let(:request) { ... }` in your spec" }

  before do
    sign_in(user) unless RSpec.current_example.metadata[:noauth]
  end

  subject do
    request
    response
  end
end

RSpec.configure do |config|
  config.include_context "shared:request", type: :request
end
