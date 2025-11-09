# frozen_string_literal: true

require "sidekiq"
require "sidekiq-cron"
require "erb"
require "yaml"

redis_url = ENV.fetch("REDIS_URL", "redis://127.0.0.1:6379/0")

Sidekiq.configure_server do |config|
  config.redis = { url: redis_url }

  # Load cron schedule if present
  schedule_file = Rails.root.join("config", "sidekiq-schedule.yml")
  if File.exist?(schedule_file)
    yaml = ERB.new(File.read(schedule_file)).result
    schedule = YAML.safe_load(yaml, permitted_classes: [Symbol], aliases: true) || {}
    Sidekiq::Cron::Job.load_from_hash(schedule)
  end
end

Sidekiq.configure_client do |config|
  config.redis = { url: redis_url }
end
