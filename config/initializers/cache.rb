# Redis host/port/database 設定
host = Rails.env.development? ? "platform-redis6" : ENV["IP_ADDRESS_PLATFORM_STORE"]
port = 6379
database_id = (ENV["REDIS_DATABASE_ID"].presence || 0).to_i
return if host.blank?
redis_url = "redis://#{host}:#{port}/#{database_id}"
Rails.application.config.cache_store = :redis_cache_store, {
  url: redis_url,
  connect_timeout: 30,
  error_handler: ->(method:, returning:, exception:) {
    Sentry.capture_exception(
      exception,
      level: :warning,
      tags: { cache_method: method, returning: returning }
    )
  }
}
