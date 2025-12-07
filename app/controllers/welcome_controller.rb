class WelcomeController < ApplicationController

  CACHED_AT_KEY  = "welcome.index.cached_at".freeze
  COLORS_KEY     = "welcome.index.colors.v1".freeze
  COUNTER_KEY    = "welcome.request_counter".freeze

  def index
    # 1) Fixed timestamp for 1 hour (evaluated only on first access)
    cached_at = Rails.cache.fetch(CACHED_AT_KEY, expires_in: 1.hour) { Time.current.iso8601(6) }

    # 2) Increment by 1 for each request
    counter = Rails.cache.increment(COUNTER_KEY, 1, initial: 0)

    # 3) Cache color list for 5 minutes (also save when it was cached)
    colors_payload = Rails.cache.fetch(COLORS_KEY, expires_in: 5.minutes) do
      {
        cached_at: Time.current.iso8601(6),
        items: Master::Color.order(:name).pluck(:name, :color_code).map { |n, c| { name: n, color_code: c } }
      }
    end

    render json: {
      message: "Welcome to the API",
      cache: {
        store: Rails.cache.class.name,
        cached_at: cached_at,
        request_counter: counter,
        colors_cache_key: COLORS_KEY,
        colors_cached_at: colors_payload[:cached_at]
      },
      colors: colors_payload[:items]
    }
  end
end