# frozen_string_literal: true

class MessagesController < ApplicationController
  before_action :set_application
  before_action :set_chat

  # GET /applications/:token/chats/:number/messages
  def index
    messages = @chat.messages.order(:number)
    render json: messages, each_serializer: MessageSerializer
  end

  # GET /applications/:token/chats/:number/messages/:number
  def show
    message = @chat.messages.find_by!(number: params[:number])
    render json: message, serializer: MessageSerializer
  end

  # POST /applications/:token/chats/:number/messages
  def create
    body = params.require(:body)
    msg_number = Sequencer.next_message_number(@application.token, @chat.number)

    PersistMessageJob.perform_later(@application.token, @chat.number, msg_number, body)

    render json: { number: msg_number }, status: :accepted
  end

  # GET /applications/:token/chats/:number/messages/search?query=...
  def search
    q = params[:query].to_s
    if q.blank?
      render json: { error: "query parameter is required" }, status: :bad_request and return
    end

    results = MessageSearch.search(
      application_token: @application.token,
      chat_number: @chat.number,
      query: q,
      size: (params[:size] || 20).to_i
    )

    render json: results
  end

  private

  def set_application
    @application = Application.find_by!(token: params[:application_token] || params[:token])
  end

  def set_chat
    # The chat is addressed by :chat_number in the nested route. Do not fall back to :number here,
    # because :number is used for the message identifier in show/update/destroy.
    @chat = @application.chats.find_by!(number: params[:chat_number])
  end
end
