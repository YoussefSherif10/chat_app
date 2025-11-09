require 'rails_helper'

RSpec.describe ReconcileCountersJob, type: :job do
  describe '#perform' do
    it 'reconciles chats_count and messages_count when lock is acquired' do
      app = create(:application, chats_count: 0)
      chat1 = create(:chat, application: app, messages_count: 0)
      chat2 = create(:chat, application: app, messages_count: 0)
      create_list(:message, 3, chat: chat1)
      create_list(:message, 1, chat: chat2)

      expect(REDIS).to receive(:set).with(
        'locks:reconcile_counters', '1', hash_including(nx: true)
      ).and_return('OK')

      described_class.perform_now

      expect(app.reload.chats_count).to eq(2)
      expect(chat1.reload.messages_count).to eq(3)
      expect(chat2.reload.messages_count).to eq(1)
    end

    it 'does nothing when lock cannot be acquired' do
      app = create(:application, chats_count: 5)
      chat = create(:chat, application: app, messages_count: 7)
      create_list(:message, 2, chat: chat)

      expect(REDIS).to receive(:set).and_return(nil)

      described_class.perform_now

      expect(app.reload.chats_count).to eq(5)
      expect(chat.reload.messages_count).to eq(7)
    end
  end
end
