# frozen_string_literal: true

class ChatCreator::PersistEnqueuer
  include Interactor
  delegate :application, :number, to: :context

  def call
    PersistChatJob.perform_later application.id, number
  end
end
