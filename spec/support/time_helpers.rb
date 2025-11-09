# frozen_string_literal: true

# Include ActiveSupport time helpers in specs
RSpec.configure do |config|
  config.include ActiveSupport::Testing::TimeHelpers
end
