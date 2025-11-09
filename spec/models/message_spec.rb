require 'rails_helper'

RSpec.describe Message, type: :model do
  describe 'validations' do
    it 'is valid with a chat, positive number, and body' do
      msg = build(:message, number: 1, body: 'hi')
      expect(msg).to be_valid
    end

    it 'is invalid without a chat' do
      msg = build(:message, chat: nil)
      expect(msg).not_to be_valid
      expect(msg.errors[:chat]).to be_present
    end

    it 'is invalid without a number' do
      msg = build(:message, number: nil)
      expect(msg).not_to be_valid
      expect(msg.errors[:number]).to be_present
    end

    it 'is invalid with non-positive number' do
      msg = build(:message, number: 0)
      expect(msg).not_to be_valid
      expect(msg.errors[:number]).to be_present
    end

    it 'is invalid without a body' do
      msg = build(:message, body: nil)
      expect(msg).not_to be_valid
      expect(msg.errors[:body]).to be_present
    end
  end

  describe 'associations' do
    it 'belongs to chat' do
      chat = create(:chat)
      msg = create(:message, chat: chat)
      expect(msg.chat).to eq(chat)
    end
  end
end
