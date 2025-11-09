require 'rails_helper'

RSpec.describe "Messages API", type: :request do
  def json
    JSON.parse(response.body)
  end

  describe "GET /applications/:token/chats/:number/messages" do
    it "lists messages for the chat with pagination meta" do
      app = create(:application)
      chat = create(:chat, application: app)
      create_list(:message, 2, chat: chat)
      other_chat = create(:chat, application: app)
      create(:message, chat: other_chat)

      get "/applications/#{app.token}/chats/#{chat.number}/messages"

      expect(response).to have_http_status(:ok)
      expect(json).to include("messages", "meta")
      expect(json["messages"].size).to eq(2)
      expect(json["messages"][0]).to include("number", "body", "created_at")
    end

    it "returns 404 when application token is invalid" do
      get "/applications/missing/chats/1/messages"
      expect(response).to have_http_status(:not_found)
    end

    it "returns 404 when chat number is invalid" do
      app = create(:application)
      get "/applications/#{app.token}/chats/999/messages"
      expect(response).to have_http_status(:not_found)
    end
  end

  describe "GET /applications/:token/chats/:number/messages/:number" do
    it "returns the message when found" do
      app = create(:application)
      chat = create(:chat, application: app)
      msg  = create(:message, chat: chat, number: 7, body: "Hi")

      get "/applications/#{app.token}/chats/#{chat.number}/messages/#{msg.number}"

      expect(response).to have_http_status(:ok)
      expect(json).to include("number" => 7, "body" => "Hi")
    end

    it "returns 404 when message not found" do
      app = create(:application)
      chat = create(:chat, application: app)
      get "/applications/#{app.token}/chats/#{chat.number}/messages/999"
      expect(response).to have_http_status(:not_found)
    end
  end

  describe "POST /applications/:token/chats/:number/messages" do
    it "creates message asynchronously and returns accepted with number" do
      app = create(:application)
      chat = create(:chat, application: app)

      expect(MessageCreator).to receive(:call)
        .with(application: app, chat: chat, body: "Hello")
        .and_return(double(number: 12))

      post "/applications/#{app.token}/chats/#{chat.number}/messages", params: { body: "Hello" }

      expect(response).to have_http_status(:accepted)
      expect(json).to eq({ "number" => 12 })
    end

    it "returns 400 when body param is missing" do
      app = create(:application)
      chat = create(:chat, application: app)

      post "/applications/#{app.token}/chats/#{chat.number}/messages", params: {}

      expect(response).to have_http_status(:bad_request)
    end

    it "returns 404 when chat not found" do
      app = create(:application)
      post "/applications/#{app.token}/chats/999/messages", params: { body: "Hi" }
      expect(response).to have_http_status(:not_found)
    end
  end

  describe "GET /applications/:token/chats/:number/messages/search" do
    it "returns 400 when query is missing" do
      app = create(:application)
      chat = create(:chat, application: app)

      get "/applications/#{app.token}/chats/#{chat.number}/messages/search"

      expect(response).to have_http_status(:bad_request)
      expect(json).to include("error")
    end

    it "returns search results when query is provided" do
      app = create(:application)
      chat = create(:chat, application: app)

      results = [ { number: 1, body: "hello", created_at: Time.now.utc.iso8601 } ]
      expect(MessageSearch).to receive(:search).with(
        application_token: app.token,
        chat_number: chat.number,
        query: "he",
        size: 20
      ).and_return(results)

      get "/applications/#{app.token}/chats/#{chat.number}/messages/search", params: { query: "he" }

      expect(response).to have_http_status(:ok)
      expect(json).to be_a(Array)
      expect(json.size).to eq(1)
      expect(json.first).to include("number" => 1, "body" => "hello")
    end
  end
end
