# frozen_string_literal: true

class PersistChatJob < ApplicationJob
  queue_as :default

  # Retry on transient database failures
  retry_on ActiveRecord::ConnectionNotEstablished, wait: 5.seconds, attempts: 10
  retry_on ActiveRecord::Deadlocked, wait: :exponentially_longer, attempts: 5
  retry_on Mysql2::Error::ConnectionError, wait: 10.seconds, attempts: 8

  # Discard if application was deleted
  discard_on ActiveRecord::RecordNotFound

  def perform(application_token, number)
    application = Application.find application_id
    chat = application.chats.find_by number: number
    return if chat.present?

    begin
      application.chats.create!(number: number)
      Application.where(id: application.id).update_all("chats_count = chats_count + 1")
    rescue ActiveRecord::RecordNotUnique
      # Race condition: another worker created this chat between find and create
      # This is success - the chat exists, which is what we wanted
      Rails.logger.info("Chat #{number} for application #{application_id} already exists")
    end
  end
end
