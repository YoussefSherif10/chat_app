# frozen_string_literal: true

class MessageCreator
  include Interactor::Organizer

  organize Sequencer,
           PersistEnqueuer
end
