require 'rails_helper'

RSpec.describe ChatCreator::PersistEnqueuer, type: :interactor do
  include ActiveJob::TestHelper

  it 'enqueues PersistChatJob with application id and number' do
    app = create(:application)
    ctx = Interactor::Context.new(application: app, number: 12)

    expect {
      described_class.call(ctx)
    }.to have_enqueued_job(PersistChatJob).with(app.id, 12)
  end
end
