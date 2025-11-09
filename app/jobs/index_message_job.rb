# frozen_string_literal: true

class IndexMessageJob < ApplicationJob
  queue_as :low_priority

  retry_on Elasticsearch::Transport::Transport::Errors::ServiceUnavailable, wait: 30.seconds, attempts: 5
  discard_on ActiveRecord::RecordNotFound

  def perform(message_id)
    message = Message.includes(chat: :application).find(message_id)

    MessageSearch.index!(
      application_token: message.chat.application.token,
      chat_number: message.chat.number,
      number: message.number,
      body: message.body,
      created_at: message.created_at
    )
  end
end
