# frozen_string_literal: true

# RSpec configuration for FactoryBot
RSpec.configure do |config|
  # Allow using factory methods without the FactoryBot prefix, e.g., `create(:user)`
  config.include FactoryBot::Syntax::Methods
end
