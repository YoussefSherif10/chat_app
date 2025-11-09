require 'rails_helper'

RSpec.describe MessageCreator::PersistEnqueuer, type: :interactor do
  include ActiveJob::TestHelper

  it 'enqueues PersistMessageJob with application id, chat id, number, and body' do
    app = create(:application)
    chat = create(:chat, application: app)
    ctx = Interactor::Context.new(application: app, chat: chat, number: 5, body: 'Hello')

    expect {
      described_class.call(ctx)
    }.to have_enqueued_job(PersistMessageJob).with(app.id, chat.id, 5, 'Hello')
  end
end
