# frozen_string_literal: true

class Application < ApplicationRecord
  has_many :chats, dependent: :destroy

  validates :name, presence: true
  validates :token, presence: true, uniqueness: true

  before_validation :ensure_token, on: :create

  private

  def ensure_token
    return if token.present?

    # Generate unique token
    loop do
      self.token = SecureRandom.hex(16)
      break unless self.class.exists?(token: token)
    end
  end
end
