# frozen_string_literal: true

class ApplicationController < ActionController::API
  rescue_from ActiveRecord::RecordNotFound do |error|
    head :not_found
  end

  rescue_from ArgumentError, ActionController::ParameterMissing do |error|
    head :bad_request
  end

  private

  def render_with_pagination(relation)
    collection = relation.page(params[:page]).per(params[:per_page])
    render json: collection, adapter: :json, meta: pagination_meta(collection)
  end

  def pagination_meta(collection)
    {
      current_page: collection.current_page,
      next_page: collection.next_page,
      prev_page: collection.prev_page,
      total_pages: collection.total_pages,
      total_count: collection.total_count
    }
  end
end
