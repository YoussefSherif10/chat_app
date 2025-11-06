# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Smoke", type: :request do
  it "boots the app and responds to a missing route with 404" do
    get "/__nonexistent__"
    expect(response.status).to eq(404)
  end
end
