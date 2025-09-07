class WelcomeController < ApplicationController

  CACHED_AT_KEY  = "welcome.index.cached_at".freeze
  COLORS_KEY     = "welcome.index.colors.v1".freeze
  COUNTER_KEY    = "welcome.request_counter".freeze

  def index
    # 1) 1時間固定のタイムスタンプ（初回のみ評価）
    cached_at = Rails.cache.fetch(CACHED_AT_KEY, expires_in: 1.hour) { Time.current.iso8601(6) }

    # 2) リクエストごとに +1
    counter = Rails.cache.increment(COUNTER_KEY, 1, initial: 0)

    # 3) 色リストを5分キャッシュ（いつキャッシュしたかも一緒に保存）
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