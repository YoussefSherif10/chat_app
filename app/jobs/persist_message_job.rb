# frozen_string_literal: true

class PersistMessageJob < ApplicationJob
  queue_as :default

  retry_on ActiveRecord::RecordNotFound, wait: 2.seconds, attempts: 10
  retry_on ActiveRecord::RecordNotUnique, wait: 1.second, attempts: 5

  def perform(application_token, chat_number, message_number, body)
    application = Application.find_by!(token: application_token)
    chat = application.chats.find_by!(number: chat_number)

    message = chat.messages.find_by(number: message_number)
    return if message.present?

    message = chat.messages.create!(number: message_number, body: body)

    # Opportunistically increment messages_count
    Chat.where(id: chat.id).update_all("messages_count = messages_count + 1")

    # Index in Elasticsearch
    MessageSearch.index!(
      application_token: application_token,
      chat_number: chat_number,
      number: message_number,
      body: body,
      created_at: message.created_at
    )
  end
end
