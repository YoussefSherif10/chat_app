# frozen_string_literal: true

class MessageCreator::PersistEnqueuer
  include Interactor
  delegate :application, :chat, :number, :body, to: :context

  def call
    PersistMessageJob.perform_later application.id, chat.id, number, body
  end
end
