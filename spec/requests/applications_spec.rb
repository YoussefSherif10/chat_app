require 'rails_helper'

RSpec.describe "Applications API", type: :request do
  def json
    JSON.parse(response.body)
  end

  describe "GET /applications" do
    it "returns paginated applications with meta" do
      create_list(:application, 3)

      get "/applications"

      expect(response).to have_http_status(:ok)
      # render_with_pagination uses adapter :json -> { "applications": [ ... ], "meta": { ... } }
      expect(json).to include("applications", "meta")
      expect(json["applications"]).to be_a(Array)
      expect(json["applications"].size).to eq(3)
      expect(json["meta"]).to include("current_page", "total_pages", "total_count")
      expect(json["applications"][0]).to include("token", "name", "chats_count")
    end
  end

  describe "GET /applications/:token" do
    it "returns the application when token exists" do
      app = create(:application)

      get "/applications/#{app.token}"

      expect(response).to have_http_status(:ok)
      # default adapter is :attributes -> plain attributes
      expect(json).to include("token" => app.token, "name" => app.name)
    end

    it "returns 404 when token not found" do
      get "/applications/nonexistent"
      expect(response).to have_http_status(:not_found)
    end
  end

  describe "POST /applications" do
    it "creates an application with valid params" do
      expect {
        post "/applications", params: { application: { name: "Chat App" } }
      }.to change(Application, :count).by(1)

      expect(response).to have_http_status(:created)
      expect(json).to include("token", "name" => "Chat App")
    end

    it "returns 422 when params invalid" do
      post "/applications", params: { application: { name: "" } }
      expect(response).to have_http_status(:unprocessable_entity)
      expect(json).to include("errors")
    end

    it "returns 400 when application param missing" do
      post "/applications", params: {}
      expect(response).to have_http_status(:bad_request)
    end
  end

  describe "PATCH /applications/:token" do
    it "updates and returns the application on success" do
      app = create(:application)

      patch "/applications/#{app.token}", params: { application: { name: "New Name" } }

      expect(response).to have_http_status(:ok)
      expect(json).to include("token" => app.token, "name" => "New Name")
      expect(app.reload.name).to eq("New Name")
    end

    it "returns 422 when validation fails" do
      app = create(:application)

      patch "/applications/#{app.token}", params: { application: { name: "" } }

      expect(response).to have_http_status(:unprocessable_entity)
      expect(json).to include("errors")
    end

    it "returns 404 when token not found" do
      patch "/applications/unknown", params: { application: { name: "X" } }
      expect(response).to have_http_status(:not_found)
    end
  end
end
