require 'rails_helper'

RSpec.describe IndexMessageJob, type: :job do
  include ActiveJob::TestHelper

  describe '#perform' do
    let(:app) { create(:application) }
    let(:chat) { create(:chat, application: app) }
    let(:message) { create(:message, chat: chat, number: 3, body: 'Indexed') }

    it 'indexes the message with the correct payload' do
      freeze_time do
        expect(MessageSearch).to receive(:index!).with(
          application_token: app.token,
          chat_number: chat.number,
          number: message.number,
          body: message.body,
          created_at: message.created_at
        )

        described_class.perform_now(message.id)
      end
    end

    it 'discards silently when message is missing' do
      expect {
        described_class.perform_now(0)
      }.not_to raise_error
    end
  end
end
