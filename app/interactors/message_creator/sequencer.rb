# frozen_string_literal: true

class MessageCreator::Sequencer
  include Interactor
  delegate :application, :chat, to: :context

  def call
    context.number = REDIS.incr key
  end

  private

  def key
    "seq:app:#{application.token}:chat:#{chat.number}:messages"
  end
end
