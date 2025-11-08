# frozen_string_literal: true

class ApplicationsController < ApplicationController
  before_action :load_application, only: %i[show update]

  def index
    render_with_pagination Application.all
  end

  def show
    render json: application
  end

  def create
    app = Application.new application_params
    return render json: app, status: :created if app.save

    render json: { errors: app.errors.full_messages }, status: :unprocessable_entity
  end

  def update
    return render json: application if application.update(application_params)

    render json: { errors: application.errors.full_messages }, status: :unprocessable_entity
  end

  private

  attr_reader :application

  def load_application
    @application = Application.find_by! token: params[:token]
  end

  def application_params
    params.require(:application).permit(:name)
  end
end
