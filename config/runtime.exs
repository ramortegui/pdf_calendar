import Config

if config_env() == :prod do
  host = System.fetch_env!("PHX_HOST")
  port = String.to_integer(System.get_env("PORT", "4001"))

  config :pdf_calendar, PdfCalendarWeb.Endpoint,
    url: [host: host, scheme: "https", port: 443],
    http: [ip: {127, 0, 0, 1}, port: port],
    secret_key_base: System.fetch_env!("SECRET_KEY_BASE")
end
