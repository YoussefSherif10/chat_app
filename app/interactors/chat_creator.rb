# frozen_string_literal: true

class ChatCreator
  include Interactor::Organizer

  organize Sequencer,
           PersistEnqueuer
end
