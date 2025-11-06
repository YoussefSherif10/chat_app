# frozen_string_literal: true

class ChatSerializer < ActiveModel::Serializer
  attributes :number, :messages_count
end
