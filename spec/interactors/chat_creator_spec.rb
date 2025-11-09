require 'rails_helper'

RSpec.describe ChatCreator, type: :interactor do
  include ActiveJob::TestHelper

  it 'sequences number and enqueues PersistChatJob' do
    app = create(:application)

    expect(REDIS).to receive(:incr)
      .with("seq:app:#{app.token}:chats")
      .and_return(11)

    expect {
      result = described_class.call(application: app)
      expect(result).to be_a_success
      expect(result.number).to eq(11)
    }.to have_enqueued_job(PersistChatJob).with(app.id, 11)
  end
end
