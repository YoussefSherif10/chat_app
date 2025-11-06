class ApplicationsController < ApplicationController
  # GET /applications
  def index
    apps = Application.order(:created_at)
    render json: apps, each_serializer: ApplicationSerializer
  end

  # GET /applications/:token
  def show
    app = Application.find_by!(token: params[:token])
    render json: app, serializer: ApplicationSerializer
  end

  # POST /applications
  def create
    app = Application.new(application_params)
    if app.save
      render json: app, serializer: ApplicationSerializer, status: :created
    else
      render json: { errors: app.errors.full_messages }, status: :unprocessable_entity
    end
  end

  # PATCH/PUT /applications/:token
  def update
    app = Application.find_by!(token: params[:token])
    if app.update(application_params)
      render json: app, serializer: ApplicationSerializer
    else
      render json: { errors: app.errors.full_messages }, status: :unprocessable_entity
    end
  end

  private

  def application_params
    params.require(:application).permit(:name)
  end
end
