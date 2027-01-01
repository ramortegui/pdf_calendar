# Phoenix security checks

Run `mix deps.get` and then `mix security` from the repository root in
development or test. The command runs Sobelow without an update check. Syntax
errors and high-confidence findings fail the check. Review medium- and
low-confidence findings in the output even when the command succeeds.

## Deployment follow-up

The single fingerprint in `.sobelow-skips` covers `Config.HTTPS` in
`config/prod.exs`. The checked-in production template uses a placeholder
host and imports deployment-specific settings from `prod.secret.exs`.
The scan cannot confirm whether a deployment serves the calendar over HTTPS.
Before deploying, verify TLS, HTTP redirects and HSTS at the public endpoint.
Remove this fingerprint when HTTPS is configured in the tracked endpoint
settings. To review all findings without this exception, run
`mix sobelow --private --strict`.

## Download advisory

Sobelow reports a dynamic file path in `PageController.download/2`.
`pdf_name/0` generates that path under `/tmp` using random bytes. The
month and year select the calendar and its suggested download name.
Keep request parameters out of the server-side file path when changing
the download flow.
