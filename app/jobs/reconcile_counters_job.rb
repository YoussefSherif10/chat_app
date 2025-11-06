# frozen_string_literal: true

class ReconcileCountersJob < ApplicationJob
  queue_as :default

  # Reconcile counters to ensure they don't lag more than an hour.
  def perform
    # Single-instance lock using Redis to avoid duplicate work across servers
    lock_key = "locks:reconcile_counters"
    locked = Redis.current.set(lock_key, "1", nx: true, ex: 55.minutes.to_i)
    return unless locked

    Application.find_each do |app|
      actual = Chat.where(application_id: app.id).count
      Application.where(id: app.id).update_all(chats_count: actual)
    end

    Chat.find_each do |chat|
      actual = Message.where(chat_id: chat.id).count
      Chat.where(id: chat.id).update_all(messages_count: actual)
    end
  end
end
