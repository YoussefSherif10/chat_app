# frozen_string_literal: true

class MessagesController < ApplicationController
  before_action :load_application
  before_action :load_chat

  def index
    render_with_pagination chat.messages.order(:number)
  end

  def show
    message = chat.messages.find_by! number: params[:number]
    render json: message
  end

  def create
    number = create_message.number
    render json: { number: number }, status: :accepted
  end

  # GET /applications/:token/chats/:number/messages/search?query=...
  def search
    q = params[:query].to_s
    return render json: { error: "query parameter is required" }, status: :bad_request if q.blank?

    results = MessageSearch.search(
      application_token: application.token,
      chat_number: chat.number,
      query: q,
      size: (params[:size] || 20).to_i
    )

    render json: results
  end

  private

  attr_reader :application, :chat

  def load_application
    @application = Application.find_by! token: params[:application_token]
  end

  def load_chat
    @chat = application.chats.find_by! number: params[:chat_number]
  end

  def create_message
    MessageCreator.call application: application, chat: chat, body: body
  end

  def body
    params.require(:body)
  end
end
