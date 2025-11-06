# frozen_string_literal: true

class PersistChatJob < ApplicationJob
  queue_as :default

  def perform(application_token, number)
    application = Application.find_by!(token: application_token)

    chat = application.chats.find_by(number: number)
    return if chat.present?

    begin
      application.chats.create!(number: number)
      # Opportunistically update cached counter
      Application.where(id: application.id).update_all("chats_count = chats_count + 1")
    rescue ActiveRecord::RecordNotUnique
      # Another worker already created this chat; nothing to do
    end
  end
end
