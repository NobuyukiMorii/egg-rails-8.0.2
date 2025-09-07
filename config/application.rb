require_relative "boot"

require "rails/all"

# Require the gems listed in Gemfile, including any gems
# you've limited to :test, :development, or :production.
Bundler.require(*Rails.groups)

module V802
  class Application < Rails::Application
    # Initialize configuration defaults for originally generated Rails version.
    config.load_defaults 8.0

    # Please, add to the `ignore` list any other `lib` subdirectories that do
    # not contain `.rb` files, or that should not be reloaded or eager loaded.
    # Common ones are `templates`, `generators`, or `middleware`, for example.
    config.autoload_lib(ignore: %w[assets tasks])

    # Configuration for the application, engines, and railties goes here.
    #
    # These settings can be overridden in specific environments using the files
    # in config/environments, which are processed later.
    #
    config.time_zone = 'Tokyo'

    # Set ActiveRecord to use the local timezone (JST) for database records
    config.active_record.default_timezone = :local

    # Set the default language to Japanese
    config.i18n.default_locale = :ja

    # Load the configuration for the cache store
    require Rails.root.join("config", "initializers", "cache")

    # Use a custom daily-rotating logger with tagged logging
    config.logger = Logger.new(Rails.root.join('log', "product.log"), 'daily')
      .tap { |logger| logger.formatter = Logger::Formatter.new }
      .then { |logger| ActiveSupport::TaggedLogging.new(logger) }

  end
end
