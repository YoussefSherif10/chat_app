require 'rails_helper'

RSpec.describe MessageCreator::Sequencer, type: :interactor do
  it 'assigns next message number using Redis incr' do
    app = create(:application)
    chat = create(:chat, application: app, number: 3)

    expect(REDIS).to receive(:incr).with("seq:app:#{app.token}:chat:#{chat.number}:messages").and_return(42)

    result = described_class.call(application: app, chat: chat)

    expect(result).to be_a_success
    expect(result.number).to eq(42)
  end
end
