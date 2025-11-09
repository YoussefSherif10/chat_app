require 'rails_helper'

RSpec.describe MessageCreator, type: :interactor do
  include ActiveJob::TestHelper

  it 'sequences number and enqueues PersistMessageJob' do
    app = create(:application)
    chat = create(:chat, application: app)

    expect(REDIS).to receive(:incr)
      .with("seq:app:#{app.token}:chat:#{chat.number}:messages")
      .and_return(101)

    expect {
      result = described_class.call(application: app, chat: chat, body: 'Hello')
      expect(result).to be_a_success
      expect(result.number).to eq(101)
    }.to have_enqueued_job(PersistMessageJob).with(app.id, chat.id, 101, 'Hello')
  end
end
