# frozen_string_literal: true

# Default stubs for MessageSearch to avoid real Elasticsearch calls in specs
RSpec.configure do |config|
  config.before(:each) do
    allow(MessageSearch).to receive(:ensure_index!).and_return(true)
    allow(MessageSearch).to receive(:index!).and_return(true)
  end
end
