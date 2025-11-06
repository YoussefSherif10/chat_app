# frozen_string_literal: true

class MessageSearch
  INDEX = ENV.fetch("ES_MESSAGES_INDEX", "messages").freeze

  def self.client
    @client ||= Elasticsearch::Client.new(url: ENV.fetch("ELASTICSEARCH_URL", "http://127.0.0.1:9200"))
  end

  def self.ensure_index!
    return if client.indices.exists?(index: INDEX)

    client.indices.create(index: INDEX, body: {
      settings: {
        analysis: {
          analyzer: {
            body_analyzer: {
              type: "custom",
              tokenizer: "standard",
              filter: %w[lowercase]
            }
          }
        }
      },
      mappings: {
        dynamic: false,
        properties: {
          application_token: { type: "keyword" },
          chat_number: { type: "integer" },
          number: { type: "integer" },
          body: { type: "text", analyzer: "body_analyzer" },
          created_at: { type: "date" }
        }
      }
    })
  end

  # Index or update a message document
  def self.index!(application_token:, chat_number:, number:, body:, created_at: Time.now)
    ensure_index!
    id = doc_id(application_token, chat_number, number)
    client.index(index: INDEX, id: id, body: {
      application_token: application_token,
      chat_number: chat_number,
      number: number,
      body: body,
      created_at: created_at
    })
  end

  # Simple partial search by body within a chat scope
  def self.search(application_token:, chat_number:, query:, size: 20)
    ensure_index!

    # Use wildcard to achieve substring partial match; for production consider n-gram analyzers
    q = query.to_s
    # Escape special characters for wildcard query to avoid injection or errors
    escaped = q.gsub('\\', '\\\\').gsub('*', '\\*').gsub('?', '\\?')
    body_query = {
      wildcard: { body: { value: "*#{escaped}*", case_insensitive: true } }
    }

    resp = client.search(index: INDEX, body: {
      size: size,
      query: {
        bool: {
          must: [body_query],
          filter: [
            { term: { application_token: application_token } },
            { term: { chat_number: chat_number } }
          ]
        }
      },
      sort: [ { number: { order: "asc" } } ]
    })

    hits = resp.dig("hits", "hits") || []
    hits.map do |hit|
      src = hit["_source"]
      { number: src["number"], body: src["body"], created_at: src["created_at"] }
    end
  end

  def self.doc_id(application_token, chat_number, number)
    "#{application_token}-#{chat_number}-#{number}"
  end
end
