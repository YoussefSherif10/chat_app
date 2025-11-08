# frozen_string_literal: true

class ChatCreator::Sequencer
  include Interactor
  delegate :application, to: :context

  def call
    context.number = Redis.current.incr key
  end

  private

  def key
    "seq:app:#{application.token}:chats"
  end
end
