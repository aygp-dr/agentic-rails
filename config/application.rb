require_relative "boot"

require "rails"
# Pick the frameworks you want:
require "active_model/railtie"
require "active_job/railtie"
require "active_record/railtie"
# require "active_storage/engine"
require "action_controller/railtie"
# require "action_mailer/railtie"
# require "action_mailbox/engine"
# require "action_text/engine"
require "action_view/railtie"
# require "action_cable/engine"
require "rails/test_unit/railtie"

# Require the gems listed in Gemfile, including any gems
# you've limited to :test, :development, or :production.
Bundler.require(*Rails.groups)

# Not autoloaded: the middleware is built once at boot and must not be reloaded.
require_relative "../lib/telemetry/telemetry"

module Petshop
  # Browsers keep one cookie jar per host, whatever the port, and each local
  # checkout can have its own secret. With one shared name, opening a second
  # checkout replaces the first one's session: its cart is lost and its open
  # forms fail CSRF. So locally the name carries the checkout's path.
  # Production has one app per host and keeps the Rails default name.
  def self.session_key(root, local:)
    return "_petshop_session" unless local

    "_petshop_session_#{Digest::SHA256.hexdigest(Pathname(root).realpath.to_s).first(12)}"
  end

  class Application < Rails::Application
    # Initialize configuration defaults for originally generated Rails version.
    config.load_defaults 8.0

    # Please, add to the `ignore` list any other `lib` subdirectories that do
    # not contain `.rb` files, or that should not be reloaded or eager loaded.
    # Common ones are `templates`, `generators`, or `middleware`, for example.
    config.autoload_lib(ignore: %w[assets tasks telemetry])

    # Telemetry (slot.org trace profile) in every environment: first in the
    # stack, so every request, a 404 or a 500 included, gets a server span and a
    # traceparent on its response. Log lines carry the trace id (T13).
    config.middleware.insert_before 0, Telemetry::Middleware
    config.log_tags = [->(request) { request.env["telemetry.context"]&.trace_id&.then { "trace=#{_1}" } }]

    # Configuration for the application, engines, and railties goes here.
    #
    # These settings can be overridden in specific environments using the files
    # in config/environments, which are processed later.
    #
    # config.time_zone = "Central Time (US & Canada)"
    # config.eager_load_paths << Rails.root.join("extras")
  end
end
