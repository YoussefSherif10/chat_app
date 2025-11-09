require 'rails_helper'

RSpec.describe Chat, type: :model do
  describe 'validations' do
    it 'is valid with an application and positive number' do
      chat = build(:chat, number: 1)
      expect(chat).to be_valid
    end

    it 'is invalid without an application' do
      chat = build(:chat, application: nil)
      expect(chat).not_to be_valid
      expect(chat.errors[:application]).to be_present
    end

    it 'is invalid without a number' do
      chat = build(:chat, number: nil)
      expect(chat).not_to be_valid
      expect(chat.errors[:number]).to be_present
    end

    it 'is invalid with non-positive number' do
      chat = build(:chat, number: 0)
      expect(chat).not_to be_valid
      expect(chat.errors[:number]).to be_present
    end
  end

  describe 'associations' do
    it 'belongs to application and destroys dependent messages' do
      chat = create(:chat)
      create_list(:message, 2, chat: chat)
      expect { chat.destroy }.to change { Message.count }.by(-2)
    end
  end
end
