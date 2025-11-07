# frozen_string_literal: true

class Application < ApplicationRecord
  has_many :chats, dependent: :destroy

  has_secure_token :token

  validates :name, presence: true
  validates :token, presence: true, uniqueness: true
end
