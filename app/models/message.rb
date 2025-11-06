# frozen_string_literal: true

class Message < ApplicationRecord
  belongs_to :chat

  validates :number, presence: true, numericality: { greater_than: 0 }
  validates :body, presence: true
end
