require 'rails_helper'

RSpec.describe "Chats API", type: :request do
  def json
    JSON.parse(response.body)
  end

  describe "GET /applications/:token/chats" do
    it "lists chats scoped to application with pagination meta" do
      app = create(:application)
      create_list(:chat, 2, application: app)
      other_app = create(:application)
      create(:chat, application: other_app)

      get "/applications/#{app.token}/chats"

      expect(response).to have_http_status(:ok)
      expect(json).to include("chats", "meta")
      expect(json["chats"].size).to eq(2)
      expect(json["chats"][0]).to include("number", "messages_count")
    end

    it "returns 404 when application token is invalid" do
      get "/applications/badtoken/chats"
      expect(response).to have_http_status(:not_found)
    end
  end

  describe "GET /applications/:token/chats/:number" do
    it "returns the chat when found" do
      app = create(:application)
      chat = create(:chat, application: app, number: 42)

      get "/applications/#{app.token}/chats/#{chat.number}"

      expect(response).to have_http_status(:ok)
      expect(json).to include("number" => 42, "messages_count" => 0)
    end

    it "returns 404 when chat not found" do
      app = create(:application)
      get "/applications/#{app.token}/chats/999"
      expect(response).to have_http_status(:not_found)
    end
  end

  describe "POST /applications/:token/chats" do
    it "enqueues chat creation via ChatCreator and returns accepted with number" do
      app = create(:application)
      expect(ChatCreator).to receive(:call).with(application: app).and_return(double(number: 5))

      post "/applications/#{app.token}/chats"

      expect(response).to have_http_status(:accepted)
      expect(json).to eq({"number" => 5})
    end

    it "returns 404 when application not found" do
      post "/applications/missing/chats"
      expect(response).to have_http_status(:not_found)
    end
  end
end
