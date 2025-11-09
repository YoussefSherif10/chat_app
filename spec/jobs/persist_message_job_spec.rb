require 'rails_helper'

RSpec.describe PersistMessageJob, type: :job do
  include ActiveJob::TestHelper

  describe '#perform' do
    let(:app) { create(:application) }
    let(:chat) { create(:chat, application: app, messages_count: 0) }

    it 'creates a new message, increments messages_count, and indexes it' do
      freeze_time do
        expect(MessageSearch).to receive(:index!).with(hash_including(
          application_token: app.token,
          chat_number: chat.number,
          number: 1,
          body: 'Hello',
          created_at: kind_of(ActiveSupport::TimeWithZone)
        ))

        expect {
          described_class.perform_now(app.id, chat.id, 1, 'Hello')
        }.to change { chat.reload.messages_count }.by(1)

        msg = chat.messages.find_by(number: 1)
        expect(msg).to be_present
        expect(msg.body).to eq('Hello')
      end
    end

    it 'is idempotent: does not duplicate or re-index existing message' do
      create(:message, chat: chat, number: 1, body: 'Existing')
      chat.update_column(:messages_count, 1)

      expect(MessageSearch).not_to receive(:index!)

      expect {
        described_class.perform_now(app.id, chat.id, 1, 'Existing')
      }.not_to change { chat.reload.messages_count }
    end

    it 'enqueues IndexMessageJob when indexing fails' do
      allow(MessageSearch).to receive(:index!).and_raise(StandardError.new('ES down'))

      expect {
        described_class.perform_now(app.id, chat.id, 2, 'Hello')
      }.to have_enqueued_job(IndexMessageJob).with(kind_of(Integer))
    end

    it 'discards silently when application is missing' do
      expect {
        described_class.perform_now(0, chat.id, 1, 'Hello')
      }.not_to raise_error
    end

    it 'discards silently when chat is missing' do
      expect {
        described_class.perform_now(app.id, 0, 1, 'Hello')
      }.not_to raise_error
    end
  end
end
