# frozen_string_literal: true

class Chat < ApplicationRecord
  belongs_to :application
  has_many :messages, dependent: :destroy

  validates :number, presence: true, numericality: { greater_than: 0 }
end
