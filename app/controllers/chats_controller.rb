# frozen_string_literal: true

class ChatsController < ApplicationController
  before_action :load_application

  def index
    render_with_pagination application.chats.order(:number)
  end

  def show
    chat = application.chats.find_by! number: params[:number]
    render json: chat
  end

  def create
    number = create_chat.number
    render json: { number: number }, status: :accepted
  end

  private

  attr_reader :application

  def load_application
    @application = Application.find_by! token: params[:application_token]
  end

  def create_chat
    ChatCreator.call application: application
  end
end
