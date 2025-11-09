require 'rails_helper'

RSpec.describe Application, type: :model do
  describe 'validations' do
    it 'is valid with a name and unique token' do
      app = build(:application)
      expect(app).to be_valid
    end

    it 'is invalid without a name' do
      app = build(:application, name: nil)
      expect(app).not_to be_valid
      expect(app.errors[:name]).to be_present
    end

    it 'enforces token uniqueness' do
      create(:application, token: 'dup')
      app = build(:application, token: 'dup')
      expect(app).not_to be_valid
      expect(app.errors[:token]).to be_present
    end

    it 'generates a token automatically when not provided' do
      app = Application.create!(name: 'My App')
      expect(app.token).to be_present
    end
  end

  describe 'associations' do
    it 'has many chats, dependent destroy' do
      app = create(:application)
      create_list(:chat, 2, application: app)
      expect { app.destroy }.to change { Chat.count }.by(-2)
    end
  end
end
