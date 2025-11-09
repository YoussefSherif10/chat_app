require 'rails_helper'

RSpec.describe PersistChatJob, type: :job do
  include ActiveJob::TestHelper

  describe '#perform' do
    let(:app) { create(:application, chats_count: 0) }

    it 'creates a new chat and increments chats_count' do
      expect {
        described_class.perform_now(app.id, 10)
      }.to change { app.reload.chats_count }.by(1)

      chat = app.chats.find_by(number: 10)
      expect(chat).to be_present
    end

    it 'is idempotent: no change when chat already exists' do
      create(:chat, application: app, number: 5)

      expect {
        described_class.perform_now(app.id, 5)
      }.not_to change { app.reload.chats_count }
    end

    it 'handles RecordNotUnique gracefully (race condition)' do
      create(:chat, application: app, number: 6)

      # Stub only the create! call on the same application instance returned by find
      allow(Application).to receive(:find).with(app.id).and_return(app)
      allow(app.chats).to receive(:create!).and_raise(ActiveRecord::RecordNotUnique.new('duplicate'))

      expect {
        described_class.perform_now(app.id, 6)
      }.not_to raise_error
    end

    it 'discards silently when application is missing' do
      expect {
        described_class.perform_now(0, 1)
      }.not_to raise_error
    end
  end
end
