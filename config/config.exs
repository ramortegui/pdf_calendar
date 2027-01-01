# This file is responsible for configuring your application
# and its dependencies with the aid of the Config module.
#
# This configuration file is loaded before any dependency and
# is restricted to this project.

# General application configuration
import Config

# Configures the endpoint
config :pdf_calendar, PdfCalendarWeb.Endpoint,
  url: [host: "localhost"],
  secret_key_base: "pVuYuTMXaYrW1l5vm5spN0tCxF0+3G6XPjhCiLR6PUueSe3hpXGXVK9d21Dw65PN",
  render_errors: [
    formats: [html: PdfCalendarWeb.ErrorView, json: PdfCalendarWeb.ErrorView],
    layout: false
  ],
  pubsub_server: PdfCalendar.PubSub

# Configures Elixir's Logger
config :logger, :default_formatter,
  format: "$time $metadata[$level] $message\n",
  metadata: [:request_id]

# Use Jason for JSON parsing in Phoenix
config :phoenix, :json_library, Jason

# Import environment specific config. This must remain at the bottom
# of this file so it overrides the configuration defined above.
import_config "#{config_env()}.exs"
