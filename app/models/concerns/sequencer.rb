# frozen_string_literal: true

module Sequencer
  module_function

  # Returns the next chat number for the given application token
  def next_chat_number(app_token)
    key = "seq:app:#{app_token}:chats"
    redis.incr(key)
  end

  # Returns the next message number for the given application token and chat number
  def next_message_number(app_token, chat_number)
    key = "seq:app:#{app_token}:chat:#{chat_number}:messages"
    redis.incr(key)
  end

  # Initialize sequences to be at least a certain value (used by reconciliation jobs)
  def ensure_minimum!(key, min_value)
    redis.watch(key) do
      current = redis.get(key).to_i
      if current < min_value
        redis.multi do |m|
          m.set(key, min_value)
        end
      else
        redis.unwatch
      end
    end
  end

  def redis
    Redis.current
  end
end
