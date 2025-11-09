# frozen_string_literal: true

class PersistMessageJob < ApplicationJob
  queue_as :default

  # Retry on transient database failures
  retry_on ActiveRecord::ConnectionNotEstablished, wait: 5.seconds, attempts: 10
  retry_on ActiveRecord::Deadlocked, wait: :exponentially_longer, attempts: 5
  retry_on Mysql2::Error::ConnectionError, wait: 10.seconds, attempts: 8

  # Discard if application or chat was deleted
  discard_on ActiveRecord::RecordNotFound

  def perform(application_id, chat_id, message_number, body)
    application = Application.find application_id
    chat = application.chats.find chat_id

    message = chat.messages.find_or_create_by!(number: message_number) do |msg|
      msg.body = body
    end

    if message.previously_new_record?
      Chat.where(id: chat.id).update_all("messages_count = messages_count + 1")
      index_message_in_elasticsearch application, chat, message
    end

  rescue ActiveRecord::RecordNotUnique
    # Race condition: another worker created this message
    # The message exists, which is what we wanted
    Rails.logger.info("Message #{message_number} for chat #{chat_id} already exists")
  end

  private

  def index_message_in_elasticsearch(application, chat, message)
    MessageSearch.index!(
      application_token: application.token,
      chat_number: chat.number,
      number: message.number,
      body: message.body,
      created_at: message.created_at
    )

  rescue StandardError => e
    # Don't fail the entire job if Elasticsearch indexing fails
    # A separate reindexing job can catch these later
    IndexMessageJob.perform_later message.id
  end
end
