import Config

if config_env() == :prod do
  host = System.fetch_env!("PHX_HOST")
  secret = System.fetch_env!("SECRET_KEY_BASE")

  valid_label? = fn label ->
    Regex.match?(~r/\A[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?\z/i, label)
  end

  unless byte_size(host) <= 253 and Enum.all?(String.split(host, "."), valid_label?) do
    raise "PHX_HOST must be a hostname without a scheme, port or path"
  end

  if byte_size(secret) < 64 do
    raise "SECRET_KEY_BASE must contain at least 64 bytes"
  end

  port =
    case Integer.parse(System.get_env("PORT", "4001")) do
      {value, ""} when value in 1..65_535 -> value
      _ -> raise "PORT must be an integer between 1 and 65535"
    end

  for tool <- ~w(pcal ps2pdf gs), is_nil(System.find_executable(tool)) do
    raise "Missing #{tool} on the service account's PATH. Install pcal and Ghostscript."
  end

  config :pdf_calendar, PdfCalendarWeb.Endpoint,
    url: [host: host, scheme: "https", port: 443],
    http: [ip: {127, 0, 0, 1}, port: port],
    secret_key_base: secret
end
