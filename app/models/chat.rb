# frozen_string_literal: true

class Chat < ApplicationRecord
  belongs_to :application
  has_many :messages, dependent: :destroy

  validates :number, presence: true, numericality: { greater_than: 0 }

  # Find a chat by application token and chat number
  def self.find_by_token_and_number!(token:, number:)
    app = Application.find_by!(token: token)
    find_by!(application_id: app.id, number: number)
  end
end
