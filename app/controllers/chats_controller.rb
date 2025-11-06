# frozen_string_literal: true

class ChatsController < ApplicationController
  before_action :set_application

  # GET /applications/:token/chats
  def index
    chats = @application.chats.order(:number)
    render json: chats, each_serializer: ChatSerializer
  end

  # GET /applications/:token/chats/:chat_number
  def show
    chat = @application.chats.find_by!(number: params[:chat_number])
    render json: chat, serializer: ChatSerializer
  end

  # POST /applications/:token/chats
  def create
    number = Sequencer.next_chat_number(@application.token)

    # Enqueue persistence job; actual DB write will be handled asynchronously
    PersistChatJob.perform_later(@application.token, number)

    render json: { number: number }, status: :accepted
  end

  private

  def set_application
    @application = Application.find_by!(token: params[:application_token] || params[:token])
  end
end
